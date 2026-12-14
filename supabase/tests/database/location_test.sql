-- Sprint 3 (location sharing and safe zones) rules. Run with: npx supabase test db
-- Relies on the demo data in supabase/seed.sql:
--   Mak Siti (senior) 11111111-..., Aminah (caregiver, all permissions) 22222222-...
--   Safe zones "Home" (5.3560, 100.3010, 200 m) and "Klinik Kesihatan" (150 m)
begin;
create extension if not exists pgtap with schema extensions;
select plan(36);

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

-- Sends a position [p_north] metres north of Home, as Mak Siti.
create or replace function pg_temp.ping(p_north double precision, p_accuracy real default 10)
returns void language sql as $$
  insert into public.location_pings (senior_id, latitude, longitude, accuracy_m)
  values ('11111111-1111-4111-8111-111111111111',
          5.3560 + p_north / 111195.0, 100.3010, p_accuracy);
$$;

create or replace function pg_temp.events() returns text[] language sql as $$
  select coalesce(array_agg(g.name || ':' || e.event::text order by e.id), '{}')
  from public.geofence_events e join public.geofences g on g.id = e.geofence_id;
$$;

insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, created_at, updated_at)
values ('00000000-0000-0000-0000-000000000000', '44444444-4444-4444-8444-444444444444',
        'authenticated', 'authenticated', 'stranger@demo.babushka.test',
        '{"full_name":"Stranger","role":"caregiver"}', now(), now());

select cmp_ok(
  abs(public.distance_m(5, 100, 6, 100) - 111195), '<', 1::double precision,
  'distance_m: one degree of latitude is about 111.2 km');

-- Positions and zone events ----------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');

select lives_ok($$ select pg_temp.ping(0) $$,
  'the senior can send a position while Aminah may see it');
select is(pg_temp.events(), '{}'::text[],
  'the first position is not reported as arriving anywhere');
select is(
  (select array_agg(g.name || ':' || s.inside order by g.name)
     from public.geofence_states s join public.geofences g on g.id = s.geofence_id),
  array['Home:true', 'Klinik Kesihatan:false'],
  'the first position records which zones the senior is in');

insert into public.location_pings (senior_id, latitude, longitude, recorded_at)
values (auth.uid(), 5.3560, 100.3010, '2020-01-01');
select cmp_ok(
  (select max(recorded_at) from public.location_pings), '>', now() - interval '1 minute',
  'the time of a position is set by the server, not the phone');

select pg_temp.ping(1500);
select is(pg_temp.events(), array['Home:exit'], 'walking 1.5 km away: left Home');

select pg_temp.ping(150);
select is(pg_temp.events(), array['Home:exit', 'Home:enter'], 'back within 200 m: arrived Home');

select pg_temp.ping(215);
select is(pg_temp.events(), array['Home:exit', 'Home:enter'],
  'just past the edge (215 m of 200 m) is not reported as leaving');

select pg_temp.ping(1500, 500);
select is(pg_temp.events(), array['Home:exit', 'Home:enter'],
  'a vague position (500 m uncertain) is ignored');

-- The clinic is about 380 m north and 490 m west of Home.
insert into public.location_pings (senior_id, latitude, longitude, accuracy_m)
values (auth.uid(), 5.3594, 100.2966, 15);
select is(pg_temp.events(), array['Home:exit', 'Home:enter', 'Home:exit', 'Klinik Kesihatan:enter'],
  'going to the clinic: left Home, arrived at the clinic');

select throws_ok(
  $$ insert into public.geofence_events (geofence_id, senior_id, event)
     select id, auth.uid(), 'enter' from public.geofences limit 1 $$,
  '42501', null, 'the phone cannot write zone events itself');

-- What caregivers see ------------------------------------------------------------
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is((select count(*)::int from public.geofence_events), 4,
  'Aminah (location on) sees the zone events');
select is(
  (select inside from public.geofence_states s join public.geofences g on g.id = s.geofence_id
   where g.name = 'Klinik Kesihatan'),
  true, 'Aminah sees that Mak Siti is at the clinic now');

select pg_temp.act_as('44444444-4444-4444-8444-444444444444');
select is(
  (select count(*)::int from public.location_pings) + (select count(*)::int from public.geofences)
  + (select count(*)::int from public.geofence_events) + (select count(*)::int from public.geofence_states),
  0, 'an unlinked caregiver sees no positions, zones or events');
select throws_ok(
  $$ insert into public.geofences (senior_id, name, latitude, longitude, radius_m)
     values ('11111111-1111-4111-8111-111111111111', 'Fake', 5, 100, 100) $$,
  '42501', null, 'an unlinked caregiver cannot add a safe zone');

-- Safe zones ----------------------------------------------------------------------
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
insert into public.geofences (senior_id, name, latitude, longitude, radius_m, created_by)
values ('11111111-1111-4111-8111-111111111111', 'Masjid', 5.3600, 100.3050, 100,
        '44444444-4444-4444-8444-444444444444');
select is(
  (select created_by from public.geofences where name = 'Masjid'),
  '22222222-2222-4222-8222-222222222222'::uuid,
  'who added a zone is recorded by the database');

