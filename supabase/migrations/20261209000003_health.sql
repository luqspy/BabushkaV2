-- =============================================================================
-- Babushka! — Medications, dose logs, daily check-ins, SOS
-- =============================================================================

create type public.dose_status as enum ('taken', 'skipped', 'missed');
create type public.sos_status  as enum ('active', 'cancelled', 'resolved');

create table public.medications (
  id           uuid primary key default gen_random_uuid(),
  senior_id    uuid not null references public.profiles (id) on delete cascade,
  name         text not null check (char_length(name) between 1 and 120),
  dosage       text check (char_length(dosage) <= 120),
  instructions text check (char_length(instructions) <= 500),
  colour       text,             -- helps seniors recognise the pill
  is_active    boolean not null default true,
  created_by   uuid references public.profiles (id) on delete set null,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index medications_senior_idx on public.medications (senior_id);

create table public.medication_schedules (
  id            uuid primary key default gen_random_uuid(),
  medication_id uuid not null references public.medications (id) on delete cascade,
  time_of_day   time not null,
  -- ISO weekday numbers 1 (Mon) .. 7 (Sun)
  days_of_week  smallint[] not null default '{1,2,3,4,5,6,7}'
                check (days_of_week <@ '{1,2,3,4,5,6,7}'::smallint[]
                       and cardinality(days_of_week) > 0),
  created_at    timestamptz not null default now()
);
create index medication_schedules_med_idx on public.medication_schedules (medication_id);

create table public.dose_logs (
  id            uuid primary key default gen_random_uuid(),
  schedule_id   uuid not null references public.medication_schedules (id) on delete cascade,
  senior_id     uuid not null references public.profiles (id) on delete cascade,
  scheduled_for timestamptz not null,
  status        public.dose_status not null,
  logged_at     timestamptz not null default now(),
  unique (schedule_id, scheduled_for)
);
create index dose_logs_senior_time_idx on public.dose_logs (senior_id, scheduled_for desc);

-- One "I'm OK" per senior per day (local date supplied by the app).
create table public.checkins (
  id           uuid primary key default gen_random_uuid(),
  senior_id    uuid not null references public.profiles (id) on delete cascade,
  checkin_date date not null,
  mood         smallint check (mood between 1 and 5),
  note         text check (char_length(note) <= 500),
  created_at   timestamptz not null default now(),
  unique (senior_id, checkin_date)
);

create table public.sos_events (
  id          uuid primary key default gen_random_uuid(),
  senior_id   uuid not null references public.profiles (id) on delete cascade,
  status      public.sos_status not null default 'active',
  latitude    double precision check (latitude between -90 and 90),
  longitude   double precision check (longitude between -180 and 180),
  accuracy_m  real,
  created_at  timestamptz not null default now(),
  resolved_at timestamptz,
  resolved_by uuid references public.profiles (id) on delete set null
);
create index sos_events_senior_idx on public.sos_events (senior_id, created_at desc);
create index sos_events_active_idx on public.sos_events (status) where status = 'active';

create trigger medications_updated_at before update on public.medications
  for each row execute function public.set_updated_at();

-- Helper: senior that owns a medication (for schedule / log policies).
create or replace function public.medication_owner(p_medication uuid)
returns uuid
language sql stable security definer
set search_path = ''
as $$
  select senior_id from public.medications where id = p_medication;
$$;

create or replace function public.schedule_owner(p_schedule uuid)
returns uuid
language sql stable security definer
set search_path = ''
as $$
  select m.senior_id
  from public.medication_schedules s
  join public.medications m on m.id = s.medication_id
  where s.id = p_schedule;
$$;

alter table public.medications          enable row level security;
alter table public.medication_schedules enable row level security;
alter table public.dose_logs            enable row level security;
alter table public.checkins             enable row level security;
alter table public.sos_events           enable row level security;

-- Medications: senior and caregivers with health permission can manage them
-- (caregivers often set up the medicine list for their parent).
create policy "medications: read with health access"
  on public.medications for select to authenticated
  using (public.can_access_senior(senior_id, 'health'));
create policy "medications: write with health access"
  on public.medications for all to authenticated
  using (public.can_access_senior(senior_id, 'health'))
  with check (public.can_access_senior(senior_id, 'health'));

create policy "schedules: read with health access"
  on public.medication_schedules for select to authenticated
  using (public.can_access_senior(public.medication_owner(medication_id), 'health'));
create policy "schedules: write with health access"
  on public.medication_schedules for all to authenticated
  using (public.can_access_senior(public.medication_owner(medication_id), 'health'))
  with check (public.can_access_senior(public.medication_owner(medication_id), 'health'));

-- Dose logs: only the senior records doses; caregivers read.
create policy "dose logs: read with health access"
  on public.dose_logs for select to authenticated
  using (public.can_access_senior(senior_id, 'health'));
create policy "dose logs: senior records own"
  on public.dose_logs for insert to authenticated
  with check (senior_id = auth.uid() and public.schedule_owner(schedule_id) = auth.uid());
create policy "dose logs: senior corrects own"
  on public.dose_logs for update to authenticated
  using (senior_id = auth.uid()) with check (senior_id = auth.uid());

-- Check-ins: caregivers who receive alerts can see them.
create policy "checkins: read with alerts access"
  on public.checkins for select to authenticated
  using (public.can_access_senior(senior_id, 'alerts'));
create policy "checkins: senior writes own"
  on public.checkins for insert to authenticated
  with check (senior_id = auth.uid());

-- SOS: senior raises/cancels; caregivers with alerts access read and resolve.
create policy "sos: read with alerts access"
  on public.sos_events for select to authenticated
  using (public.can_access_senior(senior_id, 'alerts'));
create policy "sos: senior raises"
  on public.sos_events for insert to authenticated
  with check (senior_id = auth.uid() and status = 'active');
create policy "sos: senior or caregiver updates"
  on public.sos_events for update to authenticated
  using (public.can_access_senior(senior_id, 'alerts'))
  with check (public.can_access_senior(senior_id, 'alerts'));
