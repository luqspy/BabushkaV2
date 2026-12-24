-- =============================================================================
-- Babushka! — Sprint 7: admin web
--
-- Plan: docs/sprints/SPRINT_7_PLAN.md. This migration adds what the admin
-- console needs and nothing an admin could use to read private lives:
--
--   1. Privacy: admins no longer read health, location, support alerts or
--      flagged AI messages of named people. Admin functions return totals.
--   2. Suspension: a suspended person keeps SOS, check-in, medicines,
--      reminders and family chat, but can't write in groups, have friends or
--      use the AI (the Edge Function already refuses suspended people).
--   3. Accounts: search, a person's page, suspend, make or remove admin and
--      senior <-> caregiver, each with a reason and an audit entry.
--   4. Statistics: admin_stats(), totals only; 1 to 4 comes back as null
--      ("fewer than 5") so a small number can't point to one person.
--   5. Course editor: every write goes through a function that checks the
--      text, keeps lesson numbers in order, refuses to publish while Malay is
--      missing and refuses to delete what people have started.
--   6. Audit log: nobody can change or delete an entry; a reader for admins.
--
-- New error codes (the app explains each):
--   BB007  her account is paused (suspended)
--   BB008  course text is not valid
--   BB009  an admin can't do this to their own account
--   BB010  the last admin can't be removed
--   BB011  linked to family or friends, so the role can't change
--   BB012  people have started this course or lesson
--   BB013  the reason must have 5 to 300 characters
--   BB014  Malay text is missing, so it can't be published
-- =============================================================================

-- ------------------------------------------------------------------ privacy --
-- Health, location and alerts: the senior and the family she chose, only.
create or replace function public.can_access_senior(p_senior uuid, p_kind text)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select auth.uid() = p_senior
      or (p_kind = 'profile' and public.is_admin())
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

drop policy "support alerts: senior, caregivers with alerts access, admin"
  on public.support_alerts;
create policy "support alerts: senior and caregivers with alerts access"
  on public.support_alerts for select to authenticated
  using (senior_id = auth.uid() or public.can_access_senior(senior_id, 'alerts'));

-- AI friend conversations are never shown to admins (decided 21 Dec 2026).
drop policy "ai messages: admin reads flagged" on public.ai_messages;

-- ---------------------------------------------------------------- suspension --
create or replace function public.am_suspended()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select coalesce((select is_suspended from public.profiles where id = auth.uid()), false);
$$;

