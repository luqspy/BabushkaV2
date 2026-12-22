-- =============================================================================
-- Babushka! — Sprint 6.1: Friends and live chat details
--
-- Older people can become friends and then chat one to one. This migration
-- adds:
--   * 'friendships': one row per pair, pending → accepted or declined. Only
--     functions change it. A declined request is hidden from both people and
--     the same sender can't ask again for 30 days. At most 10 requests a day.
--   * finding people only from a shared channel or by their full phone
--     number. A number that isn't found and a person who doesn't accept
--     requests by phone get the same answer, so nobody learns who uses the app.
--   * the messaging gate: a one-to-one chat needs linked family or an
--     accepted friendship, and no block, to start, to send and to signal.
--   * delivery marks ('last_delivered_at') next to the read marks, moved
--     forward only by the person themself while the chat is allowed.
--   * the access rule for the private Realtime channel that carries
--     "is typing" signals (never stored).
-- =============================================================================

-- Error codes (see SupabaseBackend._guard), in addition to Sprint 6:
--   BB006  more than 10 friend requests in a day

-- Friendships -------------------------------------------------------------------------
create table public.friendships (
  id           uuid primary key default gen_random_uuid(),
  requester_id uuid not null references public.profiles (id) on delete cascade,
  addressee_id uuid not null references public.profiles (id) on delete cascade,
  status       text not null default 'pending'
                 check (status in ('pending', 'accepted', 'declined')),
  created_at   timestamptz not null default now(),
  responded_at timestamptz,
  check (requester_id <> addressee_id)
);
-- One row per pair, whoever asked.
create unique index friendships_pair_idx on public.friendships
  (least(requester_id, addressee_id), greatest(requester_id, addressee_id));
create index friendships_addressee_idx on public.friendships (addressee_id);
alter table public.friendships enable row level security;

-- The two people see a pending or accepted friendship. A declined one is
-- seen by nobody, so the sender is never told. No insert, update or delete
-- policies: every change goes through the functions below.
create policy "friendships: the two people, unless declined"
  on public.friendships for select to authenticated
  using (status <> 'declined' and auth.uid() in (requester_id, addressee_id));

-- Every attempt to send a request, found or not, for the daily limit. Only
-- the functions read or write it.
create table public.friend_request_attempts (
  user_id    uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now()
);
create index friend_request_attempts_idx
  on public.friend_request_attempts (user_id, created_at desc);
alter table public.friend_request_attempts enable row level security;

-- "Who can send me friend requests": people in my channels and people with
-- my number (true, the default), or only people in my channels (false).
alter table public.profiles
  add column friend_requests_by_phone boolean not null default true;

