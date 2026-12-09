-- =============================================================================
-- Babushka! — Identity, roles, caregiver pairing, consent, audit
-- =============================================================================

create type public.user_role as enum ('senior', 'caregiver', 'admin');
create type public.consent_type as enum (
  'terms', 'location_sharing', 'health_sharing', 'ai_chat'
);

-- Generic updated_at maintenance ------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Profiles (1:1 with auth.users) -------------------------------------------------
create table public.profiles (
  id                uuid primary key references auth.users (id) on delete cascade,
  role              public.user_role not null default 'senior',
  full_name         text not null default '' check (char_length(full_name) <= 120),
  phone             text check (phone ~ '^\+?[0-9]{7,15}$'),
  date_of_birth     date,
  locale            text not null default 'en' check (locale in ('en', 'ms', 'zh', 'ta')),
  text_scale        numeric(3, 2) not null default 1.0 check (text_scale between 1.0 and 2.0),
  high_contrast     boolean not null default false,
  emergency_contact text check (char_length(emergency_contact) <= 120),
  is_suspended      boolean not null default false,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);
comment on table public.profiles is 'Public profile and preferences for every account.';

create trigger profiles_updated_at before update on public.profiles
  for each row execute function public.set_updated_at();

-- Role helpers (security definer so RLS policies can call them without
-- recursing into the policies of the tables they read) ---------------------------
create or replace function public.current_role_name()
returns public.user_role
language sql stable security definer
set search_path = ''
as $$
  select role from public.profiles where id = auth.uid();
$$;

create or replace function public.is_admin()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and not is_suspended
  );
$$;

-- Create a profile whenever an auth user is created. Self sign-up may only
-- choose senior or caregiver; admins are promoted by another admin.
create or replace function public.handle_new_user()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
declare
  requested_role   text := new.raw_user_meta_data ->> 'role';
  requested_locale text := new.raw_user_meta_data ->> 'locale';
