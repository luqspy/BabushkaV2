-- Sprint 5.5 (memory book and nudges) rules. Run with: npx supabase test db
-- Relies on supabase/seed.sql (Mak Siti 11111111-..., senior; Aminah 22222222-...,
-- her caregiver; Admin 33333333-...). A stranger caregiver is added here.
begin;
create extension if not exists pgtap with schema extensions;
select plan(22);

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

insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, created_at, updated_at)
values ('00000000-0000-0000-0000-000000000000', '44444444-4444-4444-8444-444444444444',
        'authenticated', 'authenticated', 'stranger@demo.babushka.test',
        '{"full_name":"Stranger","role":"caregiver"}', now(), now());

select ok('memory' = any(enum_range(null::public.ai_mode)::text[]),
  'memory conversations have their own AI mode');

-- The senior writes and shares ----------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select lives_ok(
  $$ insert into public.memory_stories (id, senior_id, topic, title, body)
       values ('b1000000-0000-4000-8000-000000000001',
               '11111111-1111-4111-8111-111111111111', 'festivals',
               'Hari Raya in Kelantan', 'Mak sewed new baju kurung for us.') $$,
  'the senior saves a story');
select throws_ok(
  $$ insert into public.memory_stories (senior_id, topic, title, body)
       values ('22222222-2222-4222-8222-222222222222', 'school', 'x', 'y') $$,
  '42501', null, 'but not in someone else''s name');
select throws_ok(
  $$ insert into public.memory_stories (senior_id, topic, title, body)
       values ('11111111-1111-4111-8111-111111111111', 'gossip', 'x', 'y') $$,
  '23514', null, 'topics are from the list');
select throws_ok(
  $$ insert into public.memory_stories (senior_id, topic, title, body)
       values ('11111111-1111-4111-8111-111111111111', 'school', '  ', 'y') $$,
  '23514', null, 'a story needs a title');
select lives_ok(
  $$ update public.memory_stories set title = 'Raya at home'
      where id = 'b1000000-0000-4000-8000-000000000001' $$,
  'she can change the words');
select throws_ok(
  $$ insert into public.memory_story_shares (story_id, senior_id, caregiver_id)
       values ('b1000000-0000-4000-8000-000000000001',
               '11111111-1111-4111-8111-111111111111',
               '44444444-4444-4444-8444-444444444444') $$,
  '23503', null, 'she cannot share with someone not linked to her');

-- Not shared yet: family see nothing ------------------------------------------------
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is((select count(*)::int from public.memory_stories), 0,
  'family see no story until she shares it');
select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select is((select count(*)::int from public.memory_stories), 0,
  'admins never see private life stories');

select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select lives_ok(
  $$ insert into public.memory_story_shares (story_id, senior_id, caregiver_id)
       values ('b1000000-0000-4000-8000-000000000001',
               '11111111-1111-4111-8111-111111111111',
               '22222222-2222-4222-8222-222222222222') $$,
  'she shares it with Aminah');

-- Shared: Aminah reads and sends a heart ---------------------------------------------
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is((select title from public.memory_stories), 'Raya at home',
  'Aminah can read the shared story');
select lives_ok(
  $$ update public.memory_stories set title = 'Changed' $$,
  'an attempt to change it is ignored by row-level security');
select is((select count(*)::int from public.memory_stories where title = 'Changed'), 0,
  'so the story is unchanged: only she can change it');
select is((select seen_at is null from public.memory_story_shares), true,
  'it is new to her');
select lives_ok(
  $$ select public.mark_story_seen('b1000000-0000-4000-8000-000000000001') $$,
  'opening it marks it seen');
select is((select seen_at is not null from public.memory_story_shares), true,
  'and it is no longer new');
select lives_ok(
  $$ insert into public.memory_story_hearts (story_id, caregiver_id)
       values ('b1000000-0000-4000-8000-000000000001',
               '22222222-2222-4222-8222-222222222222') $$,
  'she sends a heart');

select pg_temp.act_as('44444444-4444-4444-8444-444444444444');
select is((select count(*)::int from public.memory_stories), 0,
  'a stranger sees nothing');
select throws_ok(
  $$ insert into public.memory_story_hearts (story_id, caregiver_id)
       values ('b1000000-0000-4000-8000-000000000001',
               '44444444-4444-4444-8444-444444444444') $$,
  '42501', null, 'and cannot send a heart');

select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select is((select count(*)::int from public.memory_story_hearts), 1,
  'the senior sees the heart');

-- Unlinking removes the share ----------------------------------------------------
select pg_temp.act_as_superuser();
delete from public.senior_caregivers
 where senior_id = '11111111-1111-4111-8111-111111111111'
   and caregiver_id = '22222222-2222-4222-8222-222222222222';
select is((select count(*)::int from public.memory_story_shares), 0,
  'removing the link removes every share');

-- Nudges: once a day, only from the Edge Function --------------------------------
select is(
  public.take_nudge('11111111-1111-4111-8111-111111111111', null) and
  not public.take_nudge('11111111-1111-4111-8111-111111111111', null),
  true, 'at most one nudge a day');

select * from finish();
rollback;
