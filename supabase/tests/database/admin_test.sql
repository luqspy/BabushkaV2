-- Sprint 7 (admin web) rules.
-- Run with: npx supabase test db
-- Relies on supabase/seed.sql (Mak Siti 11111111-..., senior, phone
-- +60120000001; Aminah 22222222-..., her caregiver; Admin 33333333-...) and
-- supabase/seeds/learning.sql (six published courses).
begin;
create extension if not exists pgtap with schema extensions;
select plan(74);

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

-- Pak Ali and Uncle Lim are friends and share the recipes group. Pak Ali's
-- son (a caregiver) is linked to him. Puan Rose has nobody yet.
insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, created_at, updated_at)
values
  ('00000000-0000-0000-0000-000000000000', '44444444-4444-4444-8444-444444444444',
   'authenticated', 'authenticated', 'son@demo.babushka.test',
   '{"full_name":"Ali Junior","role":"caregiver"}', now(), now()),
  ('00000000-0000-0000-0000-000000000000', '55555555-5555-4555-8555-555555555555',
   'authenticated', 'authenticated', 'pak.ali@demo.babushka.test',
   '{"full_name":"Pak Ali","role":"senior"}', now(), now()),
  ('00000000-0000-0000-0000-000000000000', '77777777-7777-4777-8777-777777777777',
   'authenticated', 'authenticated', 'uncle.lim@demo.babushka.test',
   '{"full_name":"Uncle Lim","role":"senior"}', now(), now()),
  ('00000000-0000-0000-0000-000000000000', '88888888-8888-4888-8888-888888888888',
   'authenticated', 'authenticated', 'puan.rose@demo.babushka.test',
   '{"full_name":"Puan Rose","role":"senior"}', now(), now());
insert into public.senior_caregivers (senior_id, caregiver_id)
values ('55555555-5555-4555-8555-555555555555', '44444444-4444-4444-8444-444444444444');
insert into public.friendships (requester_id, addressee_id, status, responded_at)
values ('55555555-5555-4555-8555-555555555555', '77777777-7777-4777-8777-777777777777',
        'accepted', now());
create temp table ids (name text primary key, id uuid);
grant select on ids to authenticated;
insert into ids values
  ('recipes', (select id from public.conversations where topic = 'hobbies-recipes')),
  ('friend_chat', gen_random_uuid()),
  ('family_chat', gen_random_uuid());
insert into public.conversation_members (conversation_id, user_id)
values ((select id from ids where name = 'recipes'), '55555555-5555-4555-8555-555555555555'),
       ((select id from ids where name = 'recipes'), '77777777-7777-4777-8777-777777777777');
insert into public.conversations (id, kind) values
  ((select id from ids where name = 'friend_chat'), 'direct'),
  ((select id from ids where name = 'family_chat'), 'direct');
insert into public.conversation_members (conversation_id, user_id) values
  ((select id from ids where name = 'friend_chat'), '55555555-5555-4555-8555-555555555555'),
  ((select id from ids where name = 'friend_chat'), '77777777-7777-4777-8777-777777777777'),
  ((select id from ids where name = 'family_chat'), '55555555-5555-4555-8555-555555555555'),
  ((select id from ids where name = 'family_chat'), '44444444-4444-4444-8444-444444444444');

-- Only admins -------------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select throws_ok($$ select public.admin_stats() $$, '42501', null,
  'a senior cannot read the statistics');
select throws_ok($$ select * from public.admin_find_users('') $$, '42501', null,
  'a senior cannot search accounts');
select throws_ok(
  $$ select public.admin_set_suspended('77777777-7777-4777-8777-777777777777', true, 'Spam in groups') $$,
  '42501', null, 'a senior cannot suspend anyone');
select throws_ok(
  $$ select public.admin_save_course(null, '{"en":"Mine"}', '{"en":"Mine"}', 'safety', 1, 5, 'shield') $$,
  '42501', null, 'a senior cannot write courses');
select throws_ok($$ select * from public.admin_audit_log() $$, '42501', null,
  'a senior cannot read the audit log');
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select throws_ok(
  $$ select public.admin_set_role('22222222-2222-4222-8222-222222222222', 'admin', 'I want to') $$,
  '42501', null, 'a caregiver cannot make themself admin');
select throws_ok(
  $$ update public.profiles set role = 'admin' where id = auth.uid() $$,
  '42501', null, 'nor by changing their profile');

