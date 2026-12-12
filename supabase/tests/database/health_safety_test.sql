-- Sprint 2 (health and safety) rules. Run with: npx supabase test db
-- Relies on the demo data in supabase/seed.sql:
--   Mak Siti (senior) 11111111-..., Aminah (caregiver, all permissions) 22222222-...
--   Metformin a0000000-...-0001 at 08:00 and 20:00
begin;
create extension if not exists pgtap with schema extensions;
select plan(31);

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

-- A caregiver with no link to Mak Siti.
insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, created_at, updated_at)
values ('00000000-0000-0000-0000-000000000000', '44444444-4444-4444-8444-444444444444',
        'authenticated', 'authenticated', 'stranger@demo.babushka.test',
        '{"full_name":"Stranger","role":"caregiver"}', now(), now());

-- Medicines --------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');

-- Yesterday Mak Siti took her morning Metformin (history, written directly).
select pg_temp.act_as_superuser();
insert into public.dose_logs (schedule_id, senior_id, scheduled_for, status)
select s.id, '11111111-1111-4111-8111-111111111111',
       (current_date - 1 + time '08:00') at time zone 'Asia/Kuala_Lumpur', 'taken'
from public.medication_schedules s
where s.medication_id = 'a0000000-0000-4000-8000-000000000001' and s.time_of_day = '08:00';
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');

-- Moving the evening dose to 1 pm keeps the 8 am time (and its history).
select lives_ok(
  $$ select public.save_medicine(
       'a0000000-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111',
       'Metformin', '500 mg', 'Take with food', 'white',
       '[{"time":"08:00","days":[7,6,5,4,3,2,1]},{"time":"13:00","days":[1,2,3,4,5,6,7]}]') $$,
  'the senior can change their medicine times');
select is(
  (select array_agg(time_of_day::text order by time_of_day) from public.medication_schedules
   where medication_id = 'a0000000-0000-4000-8000-000000000001'),
  array['08:00:00', '13:00:00'], 'times are replaced: 8 am kept, 8 pm gone, 1 pm added');
select is((select count(*)::int from public.dose_logs), 1,
  'changing times keeps the dose history of times that stayed');

select throws_ok(
  $$ select public.save_medicine(null, '11111111-1111-4111-8111-111111111111',
       'Panadol', null, null, null, '[]') $$,
  '22023', null, 'a medicine needs at least one time');

-- The pill picture is saved with the medicine; unknown pictures are refused.
select public.save_medicine(null, '11111111-1111-4111-8111-111111111111',
  'Picture test', '5 mg', null, 'white', '[{"time":"21:00","days":[1,2,3,4,5,6,7]}]',
  'white_round');
select is((select pill_look from public.medications where name = 'Picture test'),
  'white_round', 'the picked pill picture is saved');
select throws_ok(
  $$ select public.save_medicine(null, '11111111-1111-4111-8111-111111111111',
       'Fake', null, null, null, '[{"time":"09:00","days":[1]}]', 'blue_star') $$,
  '23514', null, 'only the pill pictures the app offers can be saved');

-- "I took it" works from two hours before the dose time to two hours after.
select lives_ok(
  $$ insert into public.dose_logs (schedule_id, senior_id, scheduled_for, status)
     select id, auth.uid(), now() + interval '30 minutes', 'taken'
     from public.medication_schedules
     where medication_id = 'a0000000-0000-4000-8000-000000000001' limit 1 $$,
  'a dose can be marked as taken within two hours before its time');
select throws_ok(
  $$ insert into public.dose_logs (schedule_id, senior_id, scheduled_for, status)
     select id, auth.uid(), now() + interval '3 hours', 'taken'
     from public.medication_schedules
     where medication_id = 'a0000000-0000-4000-8000-000000000001' limit 1 $$,
  '42501', null, 'a dose cannot be marked more than two hours before its time');
select throws_ok(
  $$ insert into public.dose_logs (schedule_id, senior_id, scheduled_for, status)
     select id, auth.uid(), now() - interval '3 hours', 'taken'
     from public.medication_schedules
     where medication_id = 'a0000000-0000-4000-8000-000000000001' limit 1 $$,
  '42501', null, 'a missed dose cannot be marked as taken hours later');

-- Two hours normally; half the gap when the same medicine's times are close.
select is(
  (select public.dose_window(id) from public.medication_schedules
   where medication_id = 'a0000000-0000-4000-8000-000000000001' and time_of_day = '08:00'),
  interval '2 hours', '8 am and 1 pm: each dose has the full two hours');
select public.save_medicine(null, auth.uid(), 'Antibiotic', null, null, 'white',
  '[{"time":"08:00","days":[1,2,3,4,5,6,7]},{"time":"11:00","days":[1,2,3,4,5,6,7]}]');
select is(
  (select public.dose_window(s.id) from public.medication_schedules s
   join public.medications m on m.id = s.medication_id
   where m.name = 'Antibiotic' and s.time_of_day = '11:00'),
  interval '1 hour 30 minutes', '8 am and 11 am: each window shrinks to half the gap');

