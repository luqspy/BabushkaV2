-- =============================================================================
-- Babushka! — Sprint 4: courses, lessons, quizzes, progress and badges
--
-- The course tables come from 20261209000002_learning.sql. This migration adds:
--   1. Badges, earned only through complete_lesson() (the app cannot award one).
--   2. complete_lesson(): the one way to record progress. It checks the lesson
--      is published, grades the first answer to each question here (not in the
--      app), keeps the best score, finishes the course when every lesson is
--      done and awards any badges that are now earned.
--   3. Learning progress is private to the senior (and admins, for platform
--      statistics). Caregivers no longer read it: the team decided in Sprint 4
--      that learning stays the senior's own.
--   4. A quiz answer must point at one of its options.
-- =============================================================================

-- ------------------------------------------------------------------ quizzes --
alter table public.quiz_questions
  add constraint quiz_questions_correct_in_range
  check (correct_index < jsonb_array_length(options));

-- ------------------------------------------------------------------- badges --
create type public.badge_kind as enum (
  'first_lesson',  -- the first lesson finished
  'course',        -- every lesson of one course finished
  'perfect_quiz',  -- every question of a quiz right on the first try
  'all_courses'    -- every published course finished
);

create table public.badges (
  slug        text primary key check (slug ~ '^[a-z0-9-]+$'),
  kind        public.badge_kind not null,
  course_id   uuid unique references public.courses (id) on delete cascade,
  title       jsonb not null check (public.is_localized(title)),
  description jsonb not null check (public.is_localized(description)),
  icon        text not null default 'emoji_events',
  sort_order  int not null default 0,
  -- Only a course badge names a course.
  check ((kind = 'course') = (course_id is not null))
);

create table public.user_badges (
  user_id    uuid not null references public.profiles (id) on delete cascade,
  badge_slug text not null references public.badges (slug) on delete cascade,
  earned_at  timestamptz not null default now(),
  primary key (user_id, badge_slug)
);

alter table public.badges      enable row level security;
alter table public.user_badges enable row level security;

create policy "badges: everyone signed in reads"
  on public.badges for select to authenticated using (true);
create policy "badges: admin writes"
  on public.badges for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- No insert/update/delete policy: badges are awarded by complete_lesson().
create policy "user badges: own and admin read"
  on public.user_badges for select to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- --------------------------------------------- progress: private, read-only --
drop policy "enrollments: own, linked caregiver, admin read" on public.enrollments;
drop policy "enrollments: own writes" on public.enrollments;
drop policy "progress: own, linked caregiver, admin read" on public.lesson_progress;
drop policy "progress: own writes" on public.lesson_progress;

create policy "enrollments: own and admin read"
  on public.enrollments for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy "progress: own and admin read"
  on public.lesson_progress for select to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- ---------------------------------------------------------- complete_lesson --
-- p_first_answers: the option the senior picked FIRST for each question, in
-- question order. The app lets them try again until they are right (nobody
-- fails a lesson), but only the first try counts towards the score.
--
-- Returns {"score", "right", "questions", "course_finished", "new_badges"}.
create or replace function public.complete_lesson(
  p_lesson uuid,
  p_first_answers smallint[] default '{}'
)
returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare
  v_me        uuid := auth.uid();
  v_course    uuid;
  v_count     int;
  v_right     int := 0;
  v_score     smallint;
  v_i         int := 0;
  v_q         record;
  v_finished  int := 0;
  v_new       text[];
begin
  if v_me is null or not exists (
    select 1 from public.profiles where id = v_me and role = 'senior'
  ) then
    raise exception 'Only seniors take lessons' using errcode = '42501';
  end if;

  select l.course_id into v_course
    from public.lessons l
    join public.courses c on c.id = l.course_id
   where l.id = p_lesson and c.is_published;
  if v_course is null then
    raise exception 'Lesson not found' using errcode = '42501';
  end if;

  -- Grade: one answer per question, each one of that question's options.
  select count(*) into v_count from public.quiz_questions where lesson_id = p_lesson;
  if coalesce(cardinality(p_first_answers), 0) <> v_count then
    raise exception 'Give one answer for each of the % questions', v_count
      using errcode = '22023';
  end if;
  for v_q in
    select correct_index, jsonb_array_length(options) as n
      from public.quiz_questions
     where lesson_id = p_lesson
     order by position
  loop
    v_i := v_i + 1;
    if p_first_answers[v_i] is null
       or p_first_answers[v_i] < 0
       or p_first_answers[v_i] >= v_q.n then
      raise exception 'Answer % is not one of the options', v_i using errcode = '22023';
    end if;
    if p_first_answers[v_i] = v_q.correct_index then
      v_right := v_right + 1;
    end if;
  end loop;
  v_score := case when v_count = 0 then null
                  else round(100.0 * v_right / v_count) end;

  -- Record. A repeat keeps the first completion time and the best score
  -- (greatest() ignores a null score from a lesson without questions).
  insert into public.enrollments (user_id, course_id)
  values (v_me, v_course)
  on conflict do nothing;

  insert into public.lesson_progress (user_id, lesson_id, quiz_score)
  values (v_me, p_lesson, v_score)
  on conflict (user_id, lesson_id) do update
    set quiz_score = greatest(public.lesson_progress.quiz_score, excluded.quiz_score);

  -- Is every lesson of the course now done?
  if not exists (
    select 1 from public.lessons l
     where l.course_id = v_course
       and not exists (select 1 from public.lesson_progress p
                        where p.user_id = v_me and p.lesson_id = l.id)
  ) then
    update public.enrollments set completed_at = now()
     where user_id = v_me and course_id = v_course and completed_at is null;
    get diagnostics v_finished = row_count;
  end if;

  -- Badges now earned (already earned ones are skipped).
  with earned as (
    select b.slug
      from public.badges b
     where b.kind = 'first_lesson'
        or (b.kind = 'perfect_quiz' and v_score = 100)
        or (b.kind = 'course' and exists (
              select 1 from public.enrollments e
               where e.user_id = v_me and e.course_id = b.course_id
                 and e.completed_at is not null))
        or (b.kind = 'all_courses'
            and exists (select 1 from public.courses where is_published)
            and not exists (
              select 1 from public.courses c
               where c.is_published
                 and not exists (select 1 from public.enrollments e
                                  where e.user_id = v_me and e.course_id = c.id
                                    and e.completed_at is not null)))
  ), added as (
    insert into public.user_badges (user_id, badge_slug)
    select v_me, slug from earned
    on conflict do nothing
    returning badge_slug
  )
  select coalesce(array_agg(badge_slug), '{}') into v_new from added;

  return jsonb_build_object(
    'score', v_score,
    'right', v_right,
    'questions', v_count,
    'course_finished', v_finished > 0,
    'new_badges', to_jsonb(v_new)
  );
end;
$$;

revoke execute on function public.complete_lesson(uuid, smallint[]) from public, anon;
grant execute on function public.complete_lesson(uuid, smallint[]) to authenticated;