begin
  insert into public.profiles (id, role, full_name, locale)
  values (
    new.id,
    case when requested_role = 'caregiver' then 'caregiver'::public.user_role
         else 'senior'::public.user_role end,
    coalesce(left(new.raw_user_meta_data ->> 'full_name', 120), ''),
    case when requested_locale in ('en', 'ms', 'zh', 'ta') then requested_locale
         else 'en' end
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Only admins (or server-side code with no JWT) may change role / suspension.
create or replace function public.guard_profile_privileged_columns()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if (new.role is distinct from old.role
      or new.is_suspended is distinct from old.is_suspended)
     and auth.uid() is not null
     and not public.is_admin() then
    raise exception 'Only administrators can change role or suspension'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger profiles_guard_privileged
  before update on public.profiles
  for each row execute function public.guard_profile_privileged_columns();

-- Senior <-> caregiver links -----------------------------------------------------
create table public.senior_caregivers (
  senior_id          uuid not null references public.profiles (id) on delete cascade,
  caregiver_id       uuid not null references public.profiles (id) on delete cascade,
  relationship       text check (char_length(relationship) <= 60),
  -- Permissions are controlled by the senior (PDPA consent per feature).
  can_view_health    boolean not null default true,
  can_view_location  boolean not null default false,
  can_receive_alerts boolean not null default true,
  created_at         timestamptz not null default now(),
  primary key (senior_id, caregiver_id),
  check (senior_id <> caregiver_id)
);
create index senior_caregivers_caregiver_idx on public.senior_caregivers (caregiver_id);

-- Is the current user allowed to see this senior's data of the given kind?
-- kind: 'profile' | 'health' | 'location' | 'alerts'
create or replace function public.can_access_senior(p_senior uuid, p_kind text)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select auth.uid() = p_senior
      or public.is_admin()
      or exists (
        select 1 from public.senior_caregivers sc
        where sc.senior_id = p_senior
          and sc.caregiver_id = auth.uid()
          and case p_kind
                when 'profile'  then true
                when 'health'   then sc.can_view_health
                when 'location' then sc.can_view_location
                when 'alerts'   then sc.can_receive_alerts
                else false
              end
      );
$$;

-- Caregiver -> senior: caregivers can see seniors they care for, seniors can see
-- their caregivers.
create or replace function public.is_linked(p_a uuid, p_b uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.senior_caregivers
    where (senior_id = p_a and caregiver_id = p_b)
       or (senior_id = p_b and caregiver_id = p_a)
  );
$$;

-- Pairing codes --------------------------------------------------------------------
create table public.pairing_codes (
  code        text primary key check (code ~ '^[0-9]{6}$'),
  senior_id   uuid not null references public.profiles (id) on delete cascade,
  expires_at  timestamptz not null default now() + interval '15 minutes',
  redeemed_by uuid references public.profiles (id) on delete set null,
  redeemed_at timestamptz,
  created_at  timestamptz not null default now()
);
create index pairing_codes_senior_idx on public.pairing_codes (senior_id);

create table public.pairing_attempts (
  id           bigint generated always as identity primary key,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  attempted_at timestamptz not null default now()
);
create index pairing_attempts_user_time_idx on public.pairing_attempts (user_id, attempted_at);

-- Senior generates a short-lived code to show their caregiver.
create or replace function public.create_pairing_code()
returns text
language plpgsql security definer
set search_path = ''
as $$
declare
  v_code text;
begin
  if public.current_role_name() is distinct from 'senior' then
    raise exception 'Only seniors can create pairing codes' using errcode = '42501';
  end if;

  -- One live code per senior.
  delete from public.pairing_codes
  where senior_id = auth.uid() and redeemed_at is null;

  loop
    v_code := lpad((floor(random() * 1000000))::int::text, 6, '0');
    begin
      insert into public.pairing_codes (code, senior_id) values (v_code, auth.uid());
      exit;
    exception when unique_violation then
      -- extremely unlikely; try another code
    end;
  end loop;

  return v_code;
end;
$$;

-- Caregiver enters the code; creates the link. Limited to 10 attempts / hour.
create or replace function public.redeem_pairing_code(p_code text, p_relationship text default null)
returns uuid
language plpgsql security definer
set search_path = ''
as $$
declare
  v_senior uuid;
begin
  if public.current_role_name() is distinct from 'caregiver' then
    raise exception 'Only caregivers can redeem pairing codes' using errcode = '42501';
  end if;

  if (select count(*) from public.pairing_attempts
      where user_id = auth.uid() and attempted_at > now() - interval '1 hour') >= 10 then
    raise exception 'Too many attempts. Please wait and try again.' using errcode = 'P0001';
  end if;
  insert into public.pairing_attempts (user_id) values (auth.uid());

  update public.pairing_codes
     set redeemed_by = auth.uid(), redeemed_at = now()
   where code = p_code
     and redeemed_at is null
     and expires_at > now()
  returning senior_id into v_senior;

  if v_senior is null then
    raise exception 'Code not found or expired' using errcode = 'P0002';
  end if;

  insert into public.senior_caregivers (senior_id, caregiver_id, relationship)
  values (v_senior, auth.uid(), left(p_relationship, 60))
  on conflict (senior_id, caregiver_id) do nothing;

  perform public.log_audit('pairing.redeemed', 'senior_caregivers', v_senior::text, '{}'::jsonb);
  return v_senior;
end;
$$;

-- Consent history (append-only, PDPA 2010) -------------------------------------
create table public.consents (
  id           bigint generated always as identity primary key,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  consent_type public.consent_type not null,
  granted      boolean not null,
  version      text not null default '1',
  created_at   timestamptz not null default now()
);
create index consents_user_idx on public.consents (user_id, consent_type, created_at desc);

-- Push notification tokens -----------------------------------------------------
create table public.device_tokens (
  token      text primary key,
  user_id    uuid not null references public.profiles (id) on delete cascade,
  platform   text not null check (platform in ('android', 'ios', 'web')),
  updated_at timestamptz not null default now()
);
create index device_tokens_user_idx on public.device_tokens (user_id);

create trigger device_tokens_updated_at before update on public.device_tokens
  for each row execute function public.set_updated_at();

-- Audit log ----------------------------------------------------------------------
create table public.audit_log (
  id           bigint generated always as identity primary key,
  actor_id     uuid references public.profiles (id) on delete set null,
  action       text not null,
  target_table text,
  target_id    text,
  details      jsonb not null default '{}'::jsonb,
  created_at   timestamptz not null default now()
);
create index audit_log_created_idx on public.audit_log (created_at desc);

create or replace function public.log_audit(
  p_action text, p_table text, p_target text, p_details jsonb
)
returns void
language sql security definer
set search_path = ''
as $$
  insert into public.audit_log (actor_id, action, target_table, target_id, details)
  values (auth.uid(), p_action, p_table, p_target, coalesce(p_details, '{}'::jsonb));
$$;

-- RLS ------------------------------------------------------------------------------
alter table public.profiles          enable row level security;
alter table public.senior_caregivers enable row level security;
alter table public.pairing_codes     enable row level security;
alter table public.pairing_attempts  enable row level security;
alter table public.consents          enable row level security;
alter table public.device_tokens     enable row level security;
alter table public.audit_log         enable row level security;

create policy "profiles: read self, linked people, admin"
  on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_linked(id, auth.uid()) or public.is_admin());

create policy "profiles: update self or admin"
  on public.profiles for update to authenticated
  using (id = auth.uid() or public.is_admin())
  with check (id = auth.uid() or public.is_admin());

create policy "links: parties and admin read"
  on public.senior_caregivers for select to authenticated
  using (senior_id = auth.uid() or caregiver_id = auth.uid() or public.is_admin());

-- Only the senior changes what a caregiver may see.
create policy "links: senior updates permissions"
  on public.senior_caregivers for update to authenticated
  using (senior_id = auth.uid())
  with check (senior_id = auth.uid());

create policy "links: either party or admin removes"
  on public.senior_caregivers for delete to authenticated
  using (senior_id = auth.uid() or caregiver_id = auth.uid() or public.is_admin());

create policy "pairing codes: senior reads own"
  on public.pairing_codes for select to authenticated
  using (senior_id = auth.uid());

create policy "consents: read own or admin"
  on public.consents for select to authenticated
  using (user_id = auth.uid() or public.is_admin());

create policy "consents: append own"
  on public.consents for insert to authenticated
  with check (user_id = auth.uid());

create policy "device tokens: own"
  on public.device_tokens for all to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "audit log: admin reads"
  on public.audit_log for select to authenticated
  using (public.is_admin());

-- Functions are callable only by signed-in users.
revoke execute on function public.create_pairing_code() from public, anon;
revoke execute on function public.redeem_pairing_code(text, text) from public, anon;
revoke execute on function public.log_audit(text, text, text, jsonb) from public, anon, authenticated;
