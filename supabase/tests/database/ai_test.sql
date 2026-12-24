-- Sprint 5 (AI) rules. Run with: npx supabase test db
-- Relies on supabase/seed.sql (Mak Siti 11111111-..., senior; Aminah 22222222-...,
-- her caregiver with alerts; Admin 33333333-...).
begin;
create extension if not exists pgtap with schema extensions;
select plan(26);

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

-- Quota (called by the Edge Function with the service role) ------------------------
-- Sprint 5.6 raised the per-minute limit from 6 to 10.
select is(public.ai_limits(), '{"per_minute": 10, "per_day": 60}'::jsonb, 'limits');
select is(
  public.ai_take_quota('11111111-1111-4111-8111-111111111111', 'companion') ->> 'ok',
  'true', 'the first request is allowed');
select is(
  (select count(*)::int from public.ai_requests
    where user_id = '11111111-1111-4111-8111-111111111111'),
  1, 'and counted, without its text');
select public.ai_take_quota('11111111-1111-4111-8111-111111111111', 'scam_check')
  from generate_series(1, 9);
select is(
  public.ai_take_quota('11111111-1111-4111-8111-111111111111', 'course_helper') ->> 'ok',
  'false', 'an eleventh request in a minute is refused, whatever the feature');
select ok(
  (public.ai_take_quota('11111111-1111-4111-8111-111111111111', 'companion')
     ->> 'retry_after_seconds')::int between 1 and 60,
  'and says how long to wait');
select is(
  (select count(*)::int from public.ai_requests
    where user_id = '11111111-1111-4111-8111-111111111111'),
  10, 'refused requests are not counted');

-- The daily limit counts the last 24 hours.
update public.ai_requests set created_at = now() - interval '2 hours';
insert into public.ai_requests (user_id, mode, created_at)
  select '11111111-1111-4111-8111-111111111111', 'companion', now() - interval '3 hours'
    from generate_series(1, 50);
select is(
  public.ai_take_quota('11111111-1111-4111-8111-111111111111', 'companion') ->> 'ok',
  'false', 'the sixty-first request in a day is refused');
select ok(
  (public.ai_take_quota('11111111-1111-4111-8111-111111111111', 'companion')
     ->> 'retry_after_seconds')::int > 20 * 3600,
  'until the oldest one is a day old');
select is(
  public.ai_take_quota('22222222-2222-4222-8222-222222222222', 'scam_check') ->> 'ok',
  'true', 'each person has their own quota');

select public.purge_old_ai_requests('1 hour');
select is((select count(*)::int from public.ai_requests where created_at < now() - interval '1 hour'),
  0, 'old request counts are purged');

-- Consent --------------------------------------------------------------------------
select is(public.has_ai_consent('11111111-1111-4111-8111-111111111111'), false,
  'no AI consent until the senior agrees');
insert into public.consents (user_id, consent_type, granted)
  values ('11111111-1111-4111-8111-111111111111', 'ai_chat', true);
select is(public.has_ai_consent('11111111-1111-4111-8111-111111111111'), true,
  'agreeing turns it on');
insert into public.consents (user_id, consent_type, granted)
  values ('11111111-1111-4111-8111-111111111111', 'ai_chat', false);
select is(public.has_ai_consent('11111111-1111-4111-8111-111111111111'), false,
  'the latest answer wins: turning it off');

-- Support alerts ---------------------------------------------------------------------
select is(public.raise_support_alert('11111111-1111-4111-8111-111111111111'),
  array['Aminah'], 'raising an alert names the caregivers who get alerts');
select public.raise_support_alert('11111111-1111-4111-8111-111111111111');
select is(
  (select count(*)::int from public.support_alerts
    where senior_id = '11111111-1111-4111-8111-111111111111' and resolved_at is null),
  1, 'at most one open alert per senior');

-- Functions only the Edge Function may call.
select pg_temp.act_as('11111111-1111-4111-8111-111111111111');
select throws_ok(
  $$ select public.ai_take_quota('11111111-1111-4111-8111-111111111111', 'companion') $$,
  '42501', null, 'the app cannot take quota itself');
select throws_ok(
  $$ select public.raise_support_alert('11111111-1111-4111-8111-111111111111') $$,
  '42501', null, 'the app cannot raise a support alert itself');
select throws_ok(
  $$ insert into public.ai_requests (user_id, mode)
       values ('11111111-1111-4111-8111-111111111111', 'companion') $$,
  '42501', null, 'the app cannot write request counts');
select is(
  (select count(*)::int from public.support_alerts), 1,
  'the senior sees her own alert');
select throws_ok(
  $$ select public.resolve_support_alert(
       (select id from public.support_alerts limit 1)) $$,
  '42501', null, 'the senior cannot clear it herself');

-- The caregiver with alerts sees it (but no chat) and clears it.
select pg_temp.act_as_superuser();
insert into public.ai_sessions (id, user_id, mode)
  values ('a1000000-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111', 'companion');
insert into public.ai_messages (session_id, role, content, flagged, flag_reason)
  values ('a1000000-0000-4000-8000-000000000001', 'user', 'private words', true, 'distress');
select throws_ok(
  $$ insert into public.ai_messages (session_id, role, content, flag_reason)
       values ('a1000000-0000-4000-8000-000000000001', 'user', 'x', 'rude') $$,
  '23514', null, 'flag reasons are one of the known guardrails');

select pg_temp.act_as('22222222-2222-4222-8222-222222222222');
select is((select count(*)::int from public.support_alerts), 1,
  'the caregiver with alerts sees the alert');
select is((select count(*)::int from public.ai_messages), 0,
  'but never the chat');
select lives_ok(
  $$ select public.resolve_support_alert((select id from public.support_alerts limit 1)) $$,
  'and can clear it after checking on her');

select pg_temp.act_as('33333333-3333-4333-8333-333333333333');
select is((select count(*)::int from public.ai_messages where flagged), 0,
  'admins never read AI friend messages, flagged ones included (Sprint 7)');
select is((select count(*)::int from public.support_alerts), 0,
  'nor which senior raised a support alert');

select * from finish();
rollback;
