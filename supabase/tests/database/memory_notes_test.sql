-- Sprint 5.6 (memory notes, AI limits) rules. Run with: npx supabase test db
-- Relies on supabase/seed.sql (Mak Siti 11111111-..., senior; Aminah 22222222-...,
-- her caregiver; Admin 33333333-...).
begin;
create extension if not exists pgtap with schema extensions;
select plan(20);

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

-- Stands in for the Edge Function (service role) adding one message's notes.
create or replace function pg_temp.note(p_topics jsonb, p_events jsonb default '[]')
returns int language sql as $$
  select public.record_memory_notes('11111111-1111-4111-8111-111111111111', p_topics, p_events)
$$;

select is(public.ai_limits()->>'per_minute', '10', 'ten AI requests a minute (was six)');
select is(public.ai_limits()->>'per_day', '60', 'still sixty a day');

-- Without her yes, nothing is noted ------------------------------------------------------
select is(pg_temp.note('[{"key":"place:muar","kind":"place","label":"Muar"}]'), 0,
  'no notes before she says yes');
select is((select count(*)::int from public.memory_topics), 0, 'and none stored');

insert into public.consents (user_id, consent_type, granted)
values ('11111111-1111-4111-8111-111111111111', 'memory_notes', true);

-- Noting ----------------------------------------------------------------------------------
select is(pg_temp.note(
  '[{"key":"place:muar","kind":"place","label":"Muar"},
    {"key":"theme:cooking","kind":"theme","label":"cooking"}]',
  '[{"type":"marriage","year":1968,"age":19,"quote":"Saya kahwin di Muar pada tahun 1968."}]'),
  3, 'after her yes, topics and an event are noted');
select pg_temp.note('[{"key":"place:muar","kind":"place","label":"Muar"}]',
  '[{"type":"marriage","year":1968,"age":null,"quote":"Kahwin tahun 1968."}]');
select is((select mentions from public.memory_topics where note_key = 'place:muar'), 2,
  'a second message adds a mention, not a new note');
select is((select mentions from public.memory_events where event_type = 'marriage'), 2,
  'the same event and year is one note');
select is((select age from public.memory_events where event_type = 'marriage'), 19,
  'and keeps the age it already had');

-- Old scores fade: 60 days later, a score of 4 is worth 1 before the new mention.
update public.memory_topics set score = 4, last_at = now() - interval '60 days'
 where note_key = 'theme:cooking';
select pg_temp.note('[{"key":"theme:cooking","kind":"theme","label":"cooking"}]');
select ok((select abs(score - 2) < 0.01 from public.memory_topics where note_key = 'theme:cooking'),
  'the score halves every 30 days, then grows by one');

-- Who can see and change them -------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select is((select count(*)::int from public.memory_topics), 2, 'she reads her topics');
select is((select count(*)::int from public.memory_events), 1, 'and her events');
select throws_ok(
  $$ insert into public.memory_topics (senior_id, note_key, kind, label)
       values ('11111111-1111-4111-8111-111111111111', 'x:y', 'theme', 'x') $$,
  '42501', null, 'she cannot write notes herself (only the rules do)');
select throws_ok(
  $$ select public.record_memory_notes('11111111-1111-4111-8111-111111111111', '[]', '[]') $$,
  '42501', null, 'nor call the function that records them');

select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is((select count(*)::int from public.memory_topics), 0, 'family never see her notes');
select is((select count(*)::int from public.memory_events), 0, 'nor her life events');
select throws_ok(
  $$ select public.remove_memory_note('topic',
       (select id from public.memory_topics limit 1)) $$,
  'P0002', null, 'and cannot remove them');

-- She removes one: it is not noted again ----------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select lives_ok(
  format($$ select public.remove_memory_note('topic', %s) $$,
    (select id from public.memory_topics where note_key = 'place:muar')),
  'she removes a note');
select pg_temp.act_as_superuser();
select pg_temp.note('[{"key":"place:muar","kind":"place","label":"Muar"}]');
select is((select count(*)::int from public.memory_topics where note_key = 'place:muar'), 0,
  'a removed note is not noted again');
select is((select count(*)::int from public.memory_note_blocks where key_hash ~ '^[0-9a-f]{64}$'), 1,
  'only a fingerprint of it is kept, not the words');

-- Saying no deletes everything ----------------------------------------------------------------
insert into public.consents (user_id, consent_type, granted)
values ('11111111-1111-4111-8111-111111111111', 'memory_notes', false);
select ok(
  (select count(*) from public.memory_topics) = 0
  and (select count(*) from public.memory_events) = 0
  and (select count(*) from public.memory_note_blocks) = 0,
  'turning notes off deletes every note and fingerprint');

select * from finish();
rollback;