-- Family chat stays open while suspended; a friendship needs two people who
-- are not suspended (is_senior() leaves suspended people out).
create or replace function public.may_message(p_a uuid, p_b uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select p_a is not null and p_b is not null
     and (public.is_linked(p_a, p_b)
          or (public.are_friends(p_a, p_b)
              and public.is_senior(p_a) and public.is_senior(p_b)))
     and not public.is_blocked_between(p_a, p_b);
$$;

create or replace function public.explain_message_refusal()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
declare
  v_kind public.conversation_kind;
  v_other uuid;
  v_paused boolean;
begin
  select kind into v_kind from public.conversations where id = new.conversation_id;
  select is_suspended into v_paused from public.profiles where id = new.sender_id;
  if v_kind = 'direct' then
    select m.user_id into v_other from public.conversation_members m
    where m.conversation_id = new.conversation_id and m.user_id <> new.sender_id
    limit 1;
    if v_other is not null and public.is_blocked_between(new.sender_id, v_other) then
      raise exception 'Blocked' using errcode = 'BB001';
    end if;
    if v_other is not null and not public.is_linked(new.sender_id, v_other) then
      if v_paused and public.are_friends(new.sender_id, v_other) then
        raise exception 'Account paused' using errcode = 'BB007';
      end if;
      if not public.may_message(new.sender_id, v_other) then
        raise exception 'Not family or friends' using errcode = 'BB004';
      end if;
    end if;
  elsif v_paused then
    raise exception 'Account paused' using errcode = 'BB007';
  elsif exists (select 1 from public.channel_bans where user_id = new.sender_id) then
    raise exception 'Banned from channels' using errcode = 'BB001';
  end if;
  return new;
end;
$$;

-- Friend requests: a paused account is told so, rather than "refused".
create or replace function public.refuse_if_suspended()
returns void
language plpgsql stable security definer
set search_path = ''
as $$
begin
  if public.am_suspended() then
    raise exception 'Account paused' using errcode = 'BB007';
  end if;
end;
$$;
revoke execute on function public.refuse_if_suspended() from public, anon, authenticated;

create or replace function public.send_friend_request(p_user uuid)
returns text
language plpgsql security definer
set search_path = ''
as $$
begin
  perform public.refuse_if_suspended();
  return public.request_friend(p_user, false);
end;
$$;
revoke execute on function public.send_friend_request(uuid) from public, anon;

create or replace function public.send_friend_request_by_phone(p_phone text)
returns text
language plpgsql security definer
set search_path = ''
as $$
declare
  v_digits text := regexp_replace(coalesce(p_phone, ''), '[^0-9]', '', 'g');
  v_phone text;
  v_user uuid;
begin
  perform public.refuse_if_suspended();
  v_phone := case
    when v_digits ~ '^0[0-9]{8,10}$' then '+6' || v_digits
    when v_digits ~ '^60[0-9]{8,10}$' then '+' || v_digits
    else null
  end;
  if v_phone is not null then
    select id into v_user from public.profiles where phone = v_phone;
  end if;
  return public.request_friend(v_user, true);
end;
$$;
revoke execute on function public.send_friend_request_by_phone(text) from public, anon;

-- Declining still works while paused; accepting does not.
create or replace function public.respond_friend_request(p_user uuid, p_accept boolean)
returns void
language plpgsql security definer
set search_path = ''
as $$
begin
  if p_accept then
    perform public.refuse_if_suspended();
  end if;
  update public.friendships
     set status = case when p_accept then 'accepted' else 'declined' end,
         responded_at = now()
   where requester_id = p_user and addressee_id = auth.uid() and status = 'pending';
  if not found then
    raise exception 'No such request' using errcode = '42501';
  end if;
end;
$$;
revoke execute on function public.respond_friend_request(uuid, boolean) from public, anon;

-- -------------------------------------------------------------- admin basics --
create or replace function public.require_admin()
returns void
language plpgsql stable security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Only administrators can do this' using errcode = '42501';
  end if;
end;
$$;
revoke execute on function public.require_admin() from public, anon, authenticated;

-- A reason of 5 to 300 characters, trimmed.
create or replace function public.admin_reason(p_reason text)
returns text
language plpgsql immutable
set search_path = ''
as $$
declare
  v text := btrim(coalesce(p_reason, ''));
begin
  if char_length(v) not between 5 and 300 then
    raise exception 'Reason must have 5 to 300 characters' using errcode = 'BB013';
  end if;
  return v;
end;
$$;
revoke execute on function public.admin_reason(text) from public, anon, authenticated;

-- 1 to 4 comes back as null, shown as "fewer than 5".
create or replace function public.admin_mask(p_n bigint)
returns bigint
language sql immutable
set search_path = ''
as $$
  select case when p_n between 1 and 4 then null else p_n end;
$$;

-- Role and suspension change only inside the admin functions below, which
-- need a reason and write the audit log. Server code with no JWT (seed,
-- migrations) may still change them.
create or replace function public.guard_profile_privileged_columns()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if (new.role is distinct from old.role
      or new.is_suspended is distinct from old.is_suspended)
     and auth.uid() is not null
     and not (public.is_admin()
              and coalesce(current_setting('babushka.admin_change', true), '') = 'on') then
    raise exception 'Only administrators can change role or suspension'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

-- ------------------------------------------------------------------- audit --
-- Nobody changes or deletes an entry. The one update allowed is the database
-- itself clearing actor_id when that account is deleted.
create or replace function public.audit_log_is_append_only()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE'
     and new.actor_id is null and old.actor_id is not null
     and (new.id, new.action, new.target_table, new.target_id, new.details, new.created_at)
         is not distinct from
         (old.id, old.action, old.target_table, old.target_id, old.details, old.created_at) then
    return new;
  end if;
  raise exception 'The audit log cannot be changed' using errcode = '42501';
end;
$$;

create trigger audit_log_append_only
  before update or delete on public.audit_log
  for each row execute function public.audit_log_is_append_only();

-- ------------------------------------------------------------------- people --
create or replace function public.admin_find_users(
  p_query text default '', p_role text default null, p_suspended boolean default null
)
returns table (
  id uuid, full_name text, role text, phone text, email text,
  joined_at timestamptz, last_active timestamptz, is_suspended boolean
)
language plpgsql stable security definer
set search_path = ''
as $$
declare
  v_q text := btrim(coalesce(p_query, ''));
  v_like text;
  v_digits text := regexp_replace(coalesce(p_query, ''), '[^0-9]', '', 'g');
begin
  perform public.require_admin();
  v_like := '%' || replace(replace(replace(v_q, '\', '\\'), '%', '\%'), '_', '\_') || '%';
  -- 012-345 6789 and +60 12 345 6789 find the same person.
  if v_digits ~ '^0' then
    v_digits := '6' || v_digits;
  end if;
  return query
  select p.id, p.full_name, p.role::text, p.phone, u.email::text,
         p.created_at, u.last_sign_in_at, p.is_suspended
  from public.profiles p
  join auth.users u on u.id = p.id
  where (p_role is null or p.role::text = p_role)
    and (p_suspended is null or p.is_suspended = p_suspended)
    and (v_q = ''
         or p.full_name ilike v_like
         or u.email ilike v_like
         or (char_length(v_digits) >= 3 and p.phone like '%' || v_digits || '%'))
  order by p.full_name, p.created_at
  limit 200;
end;
$$;
revoke execute on function public.admin_find_users(text, text, boolean) from public, anon;

-- One person's page: who they are, who they are linked to, reports about
-- them and any group ban. Nothing about their health, places or chats.
create or replace function public.admin_user_details(p_user uuid)
returns jsonb
language plpgsql stable security definer
set search_path = ''
as $$
declare
  p public.profiles;
  v_email text;
  v_last timestamptz;
begin
  perform public.require_admin();
  select * into p from public.profiles where id = p_user;
  if p.id is null then
    raise exception 'No such person' using errcode = 'P0002';
  end if;
  select email, last_sign_in_at into v_email, v_last from auth.users where id = p_user;

  return jsonb_build_object(
    'id', p.id,
    'full_name', p.full_name,
    'role', p.role,
    'phone', p.phone,
    'email', v_email,
    'locale', p.locale,
    'joined_at', p.created_at,
    'last_active', v_last,
    'is_suspended', p.is_suspended,
    'is_me', p.id = auth.uid(),
    'suspension', case when p.is_suspended then (
      select jsonb_build_object('reason', a.details ->> 'reason', 'at', a.created_at,
                                'by', ap.full_name)
      from public.audit_log a left join public.profiles ap on ap.id = a.actor_id
      where a.action = 'user.suspended' and a.target_id = p.id::text
      order by a.created_at desc limit 1) end,
    'links', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', o.id, 'name', o.full_name, 'role', o.role,
               'relationship', sc.relationship, 'since', sc.created_at)
             order by sc.created_at)
      from public.senior_caregivers sc
      join public.profiles o
        on o.id = case when sc.senior_id = p.id then sc.caregiver_id else sc.senior_id end
      where sc.senior_id = p.id or sc.caregiver_id = p.id), '[]'::jsonb),
    'has_friends', exists (select 1 from public.friendships f
                           where f.status <> 'declined'
                             and (f.requester_id = p.id or f.addressee_id = p.id)),
    'reports', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', r.id, 'category', r.category, 'status', r.status,
               'action', r.action, 'created_at', r.created_at)
             order by r.created_at desc)
      from public.reports r
      left join public.messages m on m.id = r.message_id
      where r.reported_user_id = p.id or m.sender_id = p.id), '[]'::jsonb),
    'reports_made', (select count(*) from public.reports where reporter_id = p.id),
    'channel_ban', (
      select jsonb_build_object('reason', b.reason, 'at', b.created_at)
      from public.channel_bans b where b.user_id = p.id)
  );