-- A suspended admin is not an admin.
select pg_temp.act_as_superuser();
insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, created_at, updated_at)
values ('00000000-0000-0000-0000-000000000000', '99999999-9999-4999-8999-999999999999',
        'authenticated', 'authenticated', 'admin2@demo.babushka.test',
        '{"full_name":"Second Admin","role":"caregiver"}', now(), now());
update public.profiles set role = 'admin', is_suspended = true
 where id = '99999999-9999-4999-8999-999999999999';
select pg_temp.act_as('99999999-9999-4999-8999-999999999999');
select throws_ok($$ select public.admin_stats() $$, '42501', null,
  'a suspended admin cannot read the statistics');

-- People ---------------------------------------------------------------------------------
select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select is((select count(*)::int from public.admin_find_users('siti')), 1,
  'the admin finds Mak Siti by name');
select is((select full_name from public.admin_find_users('012-000 0001')), 'Mak Siti',
  'and by her phone number, written the Malaysian way');
select is((select count(*)::int from public.admin_find_users('', 'senior', null)), 4,
  'and can list seniors only');
select is(jsonb_array_length(public.admin_user_details('11111111-1111-4111-8111-111111111111') -> 'links'), 1,
  'a person''s page shows who she is linked to');
select ok(not (public.admin_user_details('11111111-1111-4111-8111-111111111111') ?| array['medicines', 'location', 'messages']),
  'and nothing about her health, places or chats');

select throws_ok(
  $$ select public.admin_set_suspended(auth.uid(), true, 'Testing myself') $$,
  'BB009', null, 'an admin cannot suspend themself');
select throws_ok(
  $$ select public.admin_set_suspended('55555555-5555-4555-8555-555555555555', true, 'no') $$,
  'BB013', null, 'a suspension needs a reason of at least 5 characters');
select throws_ok(
  $$ update public.profiles set is_suspended = true
      where id = '55555555-5555-4555-8555-555555555555' $$,
  '42501', null, 'the admin cannot suspend by editing the profile (no reason, no log)');
select lives_ok(
  $$ select public.admin_set_suspended('55555555-5555-4555-8555-555555555555', true,
                                       'Sent the same advert to every group') $$,
  'the admin suspends Pak Ali with a reason');
select is((select details ->> 'reason' from public.audit_log
            where action = 'user.suspended'
              and target_id = '55555555-5555-4555-8555-555555555555'),
  'Sent the same advert to every group', 'the reason is in the audit log');
select is(public.admin_user_details('55555555-5555-4555-8555-555555555555') -> 'suspension' ->> 'reason',
  'Sent the same advert to every group', 'and on his page');

select throws_ok(
  $$ select public.admin_set_role(auth.uid(), 'caregiver', 'Stepping down') $$,
  'BB009', null, 'an admin cannot remove their own admin role');
select throws_ok(
  $$ select public.admin_set_role('11111111-1111-4111-8111-111111111111', 'caregiver', 'Picked the wrong role') $$,
  'BB011', null, 'a senior linked to family cannot become a caregiver');
select throws_ok(
  $$ select public.admin_set_role('77777777-7777-4777-8777-777777777777', 'caregiver', 'Picked the wrong role') $$,
  'BB011', null, 'nor can a senior with friends');
select lives_ok(
  $$ select public.admin_set_role('88888888-8888-4888-8888-888888888888', 'caregiver', 'Picked the wrong role') $$,
  'a senior linked to nobody can become a caregiver');
select lives_ok(
  $$ select public.admin_set_role('88888888-8888-4888-8888-888888888888', 'admin', 'Joins the support team') $$,
  'any admin can make another admin');
select is((select count(*)::int from public.audit_log where action = 'user.role_changed'), 2,
  'both role changes are in the audit log');
select pg_temp.act_as('88888888-8888-4888-8888-888888888888');
select lives_ok($$ select public.admin_stats() $$, 'the new admin can use the console');
select lives_ok(
  $$ select public.admin_set_role('33333333-3333-4333-8333-333333333333', 'caregiver', 'Handing over') $$,
  'and can remove another admin while one remains');
select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select throws_ok($$ select public.admin_stats() $$, '42501', null,
  'who then has no admin access');
select pg_temp.act_as_superuser();
update public.profiles set role = 'admin' where id = '33333333-3333-4333-8333-333333333333';

