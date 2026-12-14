-- =============================================================================
-- Babushka! Sprint 3 — Location sharing and safe zones
--
-- * A senior's phone sends its position only while at least one family member
--   may see it (the senior's own "Location" switch, from Sprint 1).
-- * Entering or leaving a safe zone is worked out here, from the positions,
--   not trusted from the phone. Caregivers with location access see the result.
-- * Positions and zone events are deleted after 30 days (pg_cron, daily).
-- * An SOS carries the phone's position when the phone already allows it.
-- =============================================================================

-- ---------------------------------------------------------------- distance --
-- Great-circle distance in metres (haversine). Accurate to well under a metre
-- at safe-zone sizes (50 m – 5 km), which is all we need.
create or replace function public.distance_m(
  p_lat1 double precision, p_lng1 double precision,
  p_lat2 double precision, p_lng2 double precision
)
returns double precision
language sql immutable parallel safe
set search_path = ''
as $$
  select 2 * 6371008.8 * asin(sqrt(
    power(sin(radians(p_lat2 - p_lat1) / 2), 2)
    + cos(radians(p_lat1)) * cos(radians(p_lat2))
      * power(sin(radians(p_lng2 - p_lng1) / 2), 2)
  ));
$$;

-- ------------------------------------------------------- drawn shapes --
-- A safe place is either a circle (centre + radius) or a shape drawn by
-- tapping its corners on the map: `boundary` = [[lat, lng], ...], 3 to 12
-- corners in order around it. For a drawn shape, latitude/longitude/radius_m
-- are filled in here (the corners' average, and the farthest corner) so the
-- map, "1 km from Home" and the smallest-zone rule keep working unchanged.
-- Shapes are measured on a flat map around their middle: exact enough for
-- places a few kilometres across.
alter table public.geofences add column boundary jsonb;

-- Why a drawn shape can't be used, or null if it can:
--   'corners'  fewer than 3 or more than 12, or not [lat, lng] pairs
--   'crossing' two of its sides cross (a bow-tie, not a place)
--   'narrow'   thinner than about 50 m, too thin for GPS to tell apart
--   'large'    more than 5 km from its middle to a corner
create or replace function public.boundary_problem(p_boundary jsonb)
returns text
language plpgsql immutable
set search_path = ''
as $$
declare
  n int;
  lat0 double precision := 0;
  lng0 double precision := 0;
  k double precision;
  x double precision[] := '{}';
  y double precision[] := '{}';
  area double precision := 0;
  perimeter double precision := 0;
  i int;
  j int;
  a int;
  b int;
  c int;
  d int;
  p jsonb;

begin
  if p_boundary is null or jsonb_typeof(p_boundary) <> 'array' then
    return 'corners';
  end if;
  n := jsonb_array_length(p_boundary);
  if n < 3 or n > 12 then
    return 'corners';
  end if;
  for p in select * from jsonb_array_elements(p_boundary) loop
    if jsonb_typeof(p) <> 'array' or jsonb_array_length(p) <> 2
       or jsonb_typeof(p->0) <> 'number' or jsonb_typeof(p->1) <> 'number'
       or abs((p->>0)::double precision) > 90
       or abs((p->>1)::double precision) > 180 then
      return 'corners';
    end if;
    lat0 := lat0 + (p->>0)::double precision / n;
    lng0 := lng0 + (p->>1)::double precision / n;
  end loop;

  k := 111320 * cos(radians(lat0));
  for p in select * from jsonb_array_elements(p_boundary) loop
    x := x || (((p->>1)::double precision - lng0) * k);
    y := y || (((p->>0)::double precision - lat0) * 110540);
    if sqrt(power(x[array_length(x, 1)], 2) + power(y[array_length(y, 1)], 2)) > 5000 then
      return 'large';
    end if;
  end loop;

  -- Sides i→i+1 and j→j+1 that don't share a corner must not cross.
  for i in 1..n loop
    for j in i + 1..n loop
      a := i; b := i % n + 1; c := j; d := j % n + 1;
      continue when b = c or d = a;
      if sign((x[b]-x[a])*(y[c]-y[a]) - (y[b]-y[a])*(x[c]-x[a]))
         * sign((x[b]-x[a])*(y[d]-y[a]) - (y[b]-y[a])*(x[d]-x[a])) < 0
         and sign((x[d]-x[c])*(y[a]-y[c]) - (y[d]-y[c])*(x[a]-x[c]))
         * sign((x[d]-x[c])*(y[b]-y[c]) - (y[d]-y[c])*(x[b]-x[c])) < 0 then
        return 'crossing';
      end if;
    end loop;
  end loop;

  for i in 1..n loop
    j := i % n + 1;
    area := area + x[i] * y[j] - x[j] * y[i];
    perimeter := perimeter + sqrt(power(x[j]-x[i], 2) + power(y[j]-y[i], 2));
  end loop;
  -- 2 × area ÷ perimeter: 25 m for a 50 m square, about the width of a
  -- long thin strip. Below that, GPS can't tell inside from outside.
  if abs(area) / perimeter < 25 then
    return 'narrow';
  end if;
  return null;
end;
$$;

-- Whether a position is inside a drawn shape, and how far it is from the
-- nearest side (metres), for the same "clearly outside" margin as circles.
create or replace function public.boundary_position(
  p_boundary jsonb, p_lat double precision, p_lng double precision,
  out inside boolean, out edge_m double precision
)
language plpgsql immutable
set search_path = ''
as $$
declare
  n int := jsonb_array_length(p_boundary);
  k double precision := 111320 * cos(radians(p_lat));
  x double precision[] := '{}';
  y double precision[] := '{}';
  i int;
  j int;
  t double precision;
  dx double precision;
  dy double precision;
  p jsonb;
begin
  -- Corners in metres from the position, which sits at (0, 0).
  for p in select * from jsonb_array_elements(p_boundary) loop
    x := x || (((p->>1)::double precision - p_lng) * k);
    y := y || (((p->>0)::double precision - p_lat) * 110540);
  end loop;
  inside := false;
  edge_m := 'Infinity';
  for i in 1..n loop
    j := i % n + 1;
    if (y[i] > 0) <> (y[j] > 0)
       and 0 < (x[j] - x[i]) * (0 - y[i]) / (y[j] - y[i]) + x[i] then
      inside := not inside;
    end if;
    dx := x[j] - x[i];
    dy := y[j] - y[i];
    t := greatest(0, least(1,
      case when dx = 0 and dy = 0 then 0
           else (-x[i] * dx - y[i] * dy) / (dx * dx + dy * dy) end));
    edge_m := least(edge_m, sqrt(power(x[i] + t * dx, 2) + power(y[i] + t * dy, 2)));
  end loop;
end;
$$;

-- ----------------------------------------------------------- zone states --
-- Whether the senior is inside each zone right now, so an event is only
-- written when that changes (and caregivers can see "At Home now").
create table public.geofence_states (
  geofence_id uuid primary key references public.geofences (id) on delete cascade,
  senior_id   uuid not null references public.profiles (id) on delete cascade,
  inside      boolean not null,
  changed_at  timestamptz not null default now()
);
create index geofence_states_senior_idx on public.geofence_states (senior_id);

alter table public.geofence_states enable row level security;

create policy "zone states: read with location access"
  on public.geofence_states for select to authenticated
  using (public.can_access_senior(senior_id, 'location'));
-- No write policies: only the trigger below changes states.

-- ------------------------------------------------------------------ pings --
-- The senior may only send a position while someone may see it. This makes
-- "Off" for everyone mean nothing is stored, not just nothing is shown.
create or replace function public.location_is_shared(p_senior uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.senior_caregivers
     where senior_id = p_senior and can_view_location
  );
$$;

drop policy "pings: senior reports own" on public.location_pings;
create policy "pings: senior reports own while shared"
  on public.location_pings for insert to authenticated
  with check (senior_id = auth.uid() and public.location_is_shared(auth.uid()));

-- The server's clock decides when a position was recorded.
create or replace function public.stamp_location_ping()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.recorded_at := now();
  return new;
end;
$$;

create trigger location_pings_stamp
  before insert on public.location_pings
  for each row execute function public.stamp_location_ping();

-- ------------------------------------------------------ zone enter / exit --
-- For each active zone: inside when within the radius (or the drawn shape);
-- outside only when clearly beyond it (radius + the reading's uncertainty, 25–100 m), so a
-- wobbly GPS fix at the edge does not cause a stream of "left"/"arrived".
-- Fixes vaguer than 250 m are ignored. The first reading for a zone only
-- records where the senior is; it is not reported as arriving or leaving.
create or replace function public.detect_geofence_events()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
declare
  z record;
  v_distance double precision;
  v_margin double precision;
  v_inside boolean;
  v_previous boolean;
begin
  if new.accuracy_m is not null and new.accuracy_m > 250 then
    return new;
  end if;
  v_margin := greatest(25, least(coalesce(new.accuracy_m, 25), 100));

  for z in
    select id, latitude, longitude, radius_m, boundary from public.geofences
     where senior_id = new.senior_id and is_active
  loop
    if z.boundary is not null then
      -- A drawn shape: inside it, or clearly beyond its nearest side.
      select b.inside, b.edge_m into v_inside, v_distance
        from public.boundary_position(z.boundary, new.latitude, new.longitude) b;
      if not v_inside and v_distance <= v_margin then
        continue;  -- at the edge: keep the last known state
      end if;
    else
      v_distance := public.distance_m(z.latitude, z.longitude,
                                      new.latitude, new.longitude);
      if v_distance <= z.radius_m then
        v_inside := true;
      elsif v_distance > z.radius_m + v_margin then
        v_inside := false;
      else
        continue;  -- at the edge: keep the last known state
      end if;
    end if;

    select inside into v_previous from public.geofence_states
     where geofence_id = z.id;

    if not found then
      insert into public.geofence_states (geofence_id, senior_id, inside, changed_at)
      values (z.id, new.senior_id, v_inside, new.recorded_at);
    elsif v_previous <> v_inside then
      update public.geofence_states
         set inside = v_inside, changed_at = new.recorded_at
       where geofence_id = z.id;
      insert into public.geofence_events (geofence_id, senior_id, event, occurred_at)
      values (z.id, new.senior_id,
              case when v_inside then 'enter' else 'exit' end::public.geofence_event_type,
              new.recorded_at);
    end if;
  end loop;
  return new;
end;
$$;

create trigger location_pings_detect_zones
  after insert on public.location_pings
  for each row execute function public.detect_geofence_events();

-- Events now come only from the trigger above, never from the app.
drop policy "geofence events: senior reports own" on public.geofence_events;

-- Moving, resizing or pausing a zone starts it afresh: the next reading sets
-- where the senior is, without a false "left" or "arrived".
create or replace function public.reset_geofence_state()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if new.latitude <> old.latitude or new.longitude <> old.longitude
     or new.radius_m <> old.radius_m or new.is_active <> old.is_active
     or new.boundary is distinct from old.boundary then
    delete from public.geofence_states where geofence_id = new.id;
  end if;
  return new;
end;
$$;

create trigger geofences_reset_state
  after update on public.geofences
  for each row execute function public.reset_geofence_state();

-- A zone stays with its senior, and records who last set it. A drawn shape
-- is checked, and its middle and size are filled in from its corners.
create or replace function public.guard_geofence()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_problem text;
  v_lat double precision;
  v_lng double precision;
begin
  if new.boundary is not null then
    v_problem := public.boundary_problem(new.boundary);
    if v_problem is not null then
      raise exception 'This drawn safe place can''t be used (%)', v_problem
        using errcode = '22023', hint = v_problem;
    end if;
    select avg((p->>0)::double precision), avg((p->>1)::double precision)
      into v_lat, v_lng
      from jsonb_array_elements(new.boundary) p;
    new.latitude := v_lat;
    new.longitude := v_lng;
    new.radius_m := least(5000, greatest(50, ceil((
      select max(public.distance_m(v_lat, v_lng,
                                   (p->>0)::double precision, (p->>1)::double precision))
        from jsonb_array_elements(new.boundary) p))))::int;
  end if;
  if tg_op = 'UPDATE' and new.senior_id <> old.senior_id then
    raise exception 'A safe zone cannot be moved to someone else'
      using errcode = '42501';
  end if;
  -- (Seed data and server jobs have no signed-in user; keep theirs.)
  if tg_op = 'INSERT' then
    new.created_by := coalesce(auth.uid(), new.created_by);
  end if;
  return new;
end;
$$;

create trigger geofences_guard
  before insert or update on public.geofences
  for each row execute function public.guard_geofence();

-- Every change to a safe zone is in the audit log (who, which zone).
create or replace function public.audit_geofence()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
declare
  v_row public.geofences;
begin
  v_row := case when tg_op = 'DELETE' then old else new end;
  perform public.log_audit(
    case tg_op when 'INSERT' then 'zone.added'
               when 'UPDATE' then 'zone.changed'
               else 'zone.removed' end,
    'geofences', v_row.id::text,
    jsonb_build_object('senior_id', v_row.senior_id, 'name', v_row.name)
  );
  return null;
end;
$$;

create trigger geofences_audit
  after insert or update or delete on public.geofences
  for each row execute function public.audit_geofence();

-- --------------------------------------------------------------------- SOS --
-- raise_sos() may now carry the phone's position. If an SOS is already open
-- without one, the position is added to it.
drop function public.raise_sos();

create function public.raise_sos(
  p_latitude double precision default null,
  p_longitude double precision default null,
  p_accuracy real default null
)
returns uuid
language plpgsql security invoker
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if (p_latitude is null) <> (p_longitude is null) then
    raise exception 'Give both latitude and longitude, or neither'
      using errcode = '22023';
  end if;

  insert into public.sos_events (senior_id, latitude, longitude, accuracy_m)
  values (auth.uid(), p_latitude, p_longitude, p_accuracy)
  on conflict (senior_id) where status = 'active' do nothing
  returning id into v_id;

  if v_id is null then
    select id into v_id from public.sos_events
     where senior_id = auth.uid() and status = 'active';
    if p_latitude is not null then
      update public.sos_events
         set latitude = p_latitude, longitude = p_longitude, accuracy_m = p_accuracy
       where id = v_id and latitude is null;
    end if;
  end if;
  return v_id;
end;
$$;

-- --------------------------------------------------------------- retention --
-- 30 days for positions and zone events (PDPA: keep no longer than needed).
create or replace function public.purge_old_location_pings(p_keep interval default interval '30 days')
returns bigint
language plpgsql security definer
set search_path = ''
as $$
declare
  v_pings bigint;
  v_events bigint;
begin
  delete from public.location_pings where recorded_at < now() - p_keep;
  get diagnostics v_pings = row_count;
  delete from public.geofence_events where occurred_at < now() - p_keep;
  get diagnostics v_events = row_count;
  return v_pings + v_events;
end;
$$;
revoke execute on function public.purge_old_location_pings(interval) from public, anon, authenticated;

create extension if not exists pg_cron with schema pg_catalog;

select cron.schedule(
  'purge-old-location-data',
  '30 3 * * *',  -- every day at 03:30 UTC (11:30 in Malaysia)
  $$select public.purge_old_location_pings()$$
);

-- ------------------------------------------------------------------ realtime --
-- (location_pings was published in Sprint 0.)
alter publication supabase_realtime add table
  public.geofences, public.geofence_events, public.geofence_states;
-- So other phones also hear about a deleted zone (filtered by senior_id).
alter table public.geofences replica identity full;
