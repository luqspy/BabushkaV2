-- =============================================================================
-- Babushka! — Courses and learning
-- Localised text is stored as jsonb: {"en": "...", "ms": "..."}; "en" is required.
-- =============================================================================

create type public.course_category as enum (
  'device_basics', 'safety', 'communication', 'finance', 'daily_life', 'health'
);

create or replace function public.is_localized(p jsonb)
returns boolean
language sql immutable
set search_path = ''
as $$
  select jsonb_typeof(p) = 'object' and coalesce(p ->> 'en', '') <> '';
$$;

create table public.courses (
  id                uuid primary key default gen_random_uuid(),
  slug              text not null unique check (slug ~ '^[a-z0-9-]+$'),
  category          public.course_category not null,
  difficulty        smallint not null default 1 check (difficulty between 1 and 3),
  estimated_minutes smallint not null default 10 check (estimated_minutes > 0),
  title             jsonb not null check (public.is_localized(title)),
  summary           jsonb not null check (public.is_localized(summary)),
  icon              text not null default 'school',
  sort_order        int not null default 0,
  is_published      boolean not null default false,
  created_by        uuid references public.profiles (id) on delete set null,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

create table public.lessons (
  id         uuid primary key default gen_random_uuid(),
  course_id  uuid not null references public.courses (id) on delete cascade,
  position   int not null check (position > 0),
  title      jsonb not null check (public.is_localized(title)),
  body       jsonb not null check (public.is_localized(body)), -- markdown per locale
  media_url  text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (course_id, position)
);

create table public.quiz_questions (
  id            uuid primary key default gen_random_uuid(),
  lesson_id     uuid not null references public.lessons (id) on delete cascade,
  position      int not null check (position > 0),
  prompt        jsonb not null check (public.is_localized(prompt)),
  -- array of localized option objects
  options       jsonb not null check (jsonb_typeof(options) = 'array' and jsonb_array_length(options) between 2 and 5),
  correct_index smallint not null check (correct_index >= 0),
  explanation   jsonb check (explanation is null or public.is_localized(explanation)),
  unique (lesson_id, position)
);

create table public.enrollments (
  user_id      uuid not null references public.profiles (id) on delete cascade,
  course_id    uuid not null references public.courses (id) on delete cascade,
  enrolled_at  timestamptz not null default now(),
  completed_at timestamptz,
  primary key (user_id, course_id)
);
create index enrollments_course_idx on public.enrollments (course_id);

create table public.lesson_progress (
  user_id      uuid not null references public.profiles (id) on delete cascade,
  lesson_id    uuid not null references public.lessons (id) on delete cascade,
  completed_at timestamptz not null default now(),
  quiz_score   smallint check (quiz_score between 0 and 100),
  primary key (user_id, lesson_id)
);
create index lesson_progress_lesson_idx on public.lesson_progress (lesson_id);

create trigger courses_updated_at before update on public.courses
  for each row execute function public.set_updated_at();
create trigger lessons_updated_at before update on public.lessons
  for each row execute function public.set_updated_at();

alter table public.courses         enable row level security;
alter table public.lessons         enable row level security;
alter table public.quiz_questions  enable row level security;
alter table public.enrollments     enable row level security;
alter table public.lesson_progress enable row level security;

create policy "courses: published visible to users, all to admin"
  on public.courses for select to authenticated
  using (is_published or public.is_admin());
create policy "courses: admin writes"
  on public.courses for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "lessons: visible when course is"
  on public.lessons for select to authenticated
  using (exists (select 1 from public.courses c
                 where c.id = course_id and (c.is_published or public.is_admin())));
create policy "lessons: admin writes"
  on public.lessons for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "quiz: visible when lesson is"
  on public.quiz_questions for select to authenticated
  using (exists (select 1 from public.lessons l join public.courses c on c.id = l.course_id
                 where l.id = lesson_id and (c.is_published or public.is_admin())));
create policy "quiz: admin writes"
  on public.quiz_questions for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "enrollments: own, linked caregiver, admin read"
  on public.enrollments for select to authenticated
  using (public.can_access_senior(user_id, 'profile'));
create policy "enrollments: own writes"
  on public.enrollments for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "progress: own, linked caregiver, admin read"
  on public.lesson_progress for select to authenticated
  using (public.can_access_senior(user_id, 'profile'));
create policy "progress: own writes"
  on public.lesson_progress for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