end;
$$;
revoke execute on function public.admin_user_details(uuid) from public, anon;

create or replace function public.admin_set_suspended(
  p_user uuid, p_suspended boolean, p_reason text
)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_reason text;
  v_name text;
  v_changed int;
begin
  perform public.require_admin();
  v_reason := public.admin_reason(p_reason);
  if p_user = auth.uid() then
    raise exception 'Not on your own account' using errcode = 'BB009';
  end if;
  select full_name into v_name from public.profiles where id = p_user;
  if not found then
    raise exception 'No such person' using errcode = 'P0002';
  end if;
  perform set_config('babushka.admin_change', 'on', true);
  update public.profiles set is_suspended = p_suspended
   where id = p_user and is_suspended is distinct from p_suspended;
  get diagnostics v_changed = row_count;
  perform set_config('babushka.admin_change', '', true);
  if v_changed > 0 then
    perform public.log_audit(
      case when p_suspended then 'user.suspended' else 'user.unsuspended' end,
      'profiles', p_user::text,
      jsonb_build_object('reason', v_reason, 'name', v_name));
  end if;
end;
$$;
revoke execute on function public.admin_set_suspended(uuid, boolean, text) from public, anon;

create or replace function public.admin_set_role(p_user uuid, p_role text, p_reason text)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_reason text;
  p public.profiles;
begin
  perform public.require_admin();
  v_reason := public.admin_reason(p_reason);
  if p_role is null or p_role not in ('senior', 'caregiver', 'admin') then
    raise exception 'Unknown role' using errcode = '22023';
  end if;
  if p_user = auth.uid() then
    raise exception 'Not on your own account' using errcode = 'BB009';
  end if;
  select * into p from public.profiles where id = p_user for update;
  if p.id is null then
    raise exception 'No such person' using errcode = 'P0002';
  end if;
  if p.role::text = p_role then
    return;
  end if;
  if p.role = 'admin' and not exists (
       select 1 from public.profiles
       where role = 'admin' and not is_suspended and id <> p_user) then
    raise exception 'The last admin' using errcode = 'BB010';
  end if;
  -- A wrong choice at sign-up: only before anyone depends on the role.
  if p.role <> 'admin' and p_role <> 'admin' and (
       exists (select 1 from public.senior_caregivers
               where senior_id = p_user or caregiver_id = p_user)
       or exists (select 1 from public.friendships
                  where status <> 'declined'
                    and (requester_id = p_user or addressee_id = p_user))) then
    raise exception 'Linked to family or friends' using errcode = 'BB011';
  end if;

  perform set_config('babushka.admin_change', 'on', true);
  update public.profiles set role = p_role::public.user_role where id = p_user;
  perform set_config('babushka.admin_change', '', true);
  perform public.log_audit('user.role_changed', 'profiles', p_user::text,
    jsonb_build_object('reason', v_reason, 'name', p.full_name,
                       'from', p.role, 'to', p_role));
end;
$$;
revoke execute on function public.admin_set_role(uuid, text, text) from public, anon;

-- ------------------------------------------------------------- group bans --
-- Bans are made by moderate_report() and lifted here, so both are logged.
drop policy "channel bans: admin manages" on public.channel_bans;

create or replace function public.admin_channel_bans()
returns table (
  user_id uuid, name text, reason text, banned_by text, created_at timestamptz
)
language plpgsql stable security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return query
  select b.user_id, p.full_name, b.reason, bp.full_name, b.created_at
  from public.channel_bans b
  join public.profiles p on p.id = b.user_id
  left join public.profiles bp on bp.id = b.banned_by
  order by b.created_at desc;
end;
$$;
revoke execute on function public.admin_channel_bans() from public, anon;

