-- =============================================================================
-- Babushka! — Sprint 6: Messaging
--
-- Family chat (1:1 between a linked senior and caregiver) and interest channels
-- for seniors, on the Sprint 0 tables. This migration adds:
--   * clean message text (trimmed, 1–1,000 characters, no control characters)
--     and a limit of 30 messages a minute per person;
--   * blocking in both directions: no direct messages, and channel messages
--     from someone she blocked are hidden from her;
--   * removal that keeps the words for the admin only ('removed_messages');
--   * reports with a category, which only members can file about what they
--     can see, and a moderation queue the admin works through;
--   * bans from channels ('channel_bans');
--   * the functions the app calls: inbox, channel list, people in a chat,
--     mark as read, remove a message, moderate a report.
--
-- The channels themselves are made by the admin (the local demo has the four
-- from supabase/seed.sql).
--
-- It also closes two gaps in the Sprint 0 rules: a member could update their
-- own membership row (including is_moderator), and an author could rewrite a
-- message's conversation or sender. Both now go through functions.
-- =============================================================================

-- Error codes the app turns into messages (see SupabaseBackend._guard):
--   BB001  blocked (either person blocked the other, or banned from channels)
--   BB002  too many messages in the last minute
--   BB003  message empty or too long after clean-up
--   BB004  not allowed to message this person (not linked family)

-- Message text ---------------------------------------------------------------------
create or replace function public.clean_message_body()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- Control characters (except new line and tab) are removed, line endings
  -- are made the same, and more than two empty lines in a row become two.
  new.body := regexp_replace(new.body, E'[\\x01-\\x08\\x0B\\x0C\\x0E-\\x1F\\x7F]', '', 'g');
  new.body := replace(new.body, E'\r\n', E'\n');
  new.body := replace(new.body, E'\r', E'\n');
  new.body := regexp_replace(new.body, E'\n{3,}', E'\n\n', 'g');
  new.body := btrim(new.body, E' \n\t');
  if char_length(new.body) = 0 or char_length(new.body) > 1000 then
    raise exception 'A message must have 1 to 1000 characters'
      using errcode = 'BB003';
  end if;
  return new;
end;
$$;

create trigger messages_clean_body
  before insert on public.messages
  for each row execute function public.clean_message_body();

-- No more than 30 messages a minute from one person.
create index messages_sender_time_idx on public.messages (sender_id, created_at desc);

create or replace function public.limit_message_rate()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if (select count(*) from public.messages
      where sender_id = new.sender_id
        and created_at > now() - interval '1 minute') >= 30 then
    raise exception 'Too many messages, please wait a minute'
      using errcode = 'BB002';
  end if;
  return new;
end;
$$;

create trigger messages_limit_rate
  before insert on public.messages
  for each row execute function public.limit_message_rate();

-- Blocks and channel bans -----------------------------------------------------------
create or replace function public.is_blocked_between(p_a uuid, p_b uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_blocks
    where (blocker_id = p_a and blocked_id = p_b)
       or (blocker_id = p_b and blocked_id = p_a)
  );
$$;

-- Whether the signed-in user blocked [p_user] (hides their channel messages).
create or replace function public.i_blocked(p_user uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_blocks
    where blocker_id = auth.uid() and blocked_id = p_user
  );
$$;

create table public.channel_bans (
  user_id    uuid primary key references public.profiles (id) on delete cascade,
  banned_by  uuid references public.profiles (id) on delete set null,
  reason     text check (reason is null or char_length(reason) <= 500),
  created_at timestamptz not null default now()
);
alter table public.channel_bans enable row level security;

create policy "channel bans: own or admin read"
  on public.channel_bans for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy "channel bans: admin manages"
  on public.channel_bans for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- The other person in a direct chat.
create or replace function public.direct_partner(p_conversation uuid)
returns uuid
language sql stable security definer
set search_path = ''
as $$
  select m.user_id from public.conversation_members m
  join public.conversations c on c.id = m.conversation_id
  where c.id = p_conversation and c.kind = 'direct' and m.user_id <> auth.uid()
  limit 1;
$$;

-- Whether the signed-in user may send in [p_conversation] now:
--   direct:  a member, still linked to the other person, neither blocked;
--   channel: a member, a senior (or admin), and not banned from channels.
create or replace function public.can_post(p_conversation uuid)
returns boolean
language plpgsql stable security definer
set search_path = ''
as $$
declare
  v_kind public.conversation_kind;
  v_other uuid;