-- What suspension does --------------------------------------------------------------------
select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from ids where name = 'recipes'), auth.uid(), 'Cheap watches!') $$,
  'BB007', null, 'suspended: he cannot write in groups');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from ids where name = 'friend_chat'), auth.uid(), 'Hello Lim') $$,
  'BB007', null, 'nor to a friend');
select throws_ok(
  $$ select public.send_friend_request_by_phone('012-000 0001') $$,
  'BB007', null, 'nor send friend requests');
select lives_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from ids where name = 'family_chat'), auth.uid(), 'Pick me up at 5') $$,
  'but he can still write to his family');
select lives_ok($$ select public.raise_sos() $$, 'and raise an SOS');
select lives_ok(
  $$ insert into public.checkins (senior_id, checkin_date) values (auth.uid(), current_date) $$,
  'and check in');
select pg_temp.act_as('77777777-7777-4777-8777-777777777777');
select throws_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from ids where name = 'friend_chat'), auth.uid(), 'Are you there?') $$,
  'BB004', null, 'his friend cannot write to him while he is paused');
select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select lives_ok(
  $$ select public.admin_set_suspended('55555555-5555-4555-8555-555555555555', false,
                                       'Promised to stop posting adverts') $$,
  'the admin lifts the suspension');
select pg_temp.act_as('55555555-5555-4555-8555-555555555555');
select lives_ok(
  $$ insert into public.messages (conversation_id, sender_id, body)
     values ((select id from ids where name = 'friend_chat'), auth.uid(), 'Sorry Lim') $$,
  'and he can write to his friend again');

-- Privacy ------------------------------------------------------------------------------------
select pg_temp.act_as_superuser();
insert into public.medications (senior_id, name) values ('11111111-1111-4111-8111-111111111111', 'Metformin');
select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select is((select count(*)::int from public.medications), 0, 'admins cannot read medicines');
select is((select count(*)::int from public.checkins), 0, 'nor check-ins');
select is((select count(*)::int from public.sos_events), 0, 'nor SOS events');

-- Statistics -------------------------------------------------------------------------------
select is(public.admin_mask(0), 0::bigint, 'zero is shown as zero');
select is(public.admin_mask(4), null::bigint, '1 to 4 is hidden');
select is(public.admin_mask(5), 5::bigint, '5 or more is shown');
select is(public.admin_stats() -> 'people' -> 'seniors', 'null'::jsonb,
  'three seniors are shown as "fewer than 5"');
select is(jsonb_array_length(public.admin_stats() -> 'weekly_active'), 12,
  'the chart has 12 weeks');
select is(jsonb_array_length(public.admin_stats() -> 'courses'), 6,
  'every course has a row');

-- Course editor ------------------------------------------------------------------------------
select throws_ok(
  $$ insert into public.courses (slug, category, title, summary)
     values ('sneaky', 'safety', '{"en":"x"}', '{"en":"x"}') $$,
  '42501', null, 'courses are written only through the editor functions');
create temp table c (id uuid);
grant all on c to authenticated;
insert into c select public.admin_save_course(null, '{"en":"Paying bills online"}',
  '{"en":"Pay electricity and water bills safely."}', 'finance', 2, 15, 'account_balance');
select is((select is_published from public.courses where id = (select id from c)), false,
  'a new course starts as a draft');
select is((select count(*)::int from public.badges where course_id = (select id from c)), 1,
  'and gets its own badge');
select throws_ok(
  $$ select public.admin_set_course_published((select id from c), true) $$,
  'BB008', null, 'a course without lessons cannot be published');
create temp table l (id uuid);
grant all on l to authenticated;
insert into l select public.admin_save_lesson(null, (select id from c),
  '{"en":"Your bill"}', '{"en":"Find the **account number**."}',
  '[{"prompt":{"en":"Where is it?"},"options":[{"en":"Top"},{"en":"Bottom"}],"correct_index":0}]');
select throws_ok(
  $$ select public.admin_set_course_published((select id from c), true) $$,
  'BB014', null, 'nor one with Malay missing');
select pg_temp.act_as_superuser();
create temp table one_start as
  select id from public.courses where is_published order by sort_order limit 1;
grant select on one_start to authenticated;
insert into public.enrollments (user_id, course_id)
  select '55555555-5555-4555-8555-555555555555', id from one_start;
select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select is((select started from public.admin_courses() where id = (select id from one_start)),
  null::bigint, 'the course list hides that 1 to 4 people started a course');
