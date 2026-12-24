-- Sprint 6 (messaging) rules. Run with: npx supabase test db
-- Relies on supabase/seed.sql (Mak Siti 11111111-..., senior; Aminah 22222222-...,
-- her caregiver; Admin 33333333-...).
begin;
create extension if not exists pgtap with schema extensions;
select plan(50);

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

-- A caregiver linked to nobody, and two more seniors for the channels.
insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, created_at, updated_at)
values
  ('00000000-0000-0000-0000-000000000000', '44444444-4444-4444-8444-444444444444',
   'authenticated', 'authenticated', 'stranger@demo.babushka.test',
   '{"full_name":"Stranger","role":"caregiver"}', now(), now()),
  ('00000000-0000-0000-0000-000000000000', '55555555-5555-4555-8555-555555555555',
   'authenticated', 'authenticated', 'pak.ali@demo.babushka.test',
   '{"full_name":"Pak Ali","role":"senior"}', now(), now()),
  ('00000000-0000-0000-0000-000000000000', '66666666-6666-4666-8666-666666666666',
   'authenticated', 'authenticated', 'auntie.mei@demo.babushka.test',
   '{"full_name":"Auntie Mei","role":"senior"}', now(), now());

-- Family chat ----------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
create temp table fam as
  select public.get_or_create_direct_conversation('22222222-2222-4222-8222-222222222222') as id;
grant select on fam to authenticated;
select isnt((select id from fam), null, 'Mak Siti opens a family chat with Aminah');
-- In a real chat time passes between joining and the first message; in this
-- test everything happens at the same now(), so start the read marks earlier.
select pg_temp.act_as_superuser();
update public.conversation_members set last_read_at = now() - interval '1 hour'
 where conversation_id = (select id from fam);
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select is(public.get_or_create_direct_conversation('22222222-2222-4222-8222-222222222222'),
  (select id from fam), 'opening it again gives the same chat');

insert into public.messages (conversation_id, sender_id, body)
values ((select id from fam), auth.uid(), E'  Selamat pagi\x07 Aminah\r\n\n\n\nJumpa nanti  ');
select is((select body from public.messages where conversation_id = (select id from fam)),
  E'Selamat pagi Aminah\n\nJumpa nanti',
  'text is trimmed, control characters removed and empty lines limited');

select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fam), auth.uid(), E' \n\t ') $$,
  'BB003', null, 'an empty message is refused');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fam), auth.uid(), repeat('a', 1001)) $$,
  'BB003', null, 'more than 1,000 characters is refused');
select lives_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fam), auth.uid(), repeat('a', 1000)) $$,
  'exactly 1,000 characters is fine');
select is((select count(*)::int from public.messages), 2,
  'she sees her two messages');

-- Strangers
select pg_temp.act_as('44444444-4444-4444-8444-444444444444');
select throws_ok(
  $$ select public.get_or_create_direct_conversation('11111111-1111-4111-8111-111111111111') $$,
  'BB004', null, 'a stranger cannot start a chat with her');
select is((select count(*)::int from public.messages), 0, 'a stranger reads nothing');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fam), auth.uid(), 'hello') $$,
  'BB004', null, 'a stranger cannot write into her family chat');
select is((select count(*)::int from public.my_conversations()), 0, 'and has no chats');

-- Aminah
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is((select count(*)::int from public.messages), 2, 'Aminah reads the family chat');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fam), '11111111-1111-4111-8111-111111111111', 'I am Siti') $$,
  '42501', null, 'nobody can send as someone else');
select is((select unread from public.my_conversations() where conversation_id = (select id from fam)),
  2, 'her inbox shows two unread');
select is((select other_name from public.my_conversations() where conversation_id = (select id from fam)),
  'Mak Siti', 'with the other person''s name');
select public.mark_read((select id from fam));
select is((select unread from public.my_conversations() where conversation_id = (select id from fam)),
  0, 'marking it read clears the count');

update public.conversation_members set is_moderator = true where user_id = auth.uid();
update public.messages set body = 'changed';
select pg_temp.act_as_superuser();
select is((select count(*)::int from public.conversation_members
           where is_moderator and user_id = '22222222-2222-4222-8222-222222222222'), 0,
  'a member cannot make themself a moderator');
select is((select count(*)::int from public.messages where body = 'changed'), 0,
  'nobody can rewrite a message directly');

select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
delete from public.conversation_members where conversation_id = (select id from fam);
select pg_temp.act_as_superuser();
select is((select count(*)::int from public.conversation_members
           where conversation_id = (select id from fam)), 2,
  'nobody can leave a family chat (it lasts while the link does)');

select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select is((select count(*)::int from public.messages where conversation_id = (select id from fam)),
  0, 'the admin cannot read family chats');

-- Blocking --------------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
insert into public.user_blocks (blocker_id, blocked_id)
values (auth.uid(), '22222222-2222-4222-8222-222222222222');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fam), auth.uid(), 'hi') $$,
  'BB001', null, 'after she blocks Aminah, she cannot send');
select is((select can_post from public.my_conversations() where conversation_id = (select id from fam)),
  false, 'and the inbox says so');
select is((select name from public.my_blocks()), 'Aminah', 'People you blocked lists Aminah');
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fam), auth.uid(), 'Mak?') $$,
  'BB001', null, 'and Aminah cannot send to her');
