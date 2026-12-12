-- =============================================================================
-- Babushka! — Sprint 2: medicines, dose check-in, "I'm OK" check-ins, SOS
--
-- Builds on the tables in 20261209000003_health.sql. Access is still decided
-- by public.can_access_senior(senior, 'health' | 'alerts'), so whatever the
-- senior shares on the "My family" screen is exactly what a caregiver sees.
-- =============================================================================

-- ------------------------------------------------------------ check-in time --
-- The time by which the senior is expected to say "I'm OK". After it, their
-- caregivers see "missed today's check-in". One time per senior, set by the
-- senior or by any caregiver who receives alerts. No row means 11:00.
create table public.checkin_settings (
  senior_id  uuid primary key references public.profiles (id) on delete cascade,
  due_by     time not null default '11:00'
             check (due_by between '06:00' and '22:00'),
  updated_by uuid references public.profiles (id) on delete set null,
  updated_at timestamptz not null default now()
);

create trigger checkin_settings_updated_at before update on public.checkin_settings
  for each row execute function public.set_updated_at();

alter table public.checkin_settings enable row level security;

create policy "checkin settings: read with alerts access"
  on public.checkin_settings for select to authenticated
  using (public.can_access_senior(senior_id, 'alerts'));
create policy "checkin settings: set with alerts access"
  on public.checkin_settings for insert to authenticated
  with check (public.can_access_senior(senior_id, 'alerts') and updated_by = auth.uid());
create policy "checkin settings: change with alerts access"
  on public.checkin_settings for update to authenticated
  using (public.can_access_senior(senior_id, 'alerts'))
  with check (public.can_access_senior(senior_id, 'alerts') and updated_by = auth.uid());

-- ---------------------------------------------------------------- check-ins --
-- The app sends the senior's local date. Only today (give or take a day for
-- time zones) may be written, so a check-in cannot be back-filled. The senior
-- may add a mood and a note to today's check-in after tapping "I'm OK".
drop policy "checkins: senior writes own" on public.checkins;
create policy "checkins: senior writes own today"
  on public.checkins for insert to authenticated
  with check (
    senior_id = auth.uid()
    and checkin_date between current_date - 1 and current_date + 1
  );
create policy "checkins: senior adds mood or note today"
  on public.checkins for update to authenticated
  using (senior_id = auth.uid() and checkin_date >= current_date - 1)
  with check (senior_id = auth.uid() and checkin_date >= current_date - 1);

-- ---------------------------------------------------------------- dose logs --
-- "I took it" can be undone (a visible Undo button) and doses cannot be
-- logged more than a day ahead, even by the server.
alter table public.dose_logs
  add constraint dose_logs_not_future check (scheduled_for <= logged_at + interval '1 day');

-- A dose can be marked (or undone) only inside its window, the same one the
-- app shows: two hours either side of its time (ISMP's guideline for once-
-- or twice-daily medicines), or half the gap to the nearest other time of
-- the same medicine if that is shorter, so two doses' windows never
-- overlap. The database clock decides, so a wrong phone clock cannot mark
-- a missed dose as taken.
create or replace function public.dose_window(p_schedule_id uuid)
returns interval
language sql stable
set search_path = ''
as $$
  select least(
    interval '2 hours',
    coalesce(min(least(g.secs, 86400 - g.secs)) / 2, 86400) * interval '1 second')
  from public.medication_schedules s
  left join lateral (
    select abs(extract(epoch from (o.time_of_day - s.time_of_day))) as secs
    from public.medication_schedules o
    where o.medication_id = s.medication_id and o.id <> s.id
  ) g on true
  where s.id = p_schedule_id;
$$;

create or replace function public.dose_window_open(
  p_schedule_id uuid, p_scheduled_for timestamptz)
returns boolean
language sql stable
set search_path = ''
as $$
  select now() between p_scheduled_for - public.dose_window(p_schedule_id)
                   and p_scheduled_for + public.dose_window(p_schedule_id);
$$;

drop policy "dose logs: senior records own" on public.dose_logs;
create policy "dose logs: senior records own within its window"
  on public.dose_logs for insert to authenticated
  with check (
    senior_id = auth.uid()
    and public.schedule_owner(schedule_id) = auth.uid()
    and public.dose_window_open(schedule_id, scheduled_for)
  );

drop policy "dose logs: senior corrects own" on public.dose_logs;
create policy "dose logs: senior corrects own within its window"
  on public.dose_logs for update to authenticated
  using (senior_id = auth.uid() and public.dose_window_open(schedule_id, scheduled_for))
  with check (senior_id = auth.uid() and public.dose_window_open(schedule_id, scheduled_for));

create policy "dose logs: senior undoes own within its window"
  on public.dose_logs for delete to authenticated
  using (senior_id = auth.uid() and public.dose_window_open(schedule_id, scheduled_for));

-- ------------------------------------------------------------------ medicines --
-- The picture picked for "Which looks most like your pill?" (generic pills,
-- see tool/slice_pills.py). Its main colour is stored in `colour` too.
alter table public.medications
  add column pill_look text check (pill_look in (
    'white_long', 'white_round', 'white_oval', 'white_hexagon',
    'yellow_round', 'yellow_oval', 'pink_round', 'red_round',
    'orange_round', 'blue_long', 'green_long', 'purple_oval',
    'brown_round', 'red_yellow_capsule'));