create or replace function public.is_senior(p_user uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (select 1 from public.profiles
                 where id = p_user and role = 'senior' and not is_suspended);
$$;

create or replace function public.are_friends(p_a uuid, p_b uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.friendships
    where status = 'accepted'
      and ((requester_id = p_a and addressee_id = p_b)
        or (requester_id = p_b and addressee_id = p_a))
  );
$$;

-- The messaging gate for one-to-one chats: linked family or accepted friends,
-- and neither has blocked the other.
create or replace function public.may_message(p_a uuid, p_b uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select p_a is not null and p_b is not null
     and (public.is_linked(p_a, p_b) or public.are_friends(p_a, p_b))
     and not public.is_blocked_between(p_a, p_b);
$$;

create or replace function public.shares_channel(p_a uuid, p_b uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.conversation_members a
    join public.conversation_members b on b.conversation_id = a.conversation_id
    join public.conversations c on c.id = a.conversation_id
    where c.kind = 'channel' and a.user_id = p_a and b.user_id = p_b
  );
$$;

-- Asking [p_other]. Returns 'sent', 'accepted' (they had already asked her,
-- or they are already friends) or 'refused'. Every refusal looks the same.
create or replace function public.request_friend(p_other uuid, p_by_phone boolean)
returns text
language plpgsql security definer
set search_path = ''
as $$
declare
  v_me uuid := auth.uid();
  f public.friendships;
begin
  if v_me is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  if (select count(*) from public.friend_request_attempts
      where user_id = v_me and created_at > now() - interval '1 day') >= 10 then
    raise exception 'Too many friend requests today' using errcode = 'BB006';
  end if;
  insert into public.friend_request_attempts (user_id) values (v_me);

  if p_other is null or p_other = v_me
     or not public.is_senior(v_me) or not public.is_senior(p_other)
     or public.is_blocked_between(v_me, p_other) then
    return 'refused';
  end if;
  if p_by_phone then
    if not (select friend_requests_by_phone from public.profiles where id = p_other) then
      return 'refused';
    end if;
  elsif not public.shares_channel(v_me, p_other) then
    return 'refused';
  end if;

  select * into f from public.friendships
  where least(requester_id, addressee_id) = least(v_me, p_other)
    and greatest(requester_id, addressee_id) = greatest(v_me, p_other)
  for update;

  if f.id is null then
    insert into public.friendships (requester_id, addressee_id)
    values (v_me, p_other);
    return 'sent';
  end if;
  if f.status = 'accepted' then
    return 'accepted';
  end if;
  if f.status = 'pending' then
    if f.requester_id = v_me then
      return 'sent';
    end if;
    -- They had already asked her: asking back accepts.
    update public.friendships set status = 'accepted', responded_at = now()
     where id = f.id;
    return 'accepted';
  end if;
  -- Declined. The person who was turned down waits 30 days; the person who
  -- declined may ask at any time.
  if f.requester_id = v_me and f.responded_at > now() - interval '30 days' then
    return 'refused';
  end if;
  update public.friendships
     set requester_id = v_me, addressee_id = p_other, status = 'pending',
         created_at = now(), responded_at = null
   where id = f.id;
  return 'sent';
end;
$$;
revoke execute on function public.request_friend(uuid, boolean) from public, anon, authenticated;

-- From a channel: tap a person's name, then Add friend.
create or replace function public.send_friend_request(p_user uuid)
returns text
language sql security definer
set search_path = ''
as $$
  select public.request_friend(p_user, false);
$$;
revoke execute on function public.send_friend_request(uuid) from public, anon;

-- By full phone number. 012-345 6789, 60123456789 and +60123456789 are the
-- same number; anything that isn't a whole number simply isn't found.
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

-- Only the person asked can answer. Declining tells the sender nothing.
create or replace function public.respond_friend_request(p_user uuid, p_accept boolean)
returns void
language plpgsql security definer
set search_path = ''
as $$
begin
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

-- Only the sender can cancel a request that is still waiting.
create or replace function public.cancel_friend_request(p_user uuid)
returns void
language sql security definer
set search_path = ''
as $$
  delete from public.friendships
   where requester_id = auth.uid() and addressee_id = p_user and status = 'pending';
$$;
revoke execute on function public.cancel_friend_request(uuid) from public, anon;

-- Either friend can end it. Their chat stays readable, but closed.
create or replace function public.remove_friend(p_user uuid)
returns void
language sql security definer
set search_path = ''
as $$
  delete from public.friendships
   where status = 'accepted'
     and ((requester_id = auth.uid() and addressee_id = p_user)
       or (requester_id = p_user and addressee_id = auth.uid()));
$$;
revoke execute on function public.remove_friend(uuid) from public, anon;

-- Blocking someone also ends a friendship and any request between them.
create or replace function public.end_friendship_on_block()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  delete from public.friendships
   where least(requester_id, addressee_id) = least(new.blocker_id, new.blocked_id)
     and greatest(requester_id, addressee_id) = greatest(new.blocker_id, new.blocked_id);
  return new;
end;
$$;

create trigger user_blocks_end_friendship
  after insert on public.user_blocks
  for each row execute function public.end_friendship_on_block();

-- Friends & Requests: her friends, requests to her, and requests she sent,
-- with a channel they share (if any). Names only.
create or replace function public.my_friends()
returns table (user_id uuid, name text, state text, since timestamptz, shared_channel jsonb)
language sql stable security definer
set search_path = ''
as $$
  select o.id, p.full_name,
         case when f.status = 'accepted' then 'friend'
              when f.requester_id = auth.uid() then 'outgoing'
              else 'incoming' end,
         coalesce(f.responded_at, f.created_at),
         (select c.title from public.conversations c
          join public.conversation_members a on a.conversation_id = c.id and a.user_id = auth.uid()
          join public.conversation_members b on b.conversation_id = c.id and b.user_id = o.id
          where c.kind = 'channel' order by c.created_at limit 1)
  from public.friendships f
  cross join lateral (select case when f.requester_id = auth.uid()
                                  then f.addressee_id else f.requester_id end as id) o
  join public.profiles p on p.id = o.id
  where auth.uid() in (f.requester_id, f.addressee_id) and f.status <> 'declined'
  order by p.full_name;
$$;
revoke execute on function public.my_friends() from public, anon;

create or replace function public.friend_requests_by_phone()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select friend_requests_by_phone from public.profiles where id = auth.uid();
$$;
revoke execute on function public.friend_requests_by_phone() from public, anon;

create or replace function public.set_friend_requests_by_phone(p_allow boolean)
returns void
language sql security definer
set search_path = ''
as $$
  update public.profiles set friend_requests_by_phone = p_allow where id = auth.uid();
$$;
revoke execute on function public.set_friend_requests_by_phone(boolean) from public, anon;

-- The messaging gate ------------------------------------------------------------------
create or replace function public.can_post(p_conversation uuid)
returns boolean
language plpgsql stable security definer
set search_path = ''
as $$
declare
  v_kind public.conversation_kind;
begin
  select kind into v_kind from public.conversations where id = p_conversation;
  if v_kind is null or not public.is_member(p_conversation) then
    return false;
  end if;
  if v_kind = 'direct' then
    return public.may_message(auth.uid(), public.direct_partner(p_conversation));
  end if;
  return not exists (select 1 from public.channel_bans where user_id = auth.uid())
     and exists (select 1 from public.profiles
                 where id = auth.uid() and role in ('senior', 'admin')
                   and not is_suspended);
end;
$$;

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
    if v_other is not null and not public.is_linked(new.sender_id, v_other)
       and not public.are_friends(new.sender_id, v_other) then
      raise exception 'Not family or friends' using errcode = 'BB004';
    end if;
  elsif exists (select 1 from public.channel_bans where user_id = new.sender_id) then
    raise exception 'Banned from channels' using errcode = 'BB001';
  end if;
  return new;
end;
$$;

create or replace function public.get_or_create_direct_conversation(p_other uuid)
returns uuid
language plpgsql security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if auth.uid() is null or p_other is null or p_other = auth.uid() then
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
  if not public.may_message(auth.uid(), p_other) then
    raise exception 'You can only message family and friends'
      using errcode = 'BB004';
  end if;

  insert into public.conversations (kind, created_by) values ('direct', auth.uid())
  returning id into v_id;
  insert into public.conversation_members (conversation_id, user_id)
  values (v_id, auth.uid()), (v_id, p_other);
  return v_id;
end;
$$;

-- Delivery and read marks ---------------------------------------------------------------
alter table public.conversation_members
  add column last_delivered_at timestamptz not null default now();
update public.conversation_members set last_delivered_at = last_read_at;

-- Whether she may move her marks in [p_conversation]: a member, and for a
-- one-to-one chat, still allowed to message the other person.
create or replace function public.may_mark(p_conversation uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select public.is_member(p_conversation)
     and (public.is_channel(p_conversation)
          or public.may_message(auth.uid(), public.direct_partner(p_conversation)));
$$;

-- Her app has received everything sent to her in one-to-one chats. Only moves
-- a mark when something new arrived, so it never echoes itself through
-- Realtime.
create or replace function public.mark_delivered()
returns void
language sql security definer
set search_path = ''
as $$
  update public.conversation_members me
     set last_delivered_at = now()
    from public.conversations c
   where me.user_id = auth.uid() and c.id = me.conversation_id and c.kind = 'direct'
     and public.may_mark(c.id)
     and exists (select 1 from public.messages m
                 where m.conversation_id = c.id
                   and m.sender_id is distinct from auth.uid()
                   and m.created_at > me.last_delivered_at);
$$;
revoke execute on function public.mark_delivered() from public, anon;

-- She has the chat open with the newest message on screen.
create or replace function public.mark_read(p_conversation uuid)
returns void
language sql security definer
set search_path = ''
as $$
  update public.conversation_members me
     set last_read_at = now(),
         last_delivered_at = greatest(me.last_delivered_at, now())
   where me.conversation_id = p_conversation and me.user_id = auth.uid()
     and public.may_mark(p_conversation)
     and exists (select 1 from public.messages m
                 where m.conversation_id = p_conversation
                   and m.sender_id is distinct from auth.uid()
                   and m.created_at > me.last_read_at);
$$;
revoke execute on function public.mark_read(uuid) from public, anon;

-- The other person's marks in a one-to-one chat, while the chat is allowed.
create or replace function public.chat_marks(p_conversation uuid)
returns table (delivered_at timestamptz, read_at timestamptz)
language sql stable security definer
set search_path = ''
as $$
  select o.last_delivered_at, o.last_read_at
  from public.conversation_members o
  where o.conversation_id = p_conversation
    and o.user_id = public.direct_partner(p_conversation)
    and public.may_mark(p_conversation)
    and not public.is_channel(p_conversation);
$$;
revoke execute on function public.chat_marks(uuid) from public, anon;

-- Fellow members' rows (and so their marks) are visible in channels, and in
-- a one-to-one chat only while it is allowed. An ex-friend no longer sees
-- whether she has read anything.
drop policy "members: see fellow members" on public.conversation_members;
create policy "members: see own row, channel members, allowed partner"
  on public.conversation_members for select to authenticated
  using (user_id = auth.uid() or public.is_admin()
         or (public.is_member(conversation_id)
             and (public.is_channel(conversation_id)
                  or public.may_message(auth.uid(), user_id))));

-- Typing signals ------------------------------------------------------------------------
-- The app joins the private Realtime channel 'typing:<conversation id>' for
-- a one-to-one chat. Only its two members, while allowed to message each
-- other, can join, listen or send. Nothing sent there is stored.
create or replace function public.may_signal(p_topic text)
returns boolean
language plpgsql stable security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if p_topic is null
     or p_topic !~ '^typing:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
    return false;
  end if;
  v_id := substr(p_topic, 8)::uuid;
  return public.is_member(v_id) and not public.is_channel(v_id)
     and public.may_message(auth.uid(), public.direct_partner(v_id));
end;
$$;

create policy "typing: the two people in an allowed chat listen"
  on realtime.messages for select to authenticated
  using (realtime.messages.extension in ('broadcast', 'presence')
         and public.may_signal(realtime.topic()));
create policy "typing: the two people in an allowed chat send"
  on realtime.messages for insert to authenticated
  with check (realtime.messages.extension in ('broadcast', 'presence')
              and public.may_signal(realtime.topic()));

-- What the app lists ----------------------------------------------------------------------
-- As Sprint 6, plus whether the other person is family. A closed one-to-one
-- chat (blocked, unlinked, no longer friends) counts nothing as new.
drop function public.my_conversations();
create function public.my_conversations()
returns table (
  conversation_id uuid, kind text, title jsonb, topic text,
  other_id uuid, other_name text, is_family boolean,
  last_body text, last_at timestamptz, last_from_me boolean, last_removed boolean,
  unread int, can_post boolean
)
language sql stable security definer
set search_path = ''
as $$
  select c.id, c.kind::text, c.title, c.topic,
         o.user_id, op.full_name, o.user_id is not null and public.is_linked(auth.uid(), o.user_id),
         lm.body, lm.created_at, lm.sender_id = auth.uid(), lm.deleted_at is not null,
         case when c.kind = 'direct' and not public.can_post(c.id) then 0
         else (select count(*)::int from public.messages x
               where x.conversation_id = c.id and x.created_at > me.last_read_at
                 and x.sender_id is distinct from auth.uid() and x.deleted_at is null
                 and not public.i_blocked(x.sender_id)) end,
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

-- As Sprint 6, plus whether each person is an older person, the friendship
-- with each, and whether she can ask them to be friends (both older people,
-- no block, not herself).
drop function public.conversation_people(uuid);
create function public.conversation_people(p_conversation uuid)
returns table (user_id uuid, name text, is_moderator boolean, blocked boolean,
               is_senior boolean, friendship text, can_befriend boolean)
language sql stable security definer
set search_path = ''
as $$
  select m.user_id, p.full_name, m.is_moderator, public.i_blocked(m.user_id),
         p.role = 'senior',
         (select case when f.status = 'accepted' then 'friend'
                      when f.requester_id = auth.uid() then 'outgoing'
                      else 'incoming' end
          from public.friendships f
          where f.status <> 'declined'
            and least(f.requester_id, f.addressee_id) = least(auth.uid(), m.user_id)
            and greatest(f.requester_id, f.addressee_id) = greatest(auth.uid(), m.user_id)),
         m.user_id <> auth.uid() and public.is_senior(auth.uid())
           and public.is_senior(m.user_id)
           and not public.is_blocked_between(auth.uid(), m.user_id)
  from public.conversation_members m
  join public.profiles p on p.id = m.user_id
  where m.conversation_id = p_conversation
    and (public.is_member(p_conversation) or public.is_admin());
$$;
revoke execute on function public.conversation_people(uuid) from public, anon;

-- Realtime: requests and answers refresh the Friends & Requests page.
alter publication supabase_realtime add table public.friendships;