create or replace function public.admin_lift_channel_ban(p_user uuid, p_reason text)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_reason text;
begin
  perform public.require_admin();
  v_reason := public.admin_reason(p_reason);
  delete from public.channel_bans where user_id = p_user;
  if found then
    perform public.log_audit('channel_ban.lifted', 'profiles', p_user::text,
      jsonb_build_object('reason', v_reason,
        'name', (select full_name from public.profiles where id = p_user)));
  end if;
end;
$$;
revoke execute on function public.admin_lift_channel_ban(uuid, text) from public, anon;

-- The queue also gives the reported person's id, for a link to their page.
drop function public.moderation_queue();
create function public.moderation_queue()
returns table (
  id uuid, category text, reason text, status text, action text,
  created_at timestamptz, reporter_name text, reported_name text,
  message_id uuid, message_body text, message_at timestamptz,
  message_removed boolean, conversation_kind text, conversation_title jsonb,
  reported_id uuid
)
language plpgsql stable security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Only administrators can moderate' using errcode = '42501';
  end if;
  return query
  select r.id, r.category, r.reason, r.status::text, r.action, r.created_at,
         rp.full_name, coalesce(sp.full_name, up.full_name),
         m.id, coalesce(rm.body, m.body), m.created_at,
         m.deleted_at is not null, c.kind::text, c.title,
         coalesce(m.sender_id, r.reported_user_id)
  from public.reports r
  left join public.profiles rp on rp.id = r.reporter_id
  left join public.messages m on m.id = r.message_id
  left join public.removed_messages rm on rm.message_id = m.id
  left join public.profiles sp on sp.id = m.sender_id
  left join public.profiles up on up.id = r.reported_user_id
  left join public.conversations c on c.id = coalesce(m.conversation_id, r.conversation_id)
  order by (r.status = 'open') desc, r.created_at desc
  limit 200;
end;
$$;
revoke execute on function public.moderation_queue() from public, anon;

-- --------------------------------------------------------------- statistics --
-- "Active" means the person did something the app records: took a medicine,
-- checked in, finished a lesson, sent a message, used the AI friend or raised
-- an SOS. Opening the app is not recorded, so it doesn't count.
create or replace function public.activity_since(p_since timestamptz)
returns table (user_id uuid, at timestamptz)
language sql stable security definer
set search_path = ''
as $$
  select senior_id, logged_at from public.dose_logs
   where status = 'taken' and logged_at >= p_since
  union all
  select senior_id, created_at from public.checkins where created_at >= p_since
  union all
  select user_id, completed_at from public.lesson_progress where completed_at >= p_since
  union all
  select sender_id, created_at from public.messages
   where sender_id is not null and created_at >= p_since
  union all
  select user_id, created_at from public.ai_requests where created_at >= p_since
  union all
  select senior_id, created_at from public.sos_events where created_at >= p_since;
$$;
revoke execute on function public.activity_since(timestamptz) from public, anon, authenticated;

create or replace function public.admin_stats()
returns jsonb
language plpgsql stable security definer
set search_path = ''
as $$
declare
  v_now timestamptz := now();
  -- Weeks start on Monday, Malaysian time.
  v_week timestamptz := date_trunc('week', v_now at time zone 'Asia/Kuala_Lumpur')
                        at time zone 'Asia/Kuala_Lumpur';
  v_30 timestamptz := v_now - interval '30 days';
begin
  perform public.require_admin();
  return jsonb_build_object(
    'generated_at', v_now,
    'people', jsonb_build_object(
      'seniors', public.admin_mask((select count(*) from public.profiles where role = 'senior')),
      'caregivers', public.admin_mask((select count(*) from public.profiles where role = 'caregiver')),
      'admins', public.admin_mask((select count(*) from public.profiles where role = 'admin')),
      'suspended', public.admin_mask((select count(*) from public.profiles where is_suspended))),
    'active_7d', public.admin_mask((
      select count(distinct user_id) from public.activity_since(v_now - interval '7 days'))),
    'active_prev_7d', public.admin_mask((
      select count(distinct user_id) from public.activity_since(v_now - interval '14 days')
      where at < v_now - interval '7 days')),
    'lessons_30d', public.admin_mask((
      select count(*) from public.lesson_progress where completed_at >= v_30)),
    'lessons_prev_30d', public.admin_mask((
      select count(*) from public.lesson_progress
      where completed_at >= v_now - interval '60 days' and completed_at < v_30)),
    -- The admin's own work list, not about any one person: never hidden.
    'open_reports', (select count(*) from public.reports where status = 'open'),
    'weekly_active', (
      select jsonb_agg(jsonb_build_object(
               'week_start', w.start,
               'people', public.admin_mask((
                 select count(distinct a.user_id)
                 from public.activity_since(w.start) a
                 where a.at < w.start + interval '7 days')))
             order by w.start)
      from (select v_week - (n * interval '7 days') as start
            from generate_series(0, 11) n) w),
    'courses', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', c.id, 'title', c.title, 'published', c.is_published,
               'started', public.admin_mask((select count(*) from public.enrollments e
                                             where e.course_id = c.id)),
               'finished', public.admin_mask((select count(*) from public.enrollments e
                                              where e.course_id = c.id
                                                and e.completed_at is not null)),
               'average_score', (
                 select case when count(lp.quiz_score) >= 5
                             then round(avg(lp.quiz_score))::int end
                 from public.lesson_progress lp
                 join public.lessons l on l.id = lp.lesson_id
                 where l.course_id = c.id))
             order by c.sort_order, c.created_at)
      from public.courses c), '[]'::jsonb),
    'safety_30d', jsonb_build_object(
      'sos', public.admin_mask((select count(*) from public.sos_events where created_at >= v_30)),
      'checkins', public.admin_mask((select count(*) from public.checkins where created_at >= v_30)),
      'doses_taken', public.admin_mask((select count(*) from public.dose_logs
                                        where status = 'taken' and scheduled_for >= v_30)),
      'doses_missed', public.admin_mask((select count(*) from public.dose_logs
                                         where status = 'missed' and scheduled_for >= v_30)),
      'zone_exits', public.admin_mask((select count(*) from public.geofence_events
                                       where event = 'exit' and occurred_at >= v_30)),
      'support_alerts', public.admin_mask((select count(*) from public.support_alerts
                                           where created_at >= v_30))),
    'community_30d', jsonb_build_object(
      'group_messages', public.admin_mask((
        select count(*) from public.messages m join public.conversations c on c.id = m.conversation_id
        where c.kind = 'channel' and m.created_at >= v_30)),
      'private_messages', public.admin_mask((
        select count(*) from public.messages m join public.conversations c on c.id = m.conversation_id
        where c.kind = 'direct' and m.created_at >= v_30)),
      'new_friendships', public.admin_mask((
        select count(*) from public.friendships
        where status = 'accepted' and responded_at >= v_30)),
      'reports_opened', public.admin_mask((select count(*) from public.reports where created_at >= v_30)),
      'reports_closed', public.admin_mask((select count(*) from public.reports where reviewed_at >= v_30)))
  );