-- Days are stored sorted so "Mon, Wed" and "Wed, Mon" are the same schedule.
create or replace function public.days_from_json(p_days jsonb)
returns smallint[]
language sql immutable
set search_path = ''
as $$
  select coalesce(array_agg(distinct d::smallint order by d::smallint), '{}')
  from jsonb_array_elements_text(p_days) as d;
$$;

-- Adds or edits a medicine and its times in one step. Runs with the caller's
-- rights, so row-level security still decides who may do it. Times that did
-- not change keep their id, so the dose history for them is kept.
--
-- p_times: [{"time": "08:00", "days": [1,2,3,4,5,6,7]}, ...]  (1 = Monday)
create or replace function public.save_medicine(
  p_id           uuid,
  p_senior       uuid,
  p_name         text,
  p_dosage       text,
  p_instructions text,
  p_colour       text,
  p_times        jsonb,
  p_look         text default null
)
returns uuid
language plpgsql security invoker
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if p_times is null or jsonb_typeof(p_times) <> 'array'
     or jsonb_array_length(p_times) = 0 then
    raise exception 'A medicine needs at least one time' using errcode = '22023';
  end if;

  if p_id is null then
    insert into public.medications
      (senior_id, name, dosage, instructions, colour, pill_look, created_by)
    values (p_senior, btrim(p_name), nullif(btrim(p_dosage), ''),
            nullif(btrim(p_instructions), ''), p_colour, p_look, auth.uid())
    returning id into v_id;
  else
    update public.medications
       set name = btrim(p_name),
           dosage = nullif(btrim(p_dosage), ''),
           instructions = nullif(btrim(p_instructions), ''),
           colour = p_colour,
           pill_look = p_look,
           is_active = true
     where id = p_id and senior_id = p_senior
    returning id into v_id;
    if v_id is null then
      raise exception 'Medicine not found' using errcode = '42501';
    end if;
  end if;

  delete from public.medication_schedules s
   where s.medication_id = v_id
     and not exists (
       select 1 from jsonb_array_elements(p_times) t
        where (t->>'time')::time = s.time_of_day
          and public.days_from_json(t->'days') = s.days_of_week);

  insert into public.medication_schedules (medication_id, time_of_day, days_of_week)
  select distinct v_id, (t->>'time')::time, public.days_from_json(t->'days')
    from jsonb_array_elements(p_times) t
   where not exists (
     select 1 from public.medication_schedules s
      where s.medication_id = v_id
        and s.time_of_day = (t->>'time')::time
        and s.days_of_week = public.days_from_json(t->'days'));

  return v_id;
end;
$$;

-- Medicine changes made by someone other than the senior are recorded, so the
-- senior (and later the admin) can see who changed their medicine list.
create or replace function public.audit_medications()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if auth.uid() is distinct from new.senior_id then
    perform public.log_audit(
      case when tg_op = 'INSERT' then 'medicine.added' else 'medicine.changed' end,
      'medications', new.id::text,
      jsonb_build_object('senior_id', new.senior_id, 'name', new.name,
                         'is_active', new.is_active)
    );
  end if;
  return new;
end;
$$;

create trigger medications_audit
  after insert or update on public.medications
  for each row execute function public.audit_medications();

-- ----------------------------------------------------------------------- SOS --
-- One open SOS per senior. Pressing SOS again while one is open returns the
-- open one instead of alerting everyone twice.
create unique index sos_events_one_active
  on public.sos_events (senior_id) where status = 'active';

create or replace function public.raise_sos()
returns uuid
language plpgsql security invoker
set search_path = ''
as $$
declare
  v_id uuid;
begin
  insert into public.sos_events (senior_id)
  values (auth.uid())
  on conflict (senior_id) where status = 'active' do nothing
  returning id into v_id;

  if v_id is null then
    select id into v_id from public.sos_events
     where senior_id = auth.uid() and status = 'active';
  end if;
  return v_id;
end;
$$;

-- Every SOS raised is recorded (the senior cannot call log_audit directly).
create or replace function public.audit_sos_raised()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  perform public.log_audit('sos.raised', 'sos_events', new.id::text,
                           jsonb_build_object('senior_id', new.senior_id));
  return new;
end;
$$;

create trigger sos_events_audit_raised
  after insert on public.sos_events
  for each row execute function public.audit_sos_raised();

-- An SOS only moves forward: active -> resolved (or cancelled). Who closed it
-- and when are filled in here, not trusted from the app.
create or replace function public.guard_sos_update()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if new.senior_id <> old.senior_id or new.created_at <> old.created_at then
    raise exception 'An SOS cannot be moved' using errcode = '42501';
  end if;
  if old.status <> 'active' then
    raise exception 'This SOS has already ended' using errcode = '42501';
  end if;
  if new.status <> 'active' then
    new.resolved_at := now();
    new.resolved_by := auth.uid();
    perform public.log_audit(
      'sos.' || new.status::text, 'sos_events', new.id::text,
      jsonb_build_object('senior_id', new.senior_id)
    );
  end if;
  return new;
end;
$$;

create trigger sos_events_guard
  before update on public.sos_events
  for each row execute function public.guard_sos_update();

-- ------------------------------------------------------------------ realtime --
-- Caregiver screens refresh when the senior takes a dose, checks in or
-- presses SOS (sos_events and checkins were added in Sprint 0).
alter publication supabase_realtime add table
  public.medications, public.medication_schedules, public.dose_logs,
  public.checkin_settings;
