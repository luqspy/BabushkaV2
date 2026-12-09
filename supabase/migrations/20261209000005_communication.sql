-- =============================================================================
-- Babushka! — Family chat, community channels, moderation, AI conversations
-- One conversations table covers both 1:1 family chat ('direct') and
-- interest-based community channels ('channel').
-- =============================================================================

create type public.conversation_kind as enum ('direct', 'channel');
create type public.report_status     as enum ('open', 'actioned', 'dismissed');
create type public.ai_mode           as enum ('companion', 'scam_check', 'course_helper');
create type public.ai_role           as enum ('user', 'assistant');

create table public.conversations (
  id          uuid primary key default gen_random_uuid(),
  kind        public.conversation_kind not null,
  title       jsonb check (title is null or public.is_localized(title)),
  description jsonb check (description is null or public.is_localized(description)),
  topic       text check (topic ~ '^[a-z0-9-]+$'),   -- e.g. 'health', 'tech-tips'
  is_public   boolean not null default false,       -- channels anyone may join
  created_by  uuid references public.profiles (id) on delete set null,
  created_at  timestamptz not null default now(),
  check (kind = 'channel' or (not is_public and title is null))
);

create table public.conversation_members (
  conversation_id uuid not null references public.conversations (id) on delete cascade,
  user_id         uuid not null references public.profiles (id) on delete cascade,
  is_moderator    boolean not null default false,
  last_read_at    timestamptz not null default now(),
  is_muted        boolean not null default false,
  joined_at       timestamptz not null default now(),
  primary key (conversation_id, user_id)
);
create index conversation_members_user_idx on public.conversation_members (user_id);

create table public.messages (
  id              uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations (id) on delete cascade,
  sender_id       uuid references public.profiles (id) on delete set null,
  body            text not null check (char_length(body) between 1 and 4000),
  created_at      timestamptz not null default now(),
  edited_at       timestamptz,
  deleted_at      timestamptz,
  deleted_by      uuid references public.profiles (id) on delete set null
);
create index messages_conversation_time_idx on public.messages (conversation_id, created_at desc);

create table public.user_blocks (
  blocker_id uuid not null references public.profiles (id) on delete cascade,
  blocked_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);

create table public.reports (
  id          uuid primary key default gen_random_uuid(),
  reporter_id uuid references public.profiles (id) on delete set null,
  message_id  uuid references public.messages (id) on delete cascade,
  reported_user_id uuid references public.profiles (id) on delete cascade,
  reason      text not null check (char_length(reason) between 1 and 500),
  status      public.report_status not null default 'open',
  reviewed_by uuid references public.profiles (id) on delete set null,
  reviewed_at timestamptz,
  created_at  timestamptz not null default now(),
  check (message_id is not null or reported_user_id is not null)
);
create index reports_open_idx on public.reports (created_at desc) where status = 'open';

create table public.ai_sessions (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references public.profiles (id) on delete cascade,
  mode       public.ai_mode not null,
  created_at timestamptz not null default now()
);
create index ai_sessions_user_idx on public.ai_sessions (user_id, created_at desc);

create table public.ai_messages (
  id         bigint generated always as identity primary key,
  session_id uuid not null references public.ai_sessions (id) on delete cascade,
  role       public.ai_role not null,
  content    text not null check (char_length(content) <= 8000),
  -- set by the AI function when guardrails trigger (distress, medical, abuse)
  flagged    boolean not null default false,
  flag_reason text,
  created_at timestamptz not null default now()
);
create index ai_messages_session_idx on public.ai_messages (session_id, id);
create index ai_messages_flagged_idx on public.ai_messages (created_at desc) where flagged;

-- Membership helpers ------------------------------------------------------------------
create or replace function public.is_member(p_conversation uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.conversation_members
    where conversation_id = p_conversation and user_id = auth.uid()
  );
$$;