end;
$$;
revoke execute on function public.admin_stats() from public, anon;

-- ----------------------------------------------------------- course editor --
-- Every write goes through the functions below; the old direct-write
-- policies are dropped so the checks can't be skipped.
drop policy "courses: admin writes" on public.courses;
drop policy "lessons: admin writes" on public.lessons;
drop policy "quiz: admin writes" on public.quiz_questions;

-- {"en": "...", "ms": "..."} with English present, only en/ms, each at most
-- [p_max] characters after trimming. Returns the trimmed object.
create or replace function public.clean_local_text(p jsonb, p_max int, p_what text)
returns jsonb
language plpgsql immutable
set search_path = ''
as $$
declare
  v_en text;
  v_ms text;
begin
  if p is null or jsonb_typeof(p) <> 'object' then
    raise exception '% is missing', p_what using errcode = 'BB008';
  end if;
  v_en := btrim(coalesce(p ->> 'en', ''));
  v_ms := btrim(coalesce(p ->> 'ms', ''));
  if v_en = '' then
    raise exception '% needs English', p_what using errcode = 'BB008';
  end if;
  if char_length(v_en) > p_max or char_length(v_ms) > p_max then
    raise exception '% is longer than % characters', p_what, p_max using errcode = 'BB008';
  end if;
  if v_ms = '' then
    return jsonb_build_object('en', v_en);
  end if;
  return jsonb_build_object('en', v_en, 'ms', v_ms);
end;
$$;

create or replace function public.has_malay(p jsonb)
returns boolean
language sql immutable
set search_path = ''
as $$
  select p is null or btrim(coalesce(p ->> 'ms', '')) <> '';
$$;

-- What still needs Malay before [p_course] can be published, e.g.
-- {"course title", "lesson 2 text", "lesson 2 question 1"}. Empty when ready.
create or replace function public.course_missing_malay(p_course uuid)
returns text[]
language sql stable security definer
set search_path = ''
as $$
  select coalesce(array_agg(what order by ord), '{}') from (
    select 0 as ord, 'course title' as what from public.courses
     where id = p_course and not public.has_malay(title)
    union all
    select 1, 'course summary' from public.courses
     where id = p_course and not public.has_malay(summary)
    union all
    select 10 * l.position, 'lesson ' || l.position || ' title' from public.lessons l
     where l.course_id = p_course and not public.has_malay(l.title)
    union all
    select 10 * l.position + 1, 'lesson ' || l.position || ' text' from public.lessons l
     where l.course_id = p_course and not public.has_malay(l.body)
    union all
    select 10 * l.position + 2, 'lesson ' || l.position || ' question ' || q.position
      from public.quiz_questions q join public.lessons l on l.id = q.lesson_id
     where l.course_id = p_course
       and (not public.has_malay(q.prompt) or not public.has_malay(q.explanation)
            or exists (select 1 from jsonb_array_elements(q.options) o
                       where not public.has_malay(o)))
    group by l.position, q.position
  ) missing;
$$;
revoke execute on function public.course_missing_malay(uuid) from public, anon, authenticated;

-- A published course must stay complete in both languages.
create or replace function public.check_published_course(p_course uuid)
returns void
language plpgsql stable security definer
set search_path = ''
as $$
begin
  if (select is_published from public.courses where id = p_course)
     and cardinality(public.course_missing_malay(p_course)) > 0 then
    raise exception 'Malay text is missing' using errcode = 'BB014';
  end if;
end;
$$;
revoke execute on function public.check_published_course(uuid) from public, anon, authenticated;