-- Undo works within the hour; yesterday's dose stays as it was.
delete from public.dose_logs where senior_id = auth.uid();
select is((select count(*)::int from public.dose_logs), 1,
  'the senior can undo "I took it", but not change an old dose');

select pg_temp.act_as_superuser();
select throws_ok(
  $$ insert into public.dose_logs (schedule_id, senior_id, scheduled_for, status)
     select id, '11111111-1111-4111-8111-111111111111', now() + interval '3 days', 'taken'
     from public.medication_schedules limit 1 $$,
  '23514', null, 'a dose cannot be logged days ahead, even by the server');

-- The caregiver sets up a medicine for their mother; this is recorded.
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select lives_ok(
  $$ select public.save_medicine(null, '11111111-1111-4111-8111-111111111111',
       'Vitamin D', '1 tablet', null, 'yellow', '[{"time":"09:00","days":[1,3,5]}]') $$,
  'a caregiver with health access can add a medicine');
select is((select count(*)::int from public.medications where is_active), 5,
  'the caregiver sees the new medicine');
select throws_ok(
  $$ insert into public.dose_logs (schedule_id, senior_id, scheduled_for, status)
     select id, '11111111-1111-4111-8111-111111111111', now(), 'taken'
     from public.medication_schedules limit 1 $$,
  '42501', null, 'only the senior can say a dose was taken');
select pg_temp.act_as_superuser();
select is(
  (select count(*)::int from public.audit_log
   where action = 'medicine.added' and actor_id = '22222222-2222-4222-8222-222222222222'),
  1, 'a medicine added by a caregiver is written to the audit log');

select pg_temp.act_as('44444444-4444-4444-8444-444444444444');
select throws_ok(
  $$ select public.save_medicine(null, '11111111-1111-4111-8111-111111111111',
       'Fake', null, null, null, '[{"time":"09:00","days":[1]}]') $$,
  '42501', null, 'an unlinked caregiver cannot add a medicine');

-- Check-ins ----------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select lives_ok(
  $$ insert into public.checkins (senior_id, checkin_date) values (auth.uid(), current_date) $$,
  'the senior checks in for today');
select throws_ok(
  $$ insert into public.checkins (senior_id, checkin_date) values (auth.uid(), current_date - 3) $$,
  '42501', null, 'a check-in cannot be back-filled');
update public.checkins set mood = 4, note = 'Went for a walk'
where senior_id = auth.uid() and checkin_date = current_date;

select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is((select mood from public.checkins where checkin_date = current_date), 4::smallint,
  'the caregiver sees the mood added after checking in');
select lives_ok(
  $$ insert into public.checkin_settings (senior_id, due_by, updated_by)
     values ('11111111-1111-4111-8111-111111111111', '10:00', auth.uid()) $$,
  'a caregiver who gets alerts sets the check-in time');

select pg_temp.act_as('44444444-4444-4444-8444-444444444444');
select is((select count(*)::int from public.checkins), 0,
  'an unlinked caregiver sees no check-ins');
-- An update by someone without access matches no row and changes nothing.
update public.checkin_settings set due_by = '21:00', updated_by = auth.uid();
select pg_temp.act_as_superuser();
select is((select due_by::text from public.checkin_settings), '10:00:00',
  'an unlinked caregiver cannot change the check-in time');

-- SOS ------------------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
do $$ begin perform public.raise_sos(); end $$;
select is(public.raise_sos(),
  (select id from public.sos_events where status = 'active'),
  'pressing SOS again returns the open one instead of alerting twice');

select pg_temp.act_as('44444444-4444-4444-8444-444444444444');
select is((select count(*)::int from public.sos_events), 0,
  'an unlinked caregiver cannot see an SOS');

select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select throws_ok(
  $$ update public.sos_events set senior_id = auth.uid() $$,
  '42501', null, 'an SOS cannot be moved to someone else');
update public.sos_events set status = 'resolved', resolved_by = null;
select is(
  (select resolved_by from public.sos_events),
  '22222222-2222-4222-8222-222222222222'::uuid,
  'who resolved an SOS is recorded by the database, not the app');
select throws_ok(
  $$ update public.sos_events set status = 'active' $$,
  '42501', null, 'a closed SOS cannot be reopened');

select pg_temp.act_as_superuser();
select is(
  (select array_agg(action order by id) from public.audit_log where target_table = 'sos_events'),
  array['sos.raised', 'sos.resolved'], 'raising and resolving an SOS are audited');

-- Without the alerts permission, check-ins and SOS are hidden.
update public.senior_caregivers set can_receive_alerts = false
where caregiver_id = '22222222-2222-4222-8222-222222222222';
select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is((select count(*)::int from public.checkins) + (select count(*)::int from public.sos_events), 0,
  'with alerts turned off, the caregiver sees no check-ins or SOS');

select * from finish();
rollback;