select pg_temp.act_as_superuser();
delete from public.enrollments where course_id = (select id from one_start);
select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select ok((select 'lesson 1 question 1' = any(missing_malay) from public.admin_courses() where id = (select id from c)),
  'the editor is told exactly what still needs Malay');
select throws_ok(
  $$ select public.admin_save_lesson((select id from l), null, '{"en":"Your bill"}', '{"en":"Text"}',
       '[{"prompt":{"en":"Q"},"options":[{"en":"A"},{"en":"B"}],"correct_index":2}]') $$,
  'BB008', null, 'a quiz answer must be one of its options');
select lives_ok(
  $$ select public.admin_save_course((select id from c),
       '{"en":"Paying bills online","ms":"Membayar bil dalam talian"}',
       '{"en":"Pay electricity and water bills safely.","ms":"Bayar bil elektrik dan air dengan selamat."}',
       'finance', 2, 15, 'account_balance') $$,
  'Malay is added to the course');
select lives_ok(
  $$ select public.admin_save_lesson((select id from l), null,
       '{"en":"Your bill","ms":"Bil anda"}',
       '{"en":"Find the **account number**.","ms":"Cari **nombor akaun**."}',
       '[{"prompt":{"en":"Where is it?","ms":"Di mana?"},"options":[{"en":"Top","ms":"Atas"},{"en":"Bottom","ms":"Bawah"}],"correct_index":0}]') $$,
  'and to its lesson and quiz');
select lives_ok(
  $$ select public.admin_set_course_published((select id from c), true) $$,
  'and then it is published');
select throws_ok(
  $$ select public.admin_save_lesson((select id from l), null, '{"en":"Your bill"}',
       '{"en":"Find the account number."}', '[]') $$,
  'BB014', null, 'a published course cannot lose its Malay');
insert into l select public.admin_save_lesson(null, (select id from c),
  '{"en":"Paying","ms":"Membayar"}', '{"en":"Tap **Pay**.","ms":"Tekan **Bayar**."}', '[]');
select lives_ok(
  $$ select public.admin_move_lesson((select id from l offset 1), true) $$,
  'a lesson moves up');
select is((select title ->> 'en' from public.lessons
            where course_id = (select id from c) and position = 1),
  'Paying', 'and the order changes');
select lives_ok(
  $$ select public.admin_delete_lesson((select id from l limit 1)) $$,
  'a lesson nobody started can be deleted');
select is((select position from public.lessons where course_id = (select id from c)), 1,
  'and the rest are numbered again');

select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select is((select count(*)::int from public.courses where id = (select id from c)), 1,
  'seniors see the published course');
select pg_temp.act_as_superuser();
insert into public.enrollments (user_id, course_id)
values ('11111111-1111-4111-8111-111111111111', (select id from c));
select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select throws_ok(
  $$ select public.admin_delete_course((select id from c)) $$,
  'BB012', null, 'a course someone started cannot be deleted');
select lives_ok(
  $$ select public.admin_set_course_published((select id from c), false) $$,
  'but it can be unpublished');

-- Group bans --------------------------------------------------------------------------------
select pg_temp.act_as_superuser();
insert into public.channel_bans (user_id, reason) values ('77777777-7777-4777-8777-777777777777', 'spam');
select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select is((select count(*)::int from public.admin_channel_bans()), 1, 'the admin sees the ban');
delete from public.channel_bans;
select is((select count(*)::int from public.channel_bans), 1,
  'a ban cannot be lifted by deleting it (no reason, no log)');
select lives_ok(
  $$ select public.admin_lift_channel_ban('77777777-7777-4777-8777-777777777777', 'Apologised to the group') $$,
  'it is lifted with a reason');
select is((select count(*)::int from public.channel_bans), 0, 'and is gone');

-- Audit log -----------------------------------------------------------------------------------
select ok((select count(*) from public.admin_audit_log()) > 0, 'the admin reads the audit log');
select is((select count(*)::int from public.admin_audit_log(0, 'sos.raised')), 0,
  'which leaves out SOS, medicine and safe-zone entries');
select ok((public.admin_audit_filters() -> 'actions') ? 'course.published',
  'the filters list the actions');
select pg_temp.act_as_superuser();
select throws_ok($$ update public.audit_log set action = 'nothing' $$, '42501', null,
  'nobody can change an audit entry');
select throws_ok($$ delete from public.audit_log $$, '42501', null,
  'or delete one');

select * from finish();
rollback;