-- Every course, drafts included, for the editor's list.
create or replace function public.admin_courses()
returns table (
  id uuid, title jsonb, category text, is_published boolean,
  lessons int, started bigint, missing_malay text[]
)
language plpgsql stable security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return query
  select c.id, c.title, c.category::text, c.is_published,
         (select count(*)::int from public.lessons l where l.course_id = c.id),
         -- 1 to 4 is hidden, as on the dashboard.
         public.admin_mask((select count(*) from public.enrollments e where e.course_id = c.id)),
         public.course_missing_malay(c.id)
  from public.courses c
  order by c.sort_order, c.created_at;
end;
$$;
revoke execute on function public.admin_courses() from public, anon;

-- Whether people have started each lesson of [p_course] (so it can't be
-- deleted), by lesson id.
create or replace function public.admin_lessons_started(p_course uuid)
returns table (lesson_id uuid, started boolean)
language plpgsql stable security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return query
  select l.id, exists (select 1 from public.lesson_progress lp where lp.lesson_id = l.id)
  from public.lessons l where l.course_id = p_course;
end;
$$;
revoke execute on function public.admin_lessons_started(uuid) from public, anon;

-- Creates ([p_id] null) or changes a course. A new course is a draft at the
-- end of the catalogue, with its own "finished the course" badge.
create or replace function public.admin_save_course(
  p_id uuid, p_title jsonb, p_summary jsonb, p_category text,
  p_difficulty int, p_minutes int, p_icon text
)
returns uuid
language plpgsql security definer
set search_path = ''
as $$
declare
  v_title jsonb;
  v_summary jsonb;
  v_id uuid;
  v_slug text;
begin
  perform public.require_admin();
  v_title := public.clean_local_text(p_title, 120, 'Course title');
  v_summary := public.clean_local_text(p_summary, 500, 'Course summary');
  if p_category is null or p_category not in (
       select unnest(enum_range(null::public.course_category))::text) then
    raise exception 'Unknown category' using errcode = 'BB008';
  end if;
  if p_difficulty is null or p_difficulty not between 1 and 3
     or p_minutes is null or p_minutes not between 1 and 240 then
    raise exception 'Difficulty or minutes out of range' using errcode = 'BB008';
  end if;
  if p_icon is null or p_icon !~ '^[a-z_]{1,40}$' then
    raise exception 'Unknown icon' using errcode = 'BB008';
  end if;

  if p_id is null then
    v_slug := trim(both '-' from regexp_replace(lower(v_title ->> 'en'), '[^a-z0-9]+', '-', 'g'));
    v_slug := left(coalesce(nullif(v_slug, ''), 'course'), 50);
    if exists (select 1 from public.courses where slug = v_slug) then
      v_slug := v_slug || '-' || substr(md5(random()::text), 1, 6);
    end if;
    insert into public.courses (slug, category, difficulty, estimated_minutes, title,
                                summary, icon, sort_order, is_published, created_by)
    values (v_slug, p_category::public.course_category, p_difficulty, p_minutes, v_title,
            v_summary, p_icon,
            coalesce((select max(sort_order) from public.courses), 0) + 1, false, auth.uid())
    returning id into v_id;
    insert into public.badges (slug, kind, course_id, title, description, icon, sort_order)
    values ('course-' || v_slug, 'course', v_id, v_title,
            jsonb_strip_nulls(jsonb_build_object(
              'en', 'Finish ' || (v_title ->> 'en') || '.',
              'ms', case when v_title ? 'ms' then 'Tamatkan ' || (v_title ->> 'ms') || '.' end)),
            'workspace_premium',
            coalesce((select max(sort_order) from public.badges), 0) + 1);
    perform public.log_audit('course.created', 'courses', v_id::text,
      jsonb_build_object('title', v_title ->> 'en'));
  else
    update public.courses
       set title = v_title, summary = v_summary,
           category = p_category::public.course_category,
           difficulty = p_difficulty, estimated_minutes = p_minutes, icon = p_icon
     where id = p_id
    returning id into v_id;
    if v_id is null then
      raise exception 'No such course' using errcode = 'P0002';
    end if;
    -- The course badge keeps the course's name.
    update public.badges
       set title = v_title,
           description = jsonb_strip_nulls(jsonb_build_object(
             'en', 'Finish ' || (v_title ->> 'en') || '.',
             'ms', case when v_title ? 'ms' then 'Tamatkan ' || (v_title ->> 'ms') || '.' end))
     where course_id = v_id;
    perform public.check_published_course(v_id);
    perform public.log_audit('course.changed', 'courses', v_id::text,
      jsonb_build_object('title', v_title ->> 'en'));
  end if;
  return v_id;
end;
$$;
revoke execute on function public.admin_save_course(uuid, jsonb, jsonb, text, int, int, text) from public, anon;

-- Publishing needs at least one lesson and every Malay text.
create or replace function public.admin_set_course_published(p_course uuid, p_published boolean)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_title text;
begin
  perform public.require_admin();
  select title ->> 'en' into v_title from public.courses where id = p_course for update;
  if not found then
    raise exception 'No such course' using errcode = 'P0002';
  end if;
  if p_published then
    if not exists (select 1 from public.lessons where course_id = p_course) then
      raise exception 'A course needs a lesson' using errcode = 'BB008';
    end if;
    if cardinality(public.course_missing_malay(p_course)) > 0 then
      raise exception 'Malay text is missing' using errcode = 'BB014';
    end if;
  end if;
  update public.courses set is_published = p_published
   where id = p_course and is_published is distinct from p_published;
  if found then
    perform public.log_audit(
      case when p_published then 'course.published' else 'course.unpublished' end,
      'courses', p_course::text, jsonb_build_object('title', v_title));
  end if;