begin
  select kind into v_kind from public.conversations where id = p_conversation;
  if v_kind is null or not public.is_member(p_conversation) then
    return false;
  end if;
  if v_kind = 'direct' then
    v_other := public.direct_partner(p_conversation);
    return v_other is not null
       and public.is_linked(auth.uid(), v_other)
       and not public.is_blocked_between(auth.uid(), v_other);
  end if;
  return not exists (select 1 from public.channel_bans where user_id = auth.uid())
     and exists (select 1 from public.profiles
                 where id = auth.uid() and role in ('senior', 'admin')
                   and not is_suspended);
end;
$$;

-- Messages: who reads, who sends ---------------------------------------------------
-- The admin used to be able to read every message, family chats included.
-- Family chats are private (PDPA): the admin now reads channel messages, and
-- a family message only when someone reports it (through moderation_queue).
create or replace function public.is_channel(p_conversation uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (select 1 from public.conversations
                 where id = p_conversation and kind = 'channel');
$$;

drop policy "messages: members read" on public.messages;
create policy "messages: members read, minus people she blocked"
  on public.messages for select to authenticated
  using ((public.is_member(conversation_id) and not public.i_blocked(sender_id))
         or (public.is_admin() and public.is_channel(conversation_id)));

drop policy "messages: members send as self" on public.messages;
create policy "messages: send as self where allowed"
  on public.messages for insert to authenticated
  with check (sender_id = auth.uid() and deleted_at is null and deleted_by is null
              and edited_at is null and public.can_post(conversation_id));

-- Nobody updates messages directly any more: removal goes through
-- remove_message(), which keeps the words for the admin.
drop policy "messages: author edits, moderator removes" on public.messages;

-- Why the insert policy refused, as an error the app can explain. Runs after
-- row-level security has allowed membership, so it only adds the reason.
create or replace function public.explain_message_refusal()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
declare
  v_kind public.conversation_kind;
  v_other uuid;
begin
  select kind into v_kind from public.conversations where id = new.conversation_id;
  if v_kind = 'direct' then
    select m.user_id into v_other from public.conversation_members m
    where m.conversation_id = new.conversation_id and m.user_id <> new.sender_id
    limit 1;
    if v_other is not null and public.is_blocked_between(new.sender_id, v_other) then
      raise exception 'Blocked' using errcode = 'BB001';
    end if;
    if v_other is not null and not public.is_linked(new.sender_id, v_other) then
      raise exception 'Not linked' using errcode = 'BB004';
    end if;
  elsif exists (select 1 from public.channel_bans where user_id = new.sender_id) then
    raise exception 'Banned from channels' using errcode = 'BB001';
  end if;
  return new;
end;
$$;

create trigger messages_explain_refusal
  before insert on public.messages
  for each row execute function public.explain_message_refusal();

-- Removed messages keep their words for the admin only.
create table public.removed_messages (
  message_id uuid primary key references public.messages (id) on delete cascade,
  body       text not null,
  removed_by uuid references public.profiles (id) on delete set null,
  removed_at timestamptz not null default now()
);
alter table public.removed_messages enable row level security;
create policy "removed messages: admin reads"
  on public.removed_messages for select to authenticated
  using (public.is_admin());

-- Removes a message: its author, a channel moderator or the admin. Everyone
-- else then sees "Message removed".
create or replace function public.remove_message(p_message uuid)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  m public.messages;
begin
  select * into m from public.messages where id = p_message for update;
  if m.id is null then
    raise exception 'No such message' using errcode = 'P0002';
  end if;
  if not (m.sender_id = auth.uid() or public.is_moderator(m.conversation_id)) then
    raise exception 'Not allowed' using errcode = '42501';
  end if;
  if m.deleted_at is not null then
    return;
  end if;
  insert into public.removed_messages (message_id, body, removed_by)
  values (m.id, m.body, auth.uid());
  update public.messages
     set body = '-', deleted_at = now(), deleted_by = auth.uid()
   where id = m.id;
  if m.sender_id is distinct from auth.uid() then
    perform public.log_audit('remove_message', 'messages', m.id::text,
      jsonb_build_object('conversation', m.conversation_id, 'sender', m.sender_id));
  end if;
end;
$$;
revoke execute on function public.remove_message(uuid) from public, anon;

-- Membership: read marks and leaving ------------------------------------------------
-- The old policy let a member change any column of their own row, including
-- is_moderator. Read marks now move forward only, through mark_read().
drop policy "members: update own read state" on public.conversation_members;

create or replace function public.mark_read(p_conversation uuid)
returns void
language sql security definer
set search_path = ''
as $$
  update public.conversation_members
     set last_read_at = greatest(last_read_at, now())
   where conversation_id = p_conversation and user_id = auth.uid();
$$;
revoke execute on function public.mark_read(uuid) from public, anon;

-- Leaving is for channels; a family chat stays while the link does.
drop policy "members: leave or moderator removes" on public.conversation_members;
create policy "members: leave a channel or moderator removes"
  on public.conversation_members for delete to authenticated
  using (
    public.is_moderator(conversation_id)
    or (user_id = auth.uid() and exists (
          select 1 from public.conversations c
          where c.id = conversation_id and c.kind = 'channel'))
  );

-- Only seniors (and the admin) join channels; the proposal's channels are for
-- older people to meet each other.
drop policy "members: join public channel as self" on public.conversation_members;
create policy "members: senior joins a public channel as self"
  on public.conversation_members for insert to authenticated
  with check (
    user_id = auth.uid() and not is_moderator
    and exists (select 1 from public.conversations c
                where c.id = conversation_id and c.is_public)
    and exists (select 1 from public.profiles p
                where p.id = auth.uid() and p.role in ('senior', 'admin'))
  );

-- Family chat: also refused when either person blocked the other.
create or replace function public.get_or_create_direct_conversation(p_other uuid)
returns uuid
language plpgsql security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if p_other is null or p_other = auth.uid() then
    raise exception 'Not allowed' using errcode = '42501';
  end if;

  select c.id into v_id
  from public.conversations c
  join public.conversation_members a on a.conversation_id = c.id and a.user_id = auth.uid()
  join public.conversation_members b on b.conversation_id = c.id and b.user_id = p_other
  where c.kind = 'direct'
  limit 1;
  -- An old chat can still be opened and read; sending is checked separately.
  if v_id is not null then
    return v_id;
  end if;

  if public.is_blocked_between(auth.uid(), p_other) then
    raise exception 'Blocked' using errcode = 'BB001';
  end if;
  if not public.is_linked(auth.uid(), p_other) then
    raise exception 'You can only message family members you are linked with'
      using errcode = 'BB004';
  end if;

  insert into public.conversations (kind, created_by) values ('direct', auth.uid())
  returning id into v_id;
  insert into public.conversation_members (conversation_id, user_id)
  values (v_id, auth.uid()), (v_id, p_other);
  return v_id;
end;
$$;
revoke execute on function public.get_or_create_direct_conversation(uuid) from public, anon;

-- Reports ----------------------------------------------------------------------------
alter table public.reports
  add column category text not null default 'other'
    check (category in ('scam', 'rude', 'unwanted', 'other')),
  add column conversation_id uuid references public.conversations (id) on delete set null,
  add column action text check (action in ('removed', 'banned', 'dismissed'));

-- A member can only report what they can see, and never themselves.
create or replace function public.can_report(p_message uuid, p_user uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select (p_user is null or p_user <> auth.uid())
     and (p_message is null or exists (
           select 1 from public.messages m
           where m.id = p_message and public.is_member(m.conversation_id)))
     and (p_user is null or p_message is not null or exists (
           select 1 from public.conversation_members a
           join public.conversation_members b using (conversation_id)
           where a.user_id = auth.uid() and b.user_id = p_user));
$$;

drop policy "reports: file as self" on public.reports;
create policy "reports: file as self about what she can see"
  on public.reports for insert to authenticated
  with check (reporter_id = auth.uid() and status = 'open'
              and reviewed_by is null and action is null
              and public.can_report(message_id, reported_user_id));

-- Admin: work through a report. 'remove' removes the message, 'ban' also
-- stops the sender posting in channels, 'dismiss' closes it with no action.
create or replace function public.moderate_report(p_report uuid, p_action text)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  r public.reports;
  v_sender uuid;
begin
  if not public.is_admin() then
    raise exception 'Only administrators can moderate' using errcode = '42501';
  end if;
  if p_action not in ('remove', 'ban', 'dismiss') then
    raise exception 'Unknown action' using errcode = '22023';
  end if;
  select * into r from public.reports where id = p_report for update;
  if r.id is null then
    raise exception 'No such report' using errcode = 'P0002';
  end if;

  if p_action in ('remove', 'ban') and r.message_id is not null then
    perform public.remove_message(r.message_id);
  end if;
  if p_action = 'ban' then
    select sender_id into v_sender from public.messages where id = r.message_id;
    v_sender := coalesce(v_sender, r.reported_user_id);
    if v_sender is not null then
      insert into public.channel_bans (user_id, banned_by, reason)
      values (v_sender, auth.uid(), r.category)
      on conflict (user_id) do nothing;
    end if;
  end if;

  update public.reports
     set status = case when p_action = 'dismiss' then 'dismissed' else 'actioned' end::public.report_status,
         action = case p_action when 'remove' then 'removed'
                                when 'ban' then 'banned' else 'dismissed' end,
         reviewed_by = auth.uid(), reviewed_at = now()
   where id = r.id;
  perform public.log_audit('moderate_report', 'reports', r.id::text,
    jsonb_build_object('action', p_action));
end;
$$;
revoke execute on function public.moderate_report(uuid, text) from public, anon;

-- The admin's queue: open reports first, with the words (also of a removed
-- message) and the names involved.
create or replace function public.moderation_queue()
returns table (
  id uuid, category text, reason text, status text, action text,
  created_at timestamptz, reporter_name text, reported_name text,
  message_id uuid, message_body text, message_at timestamptz,
  message_removed boolean, conversation_kind text, conversation_title jsonb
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
         m.deleted_at is not null, c.kind::text, c.title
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

-- What the app lists -----------------------------------------------------------------
-- Her chats (family and joined channels), newest first, each with the last
-- message she can see and how many arrived since she last read it.
create or replace function public.my_conversations()
returns table (
  conversation_id uuid, kind text, title jsonb, topic text,
  other_id uuid, other_name text,
  last_body text, last_at timestamptz, last_from_me boolean, last_removed boolean,
  unread int, can_post boolean
)
language sql stable security definer
set search_path = ''
as $$
  select c.id, c.kind::text, c.title, c.topic,
         o.user_id, op.full_name,
         lm.body, lm.created_at, lm.sender_id = auth.uid(), lm.deleted_at is not null,
         (select count(*)::int from public.messages x
           where x.conversation_id = c.id and x.created_at > me.last_read_at
             and x.sender_id is distinct from auth.uid() and x.deleted_at is null
             and not public.i_blocked(x.sender_id)),
         public.can_post(c.id)
  from public.conversation_members me
  join public.conversations c on c.id = me.conversation_id
  left join public.conversation_members o
    on c.kind = 'direct' and o.conversation_id = c.id and o.user_id <> auth.uid()
  left join public.profiles op on op.id = o.user_id
  left join lateral (
    select m.body, m.created_at, m.sender_id, m.deleted_at from public.messages m
    where m.conversation_id = c.id and not public.i_blocked(m.sender_id)
    order by m.created_at desc limit 1
  ) lm on true
  where me.user_id = auth.uid()
  order by coalesce(lm.created_at, c.created_at) desc;
$$;
revoke execute on function public.my_conversations() from public, anon;

-- Every public channel, whether she has joined and how many members it has.
create or replace function public.list_channels()
returns table (
  id uuid, title jsonb, description jsonb, topic text,
  members int, joined boolean
)
language sql stable security definer
set search_path = ''
as $$
  select c.id, c.title, c.description, c.topic,
         (select count(*)::int from public.conversation_members m where m.conversation_id = c.id),
         public.is_member(c.id)
  from public.conversations c
  where c.kind = 'channel' and c.is_public
  order by c.created_at, c.topic;
$$;
revoke execute on function public.list_channels() from public, anon;

-- The names of the people in a chat she belongs to. Only names: never phone
-- numbers or emails, which stay private to linked family.
create or replace function public.conversation_people(p_conversation uuid)
returns table (user_id uuid, name text, is_moderator boolean, blocked boolean)
language sql stable security definer
set search_path = ''
as $$
  select m.user_id, p.full_name, m.is_moderator, public.i_blocked(m.user_id)
  from public.conversation_members m
  join public.profiles p on p.id = m.user_id
  where m.conversation_id = p_conversation
    and (public.is_member(p_conversation) or public.is_admin());
$$;
revoke execute on function public.conversation_people(uuid) from public, anon;

-- People she blocked, with their names, for Settings.
create or replace function public.my_blocks()
returns table (user_id uuid, name text, created_at timestamptz)
language sql stable security definer
set search_path = ''
as $$
  select b.blocked_id, p.full_name, b.created_at
  from public.user_blocks b
  join public.profiles p on p.id = b.blocked_id
  where b.blocker_id = auth.uid()
  order by b.created_at desc;
$$;
revoke execute on function public.my_blocks() from public, anon;

-- Realtime: membership changes (joining, leaving, read marks) refresh the lists.
alter publication supabase_realtime add table public.conversation_members;