select is((select count(*)::int from public.user_blocks), 0,
  'Aminah cannot see who blocked her');
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
delete from public.user_blocks where blocked_id = '22222222-2222-4222-8222-222222222222';
select lives_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fam), auth.uid(), 'Sorry, wrong button') $$,
  'unblocking lets them talk again');

-- Channels --------------------------------------------------------------------------
select is((select count(*)::int from public.list_channels()), 4, 'the four demo channels are listed');
select is((select count(*)::int from public.list_channels() where joined), 2,
  'two of them joined by Mak Siti in the demo');
create temp table cooking as
  select id from public.list_channels() where topic = 'health-wellbeing';
grant select on cooking to authenticated;

select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select throws_ok(
  $$ insert into public.conversation_members (conversation_id, user_id)
     values ((select id from cooking), auth.uid()) $$,
  '42501', null, 'caregivers do not join channels');

select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
insert into public.conversation_members (conversation_id, user_id)
values ((select id from cooking), auth.uid());
select throws_ok(
  $$ insert into public.conversation_members (conversation_id, user_id, is_moderator)
     values ((select id from list_channels() where topic = 'faith-community'), auth.uid(), true) $$,
  '42501', null, 'nobody joins as a moderator');

select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
insert into public.conversation_members (conversation_id, user_id)
values ((select id from cooking), auth.uid());
insert into public.messages (conversation_id, sender_id, body)
values ((select id from cooking), auth.uid(), 'Rendang needs patience.');

select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select is((select count(*)::int from public.messages where conversation_id = (select id from cooking)),
  1, 'Mak Siti sees Pak Ali''s channel message');
select is((select joined from public.list_channels() where topic = 'health-wellbeing'), true,
  'the list shows she joined');
select is((select string_agg(name, ', ' order by name) from public.conversation_people((select id from cooking))),
  'Admin, Mak Siti, Pak Ali', 'people in the channel: names only');
select is((select count(*)::int from public.conversation_people((select id from fam))), 2,
  'and in her family chat');
select pg_temp.act_as('44444444-4444-4444-8444-444444444444');
select is((select count(*)::int from public.conversation_people((select id from cooking))), 0,
  'someone outside the channel cannot list its people');

select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
insert into public.user_blocks (blocker_id, blocked_id)
values (auth.uid(), '55555555-5555-4555-8555-555555555555');
select is((select count(*)::int from public.messages where conversation_id = (select id from cooking)),
  0, 'after she blocks Pak Ali, his channel messages are hidden from her');
delete from public.user_blocks where blocked_id = '55555555-5555-4555-8555-555555555555';

-- Reports and moderation ------------------------------------------------------------
create temp table ali_msg as
  select id from public.messages where body = 'Rendang needs patience.';
grant select on ali_msg to authenticated;
insert into public.reports (reporter_id, message_id, conversation_id, category, reason)
values (auth.uid(), (select id from ali_msg), (select id from cooking), 'scam', 'Asked for my bank code');
select is((select count(*)::int from public.reports), 1, 'she reports a message and can see her report');

select pg_temp.act_as('44444444-4444-4444-8444-444444444444');
select throws_ok(
  $$ insert into public.reports (reporter_id, message_id, category, reason)
     values (auth.uid(), (select id from ali_msg), 'rude', 'x') $$,
  '42501', null, 'nobody can report a message they cannot see');

select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select is((select count(*)::int from public.reports), 0, 'Pak Ali cannot see the report');
select throws_ok($$ select * from public.moderation_queue() $$, '42501', null,
  'only the admin sees the queue');
select throws_ok(
  $$ select public.remove_message((select id from public.messages where body = 'Sorry, wrong button')) $$,
  null, 'nobody removes another person''s message');

select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select is((select count(*)::int from public.moderation_queue() where status = 'open'), 1,
  'the admin sees one open report');
select is((select reported_id from public.moderation_queue()),
  '55555555-5555-4555-8555-555555555555'::uuid,
  'the queue links to the person who wrote the message (Sprint 7)');
select public.moderate_report((select id from public.reports), 'ban');
select is((select (status::text, action) from public.reports), ('actioned'::text, 'banned'::text),
  'banning closes the report');
select is((select body from public.removed_messages), 'Rendang needs patience.',
  'the admin keeps the words of the removed message');
select is((select count(*)::int from public.audit_log where action = 'moderate_report'), 1,
  'and the action is in the audit log');

select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select is((select (body, deleted_at is not null) from public.messages where id = (select id from ali_msg)),
  ('-'::text, true), 'members only see that it was removed');

select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from cooking), auth.uid(), 'Hello again') $$,
  'BB001', null, 'a banned person cannot post in channels');

-- Leaving and the rate limit --------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
delete from public.conversation_members
 where conversation_id = (select id from cooking) and user_id = auth.uid();
select is((select joined from public.list_channels() where topic = 'health-wellbeing'), false,
  'she can leave a channel');

select pg_temp.act_as('66666666-6666-4666-8666-666666666666');
insert into public.conversation_members (conversation_id, user_id)
values ((select id from cooking), auth.uid());
insert into public.messages (conversation_id, sender_id, body)
select (select id from cooking), auth.uid(), 'Message ' || n from generate_series(1, 30) n;
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from cooking), auth.uid(), 'One more') $$,
  'BB002', null, 'the 31st message in a minute is refused');

select * from finish();
rollback;