end;
$$;
revoke execute on function public.admin_set_course_published(uuid, boolean) from public, anon;

create or replace function public.admin_delete_course(p_course uuid)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_title text;
begin
  perform public.require_admin();
  select title ->> 'en' into v_title from public.courses where id = p_course for update;
  if not found then
    return;
  end if;
  if exists (select 1 from public.enrollments where course_id = p_course)
     or exists (select 1 from public.lesson_progress lp
                join public.lessons l on l.id = lp.lesson_id
                where l.course_id = p_course) then
    raise exception 'People have started this course' using errcode = 'BB012';
  end if;
  delete from public.courses where id = p_course;
  perform public.log_audit('course.deleted', 'courses', p_course::text,
    jsonb_build_object('title', v_title));
end;
$$;
revoke execute on function public.admin_delete_course(uuid) from public, anon;

-- Creates ([p_id] null, added at the end of [p_course]) or changes a lesson,
-- and replaces its quiz with [p_questions]:
--   [{"prompt": {...}, "options": [{...}, ...], "correct_index": 0,
--     "explanation": {...} | null}, ...]
create or replace function public.admin_save_lesson(
  p_id uuid, p_course uuid, p_title jsonb, p_body jsonb, p_questions jsonb
)
returns uuid
language plpgsql security definer
set search_path = ''
as $$
declare
  v_title jsonb;
  v_body jsonb;
  v_id uuid;
  v_course uuid;
  v_position int;
  q jsonb;
  v_options jsonb;
  v_correct int;
  v_n int := 0;
begin
  perform public.require_admin();
  v_title := public.clean_local_text(p_title, 120, 'Lesson title');
  v_body := public.clean_local_text(p_body, 20000, 'Lesson text');
  if p_questions is null or jsonb_typeof(p_questions) <> 'array'
     or jsonb_array_length(p_questions) > 10 then
    raise exception 'At most 10 questions' using errcode = 'BB008';
  end if;

  if p_id is null then
    v_course := p_course;
    if not exists (select 1 from public.courses where id = v_course for update) then
      raise exception 'No such course' using errcode = 'P0002';
    end if;
    select coalesce(max(position), 0) + 1 into v_position
      from public.lessons where course_id = v_course;
    insert into public.lessons (course_id, position, title, body)
    values (v_course, v_position, v_title, v_body)
    returning id into v_id;
  else
    update public.lessons set title = v_title, body = v_body
     where id = p_id
    returning id, course_id, position into v_id, v_course, v_position;
    if v_id is null then
      raise exception 'No such lesson' using errcode = 'P0002';
    end if;
  end if;

  delete from public.quiz_questions where lesson_id = v_id;
  for q in select * from jsonb_array_elements(p_questions) loop
    v_n := v_n + 1;
    if jsonb_typeof(q -> 'options') is distinct from 'array'
       or jsonb_array_length(q -> 'options') not between 2 and 5 then
      raise exception 'Question % needs 2 to 5 answers', v_n using errcode = 'BB008';
    end if;
    select jsonb_agg(public.clean_local_text(o, 200, 'Answer') order by i)
      into v_options
      from jsonb_array_elements(q -> 'options') with ordinality as t(o, i);
    v_correct := (q ->> 'correct_index')::int;
    if v_correct is null or v_correct < 0 or v_correct >= jsonb_array_length(v_options) then
      raise exception 'Question % has no right answer', v_n using errcode = 'BB008';
    end if;
    insert into public.quiz_questions (lesson_id, position, prompt, options, correct_index, explanation)
    values (v_id, v_n, public.clean_local_text(q -> 'prompt', 300, 'Question'), v_options,
            v_correct,
            case when jsonb_typeof(q -> 'explanation') = 'object'
                      and btrim(coalesce(q -> 'explanation' ->> 'en', '')) <> ''
                 then public.clean_local_text(q -> 'explanation', 500, 'Explanation') end);
  end loop;

  perform public.check_published_course(v_course);
  perform public.log_audit(
    case when p_id is null then 'lesson.created' else 'lesson.changed' end,
    'lessons', v_id::text,
    jsonb_build_object('course', (select title ->> 'en' from public.courses where id = v_course),
                       'position', v_position, 'title', v_title ->> 'en'));
  return v_id;
end;
$$;
revoke execute on function public.admin_save_lesson(uuid, uuid, jsonb, jsonb, jsonb) from public, anon;

-- Swaps a lesson with the one above (up) or below it.
create or replace function public.admin_move_lesson(p_lesson uuid, p_up boolean)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  l public.lessons;
  o public.lessons;
  v_temp int;
