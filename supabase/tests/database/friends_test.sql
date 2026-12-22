-- Sprint 6.1 (friends, delivery and read marks, typing) rules.
-- Run with: npx supabase test db
-- Relies on supabase/seed.sql (Mak Siti 11111111-..., senior, phone +60120000001,
-- in the Phone & tech tips and Hobbies & recipes channels; Aminah 22222222-...,
-- her caregiver; Admin 33333333-...).
begin;
create extension if not exists pgtap with schema extensions;
select plan(57);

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

-- Pak Ali shares the recipes channel with Mak Siti. Auntie Mei shares no
-- channel with her. Uncle Lim accepts requests by phone; Puan Rose doesn't.
-- A caregiver linked to nobody plays the stranger.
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
   '{"full_name":"Auntie Mei","role":"senior"}', now(), now()),
  ('00000000-0000-0000-0000-000000000000', '77777777-7777-4777-8777-777777777777',
   'authenticated', 'authenticated', 'uncle.lim@demo.babushka.test',
   '{"full_name":"Uncle Lim","role":"senior"}', now(), now()),
  ('00000000-0000-0000-0000-000000000000', '88888888-8888-4888-8888-888888888888',
   'authenticated', 'authenticated', 'puan.rose@demo.babushka.test',
   '{"full_name":"Puan Rose","role":"senior"}', now(), now());
update public.profiles set phone = '+60120000007' where id = '77777777-7777-4777-8777-777777777777';
update public.profiles set phone = '+60120000008', friend_requests_by_phone = false
 where id = '88888888-8888-4888-8888-888888888888';
create temp table recipes as
  select id from public.conversations where topic = 'hobbies-recipes';
grant select on recipes to authenticated;
insert into public.conversation_members (conversation_id, user_id)
values ((select id from recipes), '55555555-5555-4555-8555-555555555555');

-- Asking ---------------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select throws_ok(
  $$ select public.get_or_create_direct_conversation('55555555-5555-4555-8555-555555555555') $$,
  'BB004', null, 'she cannot start a chat with someone who is not a friend');
select throws_ok(
  $$ insert into public.friendships (requester_id, addressee_id)
     values (auth.uid(), '55555555-5555-4555-8555-555555555555') $$,
  '42501', null, 'nobody writes friendships directly');
select is(public.send_friend_request('55555555-5555-4555-8555-555555555555'), 'sent',
  'she asks Pak Ali from the channel they share');
select is((select state from public.my_friends()), 'outgoing',
  'she sees it waiting for an answer');
select throws_ok(
  $$ select public.respond_friend_request('55555555-5555-4555-8555-555555555555', true) $$,
  '42501', null, 'she cannot accept her own request');
select throws_ok(
  $$ select public.get_or_create_direct_conversation('55555555-5555-4555-8555-555555555555') $$,
  'BB004', null, 'still no chat while the request waits');
select is(public.send_friend_request('11111111-1111-4111-8111-111111111111'), 'refused',
  'nobody can ask themself');

select pg_temp.act_as('66666666-6666-4666-8666-666666666666');
select is(public.send_friend_request('11111111-1111-4111-8111-111111111111'), 'refused',
  'someone who shares no channel with her cannot ask from a channel');
select is((select count(*)::int from public.friendships), 0,
  'and sees nobody else''s friendships');

select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is(public.send_friend_request_by_phone('0120000001'), 'refused',
  'caregivers do not make friends (they have family chat)');

select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select is((select state from public.my_friends()), 'incoming', 'Pak Ali sees her request');
select isnt((select shared_channel from public.my_friends()), null,
  'with the channel they share');
select lives_ok(
  $$ select public.respond_friend_request('11111111-1111-4111-8111-111111111111', true) $$,
  'Pak Ali accepts');
select is((select state from public.my_friends()), 'friend', 'they are friends');

-- Chatting and marks ---------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
create temp table fr as
  select public.get_or_create_direct_conversation('55555555-5555-4555-8555-555555555555') as id;
grant select on fr to authenticated;
select isnt((select id from fr), null, 'now she can start a chat with her friend');
select lives_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fr), auth.uid(), 'Salam Pak Ali') $$,
  'and send a message');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fr), '55555555-5555-4555-8555-555555555555', 'Pretending') $$,
  '42501', null, 'nobody can send as the other person');
select is((select is_family from public.my_conversations() where conversation_id = (select id from fr)),
  false, 'her inbox shows it as a friend, not family');

-- Everything in a test runs at one now(); put the marks and the message in the past.
select pg_temp.act_as_superuser();
update public.conversation_members
   set last_read_at = now() - interval '1 hour', last_delivered_at = now() - interval '1 hour'
 where conversation_id = (select id from fr);
update public.messages set created_at = now() - interval '30 minutes'
 where conversation_id = (select id from fr);

select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select ok((select delivered_at < now() - interval '30 minutes' from public.chat_marks((select id from fr))),
  'before Pak Ali''s app has it, it is only Sent');
select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select public.mark_delivered();
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select ok((select delivered_at >= now() and read_at < now() - interval '30 minutes'
           from public.chat_marks((select id from fr))),
  'his app received it: Delivered, not Seen');
update public.conversation_members set last_read_at = now()
 where conversation_id = (select id from fr) and user_id = '55555555-5555-4555-8555-555555555555';
select ok((select read_at < now() - interval '30 minutes' from public.chat_marks((select id from fr))),
  'she cannot move his read mark');