create or replace function public.is_moderator(p_conversation uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select public.is_admin() or exists (
    select 1 from public.conversation_members
    where conversation_id = p_conversation and user_id = auth.uid() and is_moderator
  );
$$;

-- Start (or reuse) a 1:1 chat. Allowed between linked senior/caregiver pairs.
create or replace function public.get_or_create_direct_conversation(p_other uuid)
returns uuid
language plpgsql security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if not public.is_linked(auth.uid(), p_other) then
    raise exception 'You can only message family members you are linked with'
      using errcode = '42501';
  end if;

  select c.id into v_id
  from public.conversations c
  join public.conversation_members a on a.conversation_id = c.id and a.user_id = auth.uid()
  join public.conversation_members b on b.conversation_id = c.id and b.user_id = p_other
  where c.kind = 'direct'
  limit 1;

  if v_id is null then
    insert into public.conversations (kind, created_by) values ('direct', auth.uid())
    returning id into v_id;
    insert into public.conversation_members (conversation_id, user_id)
    values (v_id, auth.uid()), (v_id, p_other);
  end if;
  return v_id;
end;
$$;
revoke execute on function public.get_or_create_direct_conversation(uuid) from public, anon;

alter table public.conversations        enable row level security;
alter table public.conversation_members enable row level security;
alter table public.messages             enable row level security;
alter table public.user_blocks          enable row level security;
alter table public.reports              enable row level security;
alter table public.ai_sessions          enable row level security;
alter table public.ai_messages          enable row level security;

create policy "conversations: members, public channels, admin"
  on public.conversations for select to authenticated
  using (is_public or public.is_member(id) or public.is_admin());
create policy "conversations: admin manages channels"
  on public.conversations for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "members: see fellow members"
  on public.conversation_members for select to authenticated
  using (public.is_member(conversation_id) or public.is_admin());
create policy "members: join public channel as self"
  on public.conversation_members for insert to authenticated
  with check (
    user_id = auth.uid() and not is_moderator
    and exists (select 1 from public.conversations c
                where c.id = conversation_id and c.is_public)
  );
create policy "members: update own read state"
  on public.conversation_members for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());
create policy "members: leave or moderator removes"
  on public.conversation_members for delete to authenticated
  using (user_id = auth.uid() or public.is_moderator(conversation_id));

create policy "messages: members read"
  on public.messages for select to authenticated
  using (public.is_member(conversation_id) or public.is_admin());
create policy "messages: members send as self"
  on public.messages for insert to authenticated
  with check (sender_id = auth.uid() and public.is_member(conversation_id)
              and deleted_at is null);
create policy "messages: author edits, moderator removes"
  on public.messages for update to authenticated
  using (sender_id = auth.uid() or public.is_moderator(conversation_id))
  with check (sender_id = auth.uid() or public.is_moderator(conversation_id));

create policy "blocks: own"
  on public.user_blocks for all to authenticated
  using (blocker_id = auth.uid()) with check (blocker_id = auth.uid());

create policy "reports: reporter and admin read"
  on public.reports for select to authenticated
  using (reporter_id = auth.uid() or public.is_admin());
create policy "reports: file as self"
  on public.reports for insert to authenticated
  with check (reporter_id = auth.uid() and status = 'open');
create policy "reports: admin reviews"
  on public.reports for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- AI chats are private to the user. Admins see only guardrail-flagged messages.
create policy "ai sessions: own"
  on public.ai_sessions for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "ai messages: own"
  on public.ai_messages for select to authenticated
  using (exists (select 1 from public.ai_sessions s
                 where s.id = session_id and s.user_id = auth.uid()));
create policy "ai messages: admin reads flagged"
  on public.ai_messages for select to authenticated
  using (flagged and public.is_admin());
-- Inserts happen in the AI Edge Function with the service role.

-- Realtime ---------------------------------------------------------------------------
alter publication supabase_realtime add table
  public.messages, public.sos_events, public.location_pings, public.checkins;
