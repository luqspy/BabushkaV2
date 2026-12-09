-- Row-level security tests. Run with: npx supabase test db
-- Relies on the demo data in supabase/seed.sql.
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

-- Helpers -------------------------------------------------------------------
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

-- Fixtures: a second caregiver with no link, created as if by self sign-up
-- (asking for admin, which must be ignored).
insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, created_at, updated_at)
values ('00000000-0000-0000-0000-000000000000', '44444444-4444-4444-8444-444444444444',
        'authenticated', 'authenticated', 'stranger@demo.babushka.test',
        '{"full_name":"Stranger","role":"admin"}', now(), now());

select is(
  (select role::text from public.profiles where id = '44444444-4444-4444-8444-444444444444'),
  'senior',
  'sign-up cannot request the admin role'
);
update public.profiles set role = 'caregiver' where id = '44444444-4444-4444-8444-444444444444';

-- Linked caregiver -------------------------------------------------------------
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');

select is((select count(*)::int from public.medications), 2,
  'linked caregiver sees the senior''s medications');
select is((select count(*)::int from public.geofences), 2,
  'linked caregiver with location permission sees geofences');
select throws_ok(
  $$ update public.profiles set role = 'admin' where id = auth.uid() $$,
  '42501', null, 'caregiver cannot promote themself to admin');
update public.senior_caregivers set can_view_health = false, relationship = 'tampered'
where caregiver_id = auth.uid();
select pg_temp.act_as_superuser();
select is(
  (select relationship from public.senior_caregivers
   where caregiver_id = '22222222-2222-4222-8222-222222222222'),
  'Daughter', 'caregiver cannot change the link or its permissions');
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');

-- Unlinked caregiver -------------------------------------------------------------
select pg_temp.act_as('44444444-4444-4444-8444-444444444444');

select is((select count(*)::int from public.medications), 0,
  'unlinked caregiver sees no medications');
select is((select count(*)::int from public.profiles where id = '11111111-1111-4111-8111-111111111111'), 0,
  'unlinked caregiver cannot see the senior''s profile');
select is((select count(*)::int from public.courses), 4,
  'any signed-in user sees published courses');

-- Senior revokes health sharing -------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
update public.senior_caregivers set can_view_health = false
where caregiver_id = '22222222-2222-4222-8222-222222222222';

select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is((select count(*)::int from public.medications), 0,
  'caregiver loses access when the senior revokes health sharing');

-- Pairing flow -------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
create temp table pairing as select public.create_pairing_code() as code;
grant select on pairing to authenticated;
select matches((select code from pairing), '^[0-9]{6}$', 'senior gets a 6-digit pairing code');
select throws_ok(
  $$ select public.redeem_pairing_code((select code from pairing)) $$,
  '42501', null, 'a senior cannot redeem a pairing code');

select pg_temp.act_as('44444444-4444-4444-8444-444444444444');
select throws_ok($$ select public.redeem_pairing_code('000000') $$,
  'P0002', null, 'wrong code is rejected');
select is(public.redeem_pairing_code((select code from pairing)),
  '11111111-1111-4111-8111-111111111111'::uuid, 'caregiver redeems the code');
select is((select count(*)::int from public.profiles where id = '11111111-1111-4111-8111-111111111111'), 1,
  'newly linked caregiver can see the senior''s profile');
select is((select count(*)::int from public.geofences), 0,
  'new link does not share location until the senior allows it');

-- AI privacy -------------------------------------------------------------------------
select pg_temp.act_as_superuser();
insert into public.ai_sessions (id, user_id, mode)
values ('e0000000-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111', 'companion');
insert into public.ai_messages (session_id, role, content)
values ('e0000000-0000-4000-8000-000000000001', 'user', 'I feel lonely today');

select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select is((select count(*)::int from public.ai_messages), 0,
  'admins cannot read private (unflagged) AI conversations');

select * from finish();
rollback;