select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select public.mark_read((select id from fr));
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select ok((select read_at >= now() from public.chat_marks((select id from fr))),
  'he opened the chat: Seen');
select pg_temp.act_as('44444444-4444-4444-8444-444444444444');
select is((select count(*)::int from public.chat_marks((select id from fr))), 0,
  'a stranger sees no marks');
select is((select count(*)::int from public.messages where conversation_id = (select id from fr)), 0,
  'and no messages');
select throws_ok(
  $$ select public.get_or_create_direct_conversation('55555555-5555-4555-8555-555555555555') $$,
  'BB004', null, 'and cannot start a chat with Pak Ali');

-- Typing signals -------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select ok(public.may_signal('typing:' || (select id from fr)), 'she can signal typing to her friend');
select ok(not public.may_signal('typing:' || (select id from recipes)), 'no typing signals in channels');
select ok(not public.may_signal('typing:not-a-chat'), 'a made-up topic is refused');
select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select ok(public.may_signal('typing:' || (select id from fr)), 'he can signal typing to her');
select pg_temp.act_as('66666666-6666-4666-8666-666666666666');
select ok(not public.may_signal('typing:' || (select id from fr)), 'someone else cannot listen in');
select is((select count(*)::int from pg_policies where schemaname = 'realtime'
           and tablename = 'messages' and policyname like 'typing:%'), 2,
  'the private Realtime channel checks the same rule for listening and sending');

-- People in a channel ----------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select is((select friendship from public.conversation_people((select id from recipes))
           where user_id = '55555555-5555-4555-8555-555555555555'), 'friend',
  'in the channel, Pak Ali shows as her friend');
select is((select can_befriend from public.conversation_people((select id from recipes))
           where user_id = '33333333-3333-4333-8333-333333333333'), false,
  'the admin cannot be asked to be a friend');

-- An ex-friend -----------------------------------------------------------------------
select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select lives_ok($$ select public.remove_friend('11111111-1111-4111-8111-111111111111') $$,
  'Pak Ali removes her as a friend');
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fr), auth.uid(), 'Are you there?') $$,
  'BB004', null, 'an ex-friend cannot send');
select is((select count(*)::int from public.messages where conversation_id = (select id from fr)), 1,
  'but she can still read the old messages');
select is((select can_post from public.my_conversations() where conversation_id = (select id from fr)),
  false, 'and her inbox shows the chat as closed');
select ok(not public.may_signal('typing:' || (select id from fr)), 'no typing signals with an ex-friend');
select is((select count(*)::int from public.chat_marks((select id from fr))), 0,
  'no marks from an ex-friend');
select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select is((select count(*)::int from public.conversation_members
           where conversation_id = (select id from fr)
             and user_id = '11111111-1111-4111-8111-111111111111'), 0,
  'and the ex-friend no longer sees her marks at all');

-- Blocking ends a friendship -----------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select is(public.send_friend_request('55555555-5555-4555-8555-555555555555'), 'sent', 'she asks again');
select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select is(public.send_friend_request('11111111-1111-4111-8111-111111111111'), 'accepted',
  'asking back accepts her request');
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
insert into public.user_blocks (blocker_id, blocked_id)
values (auth.uid(), '55555555-5555-4555-8555-555555555555');
select is((select count(*)::int from public.my_friends()), 0, 'blocking him ends the friendship');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from fr), auth.uid(), 'Hello') $$,
  'BB001', null, 'and nothing can be sent');
select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select is(public.send_friend_request('11111111-1111-4111-8111-111111111111'), 'refused',
  'and he cannot ask her again');

-- By phone number ----------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select is(public.send_friend_request_by_phone('012-000 0007'), 'sent',
  'she asks Uncle Lim by his phone number');
select is(public.send_friend_request_by_phone('+60120000008'), 'refused',
  'Puan Rose does not take requests by phone');
select is(public.send_friend_request_by_phone('0129999999'), 'refused',
  'a number nobody uses gets the same answer');
select pg_temp.act_as('77777777-7777-4777-8777-777777777777');
select lives_ok(
  $$ select public.respond_friend_request('11111111-1111-4111-8111-111111111111', false) $$,
  'Uncle Lim declines');
select is((select count(*)::int from public.my_friends()), 0, 'it leaves his list');
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select is((select count(*)::int from public.my_friends()), 0,
  'and hers, without telling her it was declined');
select is(public.send_friend_request_by_phone('0120000007'), 'refused',
  'she cannot ask him again for 30 days');
select pg_temp.act_as('77777777-7777-4777-8777-777777777777');
select is(public.send_friend_request_by_phone('60120000001'), 'sent',
  'but the person who declined may ask her later');
select lives_ok($$ select public.cancel_friend_request('11111111-1111-4111-8111-111111111111') $$,
  'and cancel it');
select is((select count(*)::int from public.my_friends()), 0, 'the request is gone');

-- Settings and the daily limit ----------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select public.set_friend_requests_by_phone(false);
select is(public.friend_requests_by_phone(), false, 'she can turn off requests by phone');
-- So far today she tried 7 times (Pak Ali twice, herself once, four numbers).
select public.send_friend_request('66666666-6666-4666-8666-666666666666') from generate_series(1, 3);
select throws_ok(
  $$ select public.send_friend_request_by_phone('0120000007') $$,
  'BB006', null, 'the 11th request in a day is refused');

select * from finish();
rollback;