begin
  perform public.require_admin();
  select * into l from public.lessons where id = p_lesson;
  if l.id is null then
    raise exception 'No such lesson' using errcode = 'P0002';
  end if;
  perform 1 from public.courses where id = l.course_id for update;
  select * into o from public.lessons
   where course_id = l.course_id
     and position = l.position + case when p_up then -1 else 1 end;
  if o.id is null then
    return;
  end if;
  select max(position) + 1 into v_temp from public.lessons where course_id = l.course_id;
  update public.lessons set position = v_temp where id = l.id;
  update public.lessons set position = l.position where id = o.id;
  update public.lessons set position = o.position where id = l.id;
  perform public.log_audit('lesson.moved', 'lessons', l.id::text,
    jsonb_build_object('course', (select title ->> 'en' from public.courses where id = l.course_id),
                       'title', l.title ->> 'en', 'from', l.position, 'to', o.position));
end;
$$;
revoke execute on function public.admin_move_lesson(uuid, boolean) from public, anon;

-- Deletes a lesson nobody has started; the ones after it move up.
create or replace function public.admin_delete_lesson(p_lesson uuid)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  l public.lessons;
  r record;
begin
  perform public.require_admin();
  select * into l from public.lessons where id = p_lesson;
  if l.id is null then
    return;
  end if;
  perform 1 from public.courses where id = l.course_id for update;
  if exists (select 1 from public.lesson_progress where lesson_id = l.id) then
    raise exception 'People have started this lesson' using errcode = 'BB012';
  end if;
  if (select is_published from public.courses where id = l.course_id)
     and (select count(*) from public.lessons where course_id = l.course_id) = 1 then
    raise exception 'A published course needs a lesson' using errcode = 'BB008';
  end if;
  delete from public.lessons where id = l.id;
  for r in select id from public.lessons
            where course_id = l.course_id and position > l.position
            order by position loop
    update public.lessons set position = position - 1 where id = r.id;
  end loop;
  perform public.log_audit('lesson.deleted', 'lessons', l.id::text,
    jsonb_build_object('course', (select title ->> 'en' from public.courses where id = l.course_id),
                       'position', l.position, 'title', l.title ->> 'en'));
end;
$$;
revoke execute on function public.admin_delete_lesson(uuid) from public, anon;

-- --------------------------------------------------------------- audit reader --
-- Entries about medicines, SOS and safe zones stay out: they would show a
-- named person's health and places (privacy rule, SPRINT_7_PLAN.md).
create or replace function public.admin_audit_visible(p_action text)
returns boolean
language sql immutable
set search_path = ''
as $$
  select p_action !~ '^(medicine|sos|zone|location|checkin)\.';
$$;

-- 50 entries a page (51 are returned so the app knows if there are older).
create or replace function public.admin_audit_log(
  p_offset int default 0, p_action text default null, p_actor uuid default null,
  p_from date default null, p_to date default null
)
returns table (
  id bigint, created_at timestamptz, actor_id uuid, actor_name text, actor_role text,
  action text, target_table text, target_id text, target_name text, details jsonb
)
language plpgsql stable security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return query
  select a.id, a.created_at, a.actor_id, ap.full_name, ap.role::text,
         a.action, a.target_table, a.target_id,
         case a.target_table
           when 'profiles' then (select tp.full_name from public.profiles tp
                                 where tp.id::text = a.target_id)
           when 'senior_caregivers' then (select tp.full_name from public.profiles tp
                                          where tp.id::text = a.target_id)
           when 'courses' then coalesce((select tc.title ->> 'en' from public.courses tc
                                         where tc.id::text = a.target_id),
                                        a.details ->> 'title')
           when 'lessons' then a.details ->> 'course'
           else null
         end,
         -- Only what the console shows: the reason and the names it needs.
         jsonb_strip_nulls(jsonb_build_object(
           'reason', a.details ->> 'reason', 'name', a.details ->> 'name',
           'title', a.details ->> 'title', 'position', a.details -> 'position',
           'from', a.details -> 'from', 'to', a.details -> 'to',
           'action', a.details ->> 'action'))
  from public.audit_log a
  left join public.profiles ap on ap.id = a.actor_id
  where public.admin_audit_visible(a.action)
    and (p_action is null or a.action = p_action)
    and (p_actor is null or a.actor_id = p_actor)
    and (p_from is null or a.created_at >= (p_from::timestamp at time zone 'Asia/Kuala_Lumpur'))
    and (p_to is null or a.created_at < ((p_to + 1)::timestamp at time zone 'Asia/Kuala_Lumpur'))
  order by a.created_at desc, a.id desc
  offset greatest(coalesce(p_offset, 0), 0)
  limit 51;
end;
$$;
revoke execute on function public.admin_audit_log(int, text, uuid, date, date) from public, anon;

-- The choices for the audit log filters.
create or replace function public.admin_audit_filters()
returns jsonb
language plpgsql stable security definer
set search_path = ''
as $$
begin
  perform public.require_admin();
  return jsonb_build_object(
    'actions', coalesce((select jsonb_agg(action order by action) from (
      select distinct action from public.audit_log
      where public.admin_audit_visible(action)) x), '[]'::jsonb),
    'actors', coalesce((select jsonb_agg(jsonb_build_object('id', p.id, 'name', p.full_name,
                                                            'role', p.role)
                                         order by p.full_name) from (
      select distinct actor_id from public.audit_log
      where actor_id is not null and public.admin_audit_visible(action)) x
      join public.profiles p on p.id = x.actor_id), '[]'::jsonb));
end;
$$;
revoke execute on function public.admin_audit_filters() from public, anon;
