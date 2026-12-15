-- Sprint 4 (learning) rules. Run with: npx supabase test db
-- Relies on supabase/seed.sql (Mak Siti 11111111-..., senior; Aminah 22222222-...,
-- her caregiver; Admin 33333333-...) and supabase/seeds/learning.sql (six
-- published courses, 21 lessons with two questions each, nine badges).
begin;
create extension if not exists pgtap with schema extensions;
select plan(24);

create or replace function pg_temp.act_as(p_user uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims',
    json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
end $$;

create or replace function pg_temp.act_as_superuser() returns void language plpgsql as $$
begin
  execute 'reset role';
  perform set_config('request.jwt.claims', '', true);
end $$;

-- Answers every question of a lesson right (or wrong, with p_right = false).
create or replace function pg_temp.finish(p_lesson uuid, p_right boolean default true)
returns jsonb language sql as $$
  select public.complete_lesson(p_lesson, coalesce((
    select array_agg(case when p_right then correct_index
                          else (correct_index + 1) % jsonb_array_length(options) end
                     order by position)::smallint[]
      from public.quiz_questions where lesson_id = p_lesson), '{}'));
$$;

-- Content -----------------------------------------------------------------------
select is((select count(*)::int from public.courses where is_published), 6,
  'six published courses');
select is(
  (select count(*)::int from public.lessons l
    where not exists (select 1 from public.quiz_questions q where q.lesson_id = l.id)),
  0, 'every lesson has a quiz');
select is(
  (select count(*)::int from public.courses c, jsonb_object_keys(c.title) k where k = 'ms'),
  6, 'every course has a Bahasa Melayu title');
select throws_ok(
  $$ insert into public.quiz_questions (lesson_id, position, prompt, options, correct_index)
     values ('d0000000-0000-4000-8000-000000000101', 9, '{"en":"?"}',
             '[{"en":"a"},{"en":"b"}]', 2) $$,
  '23514', null, 'a right answer must be one of the options');
select throws_ok(
  $$ insert into public.badges (slug, kind, title, description)
     values ('no-course', 'course', '{"en":"x"}', '{"en":"x"}') $$,
  '23514', null, 'a course badge must name its course');

-- Only complete_lesson() writes progress and badges ---------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');

select throws_ok(
  $$ insert into public.lesson_progress (user_id, lesson_id, quiz_score)
     values (auth.uid(), 'd0000000-0000-4000-8000-000000000101', 100) $$,
  '42501', null, 'a senior cannot write progress directly');
select throws_ok(
  $$ insert into public.user_badges (user_id, badge_slug)
     values (auth.uid(), 'digital-champion') $$,
  '42501', null, 'a senior cannot give themselves a badge');
select throws_ok(
  $$ select public.complete_lesson('d0000000-0000-4000-8000-000000000101', '{1}') $$,
  '22023', null, 'one answer for each question is required');
select throws_ok(
  $$ select public.complete_lesson('d0000000-0000-4000-8000-000000000101', '{1,7}') $$,
  '22023', null, 'an answer must be one of the options');

-- Grading, best score, badges ----------------------------------------------------------
select is(
  public.complete_lesson('d0000000-0000-4000-8000-000000000101', '{1,0}'),
  '{"score": 100, "right": 2, "questions": 2, "course_finished": false,
    "new_badges": ["first-step", "full-marks"]}'::jsonb,
  'all right first time: 100, First step and Full marks');
select is(
  pg_temp.finish('d0000000-0000-4000-8000-000000000101', false) ->> 'score', '0',
  'a later try is graded on its own');
select is(
  (select quiz_score::int from public.lesson_progress
    where lesson_id = 'd0000000-0000-4000-8000-000000000101'),
  100, 'the best score is kept');
select is(
  pg_temp.finish('d0000000-0000-4000-8000-000000000102') -> 'new_badges', '[]'::jsonb,
  'badges are only awarded once');
select is(
  (select count(*)::int from public.enrollments where completed_at is not null),
  0, 'the course is not finished halfway');

select pg_temp.finish('d0000000-0000-4000-8000-000000000103');
select is(
  pg_temp.finish('d0000000-0000-4000-8000-000000000104'),
  '{"score": 100, "right": 2, "questions": 2, "course_finished": true,
    "new_badges": ["phone-explorer"]}'::jsonb,
  'the last lesson finishes the course and gives its badge');
select is(
  (select count(*)::int from public.enrollments
    where course_id = 'c0000000-0000-4000-8000-000000000001' and completed_at is not null),
  1, 'the finished course is recorded');

-- Every course finished: Digital champion.
select pg_temp.finish(l.id) from public.lessons l
 where l.course_id <> 'c0000000-0000-4000-8000-000000000001'
   and l.id <> 'd0000000-0000-4000-8000-000000000603'
 order by l.course_id, l.position;
select is(
  pg_temp.finish('d0000000-0000-4000-8000-000000000603') -> 'new_badges',
  '["smart-shopper", "digital-champion"]'::jsonb,
  'finishing the last course gives its badge and Digital champion');
select is((select count(*)::int from public.user_badges), 9, 'all nine badges earned');

-- Privacy ----------------------------------------------------------------------------
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is((select count(*)::int from public.lesson_progress), 0,
  'a linked caregiver does not see the senior''s lessons');
select is((select count(*)::int from public.user_badges), 0,
  'a linked caregiver does not see the senior''s badges');
select throws_ok(
  $$ select public.complete_lesson('d0000000-0000-4000-8000-000000000101', '{1,0}') $$,
  '42501', null, 'only seniors take lessons');

select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select is((select count(*)::int from public.lesson_progress
            where user_id = '11111111-1111-4111-8111-111111111111'), 21,
  'an admin can read progress (for platform statistics)');

-- Unpublished courses --------------------------------------------------------------------
select pg_temp.act_as_superuser();
update public.courses set is_published = false
 where id = 'c0000000-0000-4000-8000-000000000006';
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select is((select count(*)::int from public.courses), 5,
  'a senior does not see an unpublished course');
select throws_ok(
  $$ select pg_temp.finish('d0000000-0000-4000-8000-000000000601') $$,
  '42501', null, 'a lesson of an unpublished course cannot be completed');

select * from finish();
rollback;
