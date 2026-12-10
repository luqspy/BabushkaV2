-- =============================================================================
-- Babushka! — Sprint 1: sign-up by phone, and an audit trail for links
-- =============================================================================

-- Phone sign-up (Supabase stores the number without "+") also fills the
-- profile, so caregivers see a number they can call.
create or replace function public.handle_new_user()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
declare
  requested_role   text := new.raw_user_meta_data ->> 'role';
  requested_locale text := new.raw_user_meta_data ->> 'locale';
begin
  insert into public.profiles (id, role, full_name, locale, phone)
  values (
    new.id,
    case when requested_role = 'caregiver' then 'caregiver'::public.user_role
         else 'senior'::public.user_role end,
    coalesce(left(new.raw_user_meta_data ->> 'full_name', 120), ''),
    case when requested_locale in ('en', 'ms', 'zh', 'ta') then requested_locale
         else 'en' end,
    case when new.phone ~ '^[0-9]{7,15}$' then '+' || new.phone end
  );
  return new;
end;
$$;

-- Every change to who can see what is recorded (PDPA accountability). The
-- senior changes permissions; either side may remove the link.
create or replace function public.audit_senior_caregivers()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' then
    perform public.log_audit(
      'link.permissions_changed', 'senior_caregivers', old.senior_id::text,
      jsonb_build_object(
        'caregiver_id', old.caregiver_id,
        'health', jsonb_build_array(old.can_view_health, new.can_view_health),
        'location', jsonb_build_array(old.can_view_location, new.can_view_location),
        'alerts', jsonb_build_array(old.can_receive_alerts, new.can_receive_alerts)
      )
    );
    return new;
  end if;

  perform public.log_audit(
    'link.removed', 'senior_caregivers', old.senior_id::text,
    jsonb_build_object('caregiver_id', old.caregiver_id)
  );
  return old;
end;
$$;

create trigger senior_caregivers_audit
  after update or delete on public.senior_caregivers
  for each row execute function public.audit_senior_caregivers();

-- Only the senior may change permissions; caregivers may only remove the
-- link. The update policy already limits rows to the senior, this also stops
-- the senior from re-pointing a link at another caregiver.
create or replace function public.guard_link_identity()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.senior_id is distinct from old.senior_id
     or new.caregiver_id is distinct from old.caregiver_id then
    raise exception 'A link cannot be moved to other people' using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger senior_caregivers_guard_identity
  before update on public.senior_caregivers
  for each row execute function public.guard_link_identity();

-- Live updates: a senior's "My family" screen refreshes the moment a
-- caregiver types their code. Row-level security still decides who receives
-- each change.
alter publication supabase_realtime add table public.senior_caregivers;
