-- =============================================================================
-- Babushka! — Sprint 5: AI companion, scam checker and course helper
--
-- The app never talks to the AI provider itself. It calls the `ai` Edge Function
-- (supabase/functions/ai), which holds the key, checks the senior's consent,
-- takes a request from the quota below, applies the guardrails and writes the
-- companion conversation with the service role.
--
-- * ai_requests: one row per AI request, without its text. Used for the rate
--   limit and (Sprint 7) usage statistics; deleted after 90 days.
-- * support_alerts: raised when a senior's companion chat sounds like they may
--   be in crisis. Caregivers who receive alerts see that she may need support,
--   never what she wrote.
-- =============================================================================

-- ------------------------------------------------------------------ requests --
create table public.ai_requests (
  id         bigint generated always as identity primary key,
  user_id    uuid not null references public.profiles (id) on delete cascade,
  mode       public.ai_mode not null,
  -- set when a guardrail fired for this request
  flag       text check (flag in ('distress', 'medical', 'abuse')),
  created_at timestamptz not null default now()
);
create index ai_requests_user_idx on public.ai_requests (user_id, created_at desc);

alter table public.ai_requests enable row level security;
create policy "ai requests: own or admin"
  on public.ai_requests for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
-- Written only by ai_take_quota() and the Edge Function.

-- Flag reasons on stored companion messages use the same words.
alter table public.ai_messages
  add constraint ai_messages_flag_reason_known
  check (flag_reason is null or flag_reason in ('distress', 'medical', 'abuse'));

-- Per user, across all AI features. The free Gemini tier is shared by the whole
-- project, so one person cannot use it all up.
create or replace function public.ai_limits()
returns jsonb
language sql immutable
as $$ select jsonb_build_object('per_minute', 6, 'per_day', 60) $$;

-- Takes one request from the senior's quota, or says how long to wait.
-- Returns {ok: true, request_id} or {ok: false, retry_after_seconds}.
create or replace function public.ai_take_quota(p_user uuid, p_mode public.ai_mode)
returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare
  v_limits     jsonb := public.ai_limits();
  v_minute     int;
  v_day        int;
  v_oldest     timestamptz;
  v_id         bigint;
begin
  -- One request at a time per user, so two quick taps cannot both slip in.
  perform pg_advisory_xact_lock(hashtextextended(p_user::text, 5));

  select count(*) into v_minute from public.ai_requests
   where user_id = p_user and created_at > now() - interval '1 minute';
  if v_minute >= (v_limits->>'per_minute')::int then
    select min(created_at) into v_oldest from public.ai_requests
     where user_id = p_user and created_at > now() - interval '1 minute';
    return jsonb_build_object('ok', false, 'retry_after_seconds',
      greatest(1, ceil(extract(epoch from v_oldest + interval '1 minute' - now()))::int));
  end if;

  select count(*) into v_day from public.ai_requests
   where user_id = p_user and created_at > now() - interval '1 day';
  if v_day >= (v_limits->>'per_day')::int then
    select min(created_at) into v_oldest from public.ai_requests
     where user_id = p_user and created_at > now() - interval '1 day';
    return jsonb_build_object('ok', false, 'retry_after_seconds',
      greatest(1, ceil(extract(epoch from v_oldest + interval '1 day' - now()))::int));
  end if;

  insert into public.ai_requests (user_id, mode) values (p_user, p_mode)
  returning id into v_id;
  return jsonb_build_object('ok', true, 'request_id', v_id);
end;
$$;
revoke execute on function public.ai_take_quota(uuid, public.ai_mode) from public, anon, authenticated;

-- Has this user's latest answer to the AI consent been yes?
create or replace function public.has_ai_consent(p_user uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select coalesce((
    select granted from public.consents
     where user_id = p_user and consent_type = 'ai_chat'
     order by created_at desc, id desc
     limit 1), false);
$$;
revoke execute on function public.has_ai_consent(uuid) from public, anon, authenticated;

-- ------------------------------------------------------------ support alerts --
create table public.support_alerts (
  id          uuid primary key default gen_random_uuid(),
  senior_id   uuid not null references public.profiles (id) on delete cascade,
  created_at  timestamptz not null default now(),
  resolved_at timestamptz,
  resolved_by uuid references public.profiles (id) on delete set null,
  check ((resolved_at is null) = (resolved_by is null))
);
create index support_alerts_senior_idx on public.support_alerts (senior_id, created_at desc);
-- At most one open alert per senior.
create unique index support_alerts_one_open on public.support_alerts (senior_id)
  where resolved_at is null;

alter table public.support_alerts enable row level security;
create policy "support alerts: senior, caregivers with alerts access, admin"
  on public.support_alerts for select to authenticated
  using (senior_id = auth.uid()
         or public.can_access_senior(senior_id, 'alerts')
         or public.is_admin());
-- Raised by the Edge Function, resolved through resolve_support_alert().

-- Raises an alert unless one is already open. Returns the names of the
-- caregivers who will see it (to tell the senior), or none.
create or replace function public.raise_support_alert(p_senior uuid)
returns text[]
language plpgsql security definer
set search_path = ''
as $$
begin
  insert into public.support_alerts (senior_id) values (p_senior)
  on conflict (senior_id) where resolved_at is null do nothing;
  return coalesce((
    select array_agg(p.full_name order by p.full_name)
      from public.senior_caregivers sc
      join public.profiles p on p.id = sc.caregiver_id
     where sc.senior_id = p_senior and sc.can_receive_alerts), '{}');
end;
$$;
revoke execute on function public.raise_support_alert(uuid) from public, anon, authenticated;

-- A caregiver with alerts access says they have checked on the senior.
create or replace function public.resolve_support_alert(p_alert uuid)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_senior uuid;
begin
  select senior_id into v_senior from public.support_alerts
   where id = p_alert and resolved_at is null;
  if v_senior is null then
    raise exception 'No open support alert' using errcode = 'P0002';
  end if;
  -- Only a linked caregiver who receives alerts: not the senior (the alert is
  -- there to make sure someone checks on her) and not an admin.
  if not exists (
    select 1 from public.senior_caregivers
     where senior_id = v_senior and caregiver_id = auth.uid() and can_receive_alerts
  ) then
    raise exception 'Not allowed' using errcode = '42501';
  end if;
  update public.support_alerts
     set resolved_at = now(), resolved_by = auth.uid()
   where id = p_alert;
end;
$$;
revoke execute on function public.resolve_support_alert(uuid) from public, anon;
grant execute on function public.resolve_support_alert(uuid) to authenticated;

-- ----------------------------------------------------------------- retention --
create or replace function public.purge_old_ai_requests(p_keep interval default '90 days')
returns void
language sql security definer
set search_path = ''
as $$
  delete from public.ai_requests where created_at < now() - p_keep;
$$;
revoke execute on function public.purge_old_ai_requests(interval) from public, anon, authenticated;

select cron.schedule(
  'purge-old-ai-requests',
  '45 3 * * *',  -- every day at 03:45 UTC (11:45 in Malaysia)
  $$select public.purge_old_ai_requests()$$
);

-- ------------------------------------------------------------------ realtime --
alter publication supabase_realtime add table public.support_alerts;
