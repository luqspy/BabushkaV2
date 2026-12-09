-- =============================================================================
-- Babushka! — Geofences and location (opt-in, PDPA 2010)
-- Location rows are only visible to caregivers the senior has granted
-- can_view_location, and pings are purged after 30 days.
-- =============================================================================

create type public.geofence_event_type as enum ('enter', 'exit');

create table public.geofences (
  id         uuid primary key default gen_random_uuid(),
  senior_id  uuid not null references public.profiles (id) on delete cascade,
  name       text not null check (char_length(name) between 1 and 60),
  latitude   double precision not null check (latitude between -90 and 90),
  longitude  double precision not null check (longitude between -180 and 180),
  radius_m   int not null check (radius_m between 50 and 5000),
  is_active  boolean not null default true,
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index geofences_senior_idx on public.geofences (senior_id);

create table public.location_pings (
  id          bigint generated always as identity primary key,
  senior_id   uuid not null references public.profiles (id) on delete cascade,
  latitude    double precision not null check (latitude between -90 and 90),
  longitude   double precision not null check (longitude between -180 and 180),
  accuracy_m  real,
  battery_pct smallint check (battery_pct between 0 and 100),
  recorded_at timestamptz not null default now()
);
create index location_pings_senior_time_idx on public.location_pings (senior_id, recorded_at desc);

create table public.geofence_events (
  id          bigint generated always as identity primary key,
  geofence_id uuid not null references public.geofences (id) on delete cascade,
  senior_id   uuid not null references public.profiles (id) on delete cascade,
  event       public.geofence_event_type not null,
  occurred_at timestamptz not null default now()
);
create index geofence_events_senior_time_idx on public.geofence_events (senior_id, occurred_at desc);

create trigger geofences_updated_at before update on public.geofences
  for each row execute function public.set_updated_at();

-- Retention: called daily (scheduled in Sprint 3 via pg_cron).
create or replace function public.purge_old_location_pings(p_keep interval default interval '30 days')
returns bigint
language plpgsql security definer
set search_path = ''
as $$
declare
  v_deleted bigint;
begin
  delete from public.location_pings where recorded_at < now() - p_keep;
  get diagnostics v_deleted = row_count;
  return v_deleted;
end;
$$;
revoke execute on function public.purge_old_location_pings(interval) from public, anon, authenticated;

alter table public.geofences       enable row level security;
alter table public.location_pings  enable row level security;
alter table public.geofence_events enable row level security;

create policy "geofences: read with location access"
  on public.geofences for select to authenticated
  using (public.can_access_senior(senior_id, 'location'));
create policy "geofences: write with location access"
  on public.geofences for all to authenticated
  using (public.can_access_senior(senior_id, 'location'))
  with check (public.can_access_senior(senior_id, 'location'));

create policy "pings: read with location access"
  on public.location_pings for select to authenticated
  using (public.can_access_senior(senior_id, 'location'));
create policy "pings: senior reports own"
  on public.location_pings for insert to authenticated
  with check (senior_id = auth.uid());

create policy "geofence events: read with location access"
  on public.geofence_events for select to authenticated
  using (public.can_access_senior(senior_id, 'location'));
create policy "geofence events: senior reports own"
  on public.geofence_events for insert to authenticated
  with check (senior_id = auth.uid());