update public.geofences set radius_m = 300 where name = 'Klinik Kesihatan';
select is(
  (select count(*)::int from public.geofence_states s join public.geofences g on g.id = s.geofence_id
   where g.name = 'Klinik Kesihatan'),
  0, 'resizing a zone starts it afresh (no false "left")');

select throws_ok(
  $$ update public.geofences set senior_id = '44444444-4444-4444-8444-444444444444'
     where name = 'Masjid' $$,
  '42501', null, 'a zone cannot be moved to someone else');

delete from public.geofences where name = 'Masjid';

select pg_temp.act_as_superuser();
select is(
  (select array_agg(action order by id) from public.audit_log
   where target_table = 'geofences' and actor_id = '22222222-2222-4222-8222-222222222222'
     and created_at >= now()),  -- this test run only (now() = when it began)
  array['zone.added', 'zone.changed', 'zone.removed'], 'safe zone changes are audited');

-- Drawn shapes ---------------------------------------------------------------------
-- A 300 m square around (5.3700, 100.3100), about 1.6 km north-east of Home.
select is(public.boundary_problem(
  '[[5.368643,100.308647],[5.368643,100.311353],[5.371357,100.311353],[5.371357,100.308647]]'),
  null, 'a drawn square is a usable shape');
select is(public.boundary_problem('[[5.3686,100.3086],[5.3714,100.3114]]'),
  'corners', 'two corners are not a shape');
select is(public.boundary_problem(
  '[[5.368643,100.308647],[5.368643,100.311353],[5.371357,100.308647],[5.371357,100.311353]]'),
  'crossing', 'corners in a bow-tie order (sides crossing) are refused');
select is(public.boundary_problem(
  '[[5.37,100.3086],[5.37,100.3114],[5.37009,100.3114],[5.37009,100.3086]]'),
  'narrow', 'a strip 10 m wide is too thin for GPS');

select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
insert into public.geofences (senior_id, name, latitude, longitude, radius_m, boundary)
values ('11111111-1111-4111-8111-111111111111', 'Park', 0, 0, 50,
  '[[5.368643,100.308647],[5.368643,100.311353],[5.371357,100.311353],[5.371357,100.308647]]');
select ok(
  (select abs(latitude - 5.37) < 0.0001 and abs(longitude - 100.31) < 0.0001
          and radius_m between 210 and 215
     from public.geofences where name = 'Park'),
  'a drawn shape gets its middle and size from its corners');
select throws_ok(
  $$ insert into public.geofences (senior_id, name, latitude, longitude, radius_m, boundary)
     values ('11111111-1111-4111-8111-111111111111', 'Bad', 0, 0, 50,
       '[[5.368643,100.308647],[5.368643,100.311353],[5.371357,100.308647],[5.371357,100.311353]]') $$,
  '22023', null, 'a shape with crossing sides cannot be saved');

create or replace function pg_temp.park_ping(p_north double precision) returns text[] language sql as $$
  insert into public.location_pings (senior_id, latitude, longitude, accuracy_m)
  values ('11111111-1111-4111-8111-111111111111', 5.37 + p_north / 110540.0, 100.31, 10);
  select coalesce(array_agg(e.event::text order by e.id), '{}')
    from public.geofence_events e join public.geofences g on g.id = e.geofence_id
   where g.name = 'Park';
$$;
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select pg_temp.park_ping(0);
select is(pg_temp.park_ping(400), array['exit'],
  'walking 250 m past the drawn edge: left the drawn place');
select is(pg_temp.park_ping(160), array['exit'],
  'just outside the drawn edge (10 m) is not reported as arriving or leaving');
select is(pg_temp.park_ping(50), array['exit', 'enter'],
  'back inside the drawn shape: arrived');

-- SOS with a position --------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select public.raise_sos();
select is(
  (select latitude from public.sos_events where status = 'active'), null,
  'an SOS can be sent without a position');
select is(
  public.raise_sos(5.3561, 100.3011, 12),
  (select id from public.sos_events where status = 'active'),
  'pressing again keeps the same SOS');
select is(
  (select array[latitude, longitude] from public.sos_events where status = 'active'),
  array[5.3561, 100.3011]::double precision[], 'the position is added to the open SOS');
select throws_ok($$ select public.raise_sos(5.3561, null) $$,
  '22023', null, 'half a position is refused');

-- Turning location off for everyone -----------------------------------------------
select pg_temp.act_as_superuser();
update public.senior_caregivers set can_view_location = false
where senior_id = '11111111-1111-4111-8111-111111111111';

select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select throws_ok($$ select pg_temp.ping(0) $$, '42501', null,
  'with location off for everyone, the phone cannot store a position');

select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is((select count(*)::int from public.location_pings), 0,
  'with location off, Aminah sees no positions');

-- Retention -------------------------------------------------------------------------
select pg_temp.act_as_superuser();
update public.location_pings set recorded_at = now() - interval '31 days'
where id = (select min(id) from public.location_pings);
select is(
  public.purge_old_location_pings(), 1::bigint,
  'positions older than 30 days are deleted');
select ok(
  exists (select 1 from cron.job where jobname = 'purge-old-location-data'),
  'the 30-day clean-up runs every day');

select * from finish();
rollback;
