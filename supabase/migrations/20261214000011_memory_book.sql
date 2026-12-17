-- =============================================================================
-- Babushka! — Sprint 5.5: memory book and nudges toward family
--
-- * memory_stories: life stories the senior saved after a guided conversation
--   with the AI friend (reminiscence). Private to her unless she shares one.
-- * memory_story_shares: which linked family member may read which story,
--   chosen story by story. Removing the link removes the shares.
-- * memory_story_hearts: a family member's "heart" on a story shared with them.
-- * ai_nudges: at most one "Would you like to call …?" card a day per senior.
--
-- The interview itself is not stored: only the story she chooses to keep.
-- =============================================================================

-- The memory conversation and story writing go through the `ai` Edge Function
-- and count towards the same quota. (Not used elsewhere in this file: a new
-- enum value cannot be used in the transaction that adds it.)
alter type public.ai_mode add value if not exists 'memory';

-- ------------------------------------------------------------------- stories --
create table public.memory_stories (
  id         uuid primary key default gen_random_uuid(),
  senior_id  uuid not null references public.profiles (id) on delete cascade,
  topic      text not null check (topic in
               ('childhood', 'school', 'wedding', 'work', 'festivals', 'food', 'other')),
  title      text not null check (char_length(btrim(title)) between 1 and 120),
  body       text not null check (char_length(btrim(body)) between 1 and 6000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index memory_stories_senior_idx on public.memory_stories (senior_id, created_at desc);
create trigger memory_stories_updated_at before update on public.memory_stories
  for each row execute function public.set_updated_at();

-- -------------------------------------------------------------------- shares --
create table public.memory_story_shares (
  story_id     uuid not null references public.memory_stories (id) on delete cascade,
  senior_id    uuid not null,
  caregiver_id uuid not null,
  shared_at    timestamptz not null default now(),
  -- When the family member first opened it ("shared a new story" until then).
  seen_at      timestamptz,
  primary key (story_id, caregiver_id),
  -- Only someone linked to her; unlinking removes every share.
  foreign key (senior_id, caregiver_id)
    references public.senior_caregivers (senior_id, caregiver_id) on delete cascade
);
create index memory_story_shares_caregiver_idx
  on public.memory_story_shares (caregiver_id, shared_at desc);

-- A share must name the story's own senior.
create or replace function public.memory_share_matches_story()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if not exists (select 1 from public.memory_stories
                  where id = new.story_id and senior_id = new.senior_id) then
    raise exception 'Story belongs to someone else' using errcode = '23514';
  end if;
  return new;
end;
$$;
create trigger memory_story_shares_match before insert or update on public.memory_story_shares
  for each row execute function public.memory_share_matches_story();

-- -------------------------------------------------------------------- hearts --
create table public.memory_story_hearts (
  story_id     uuid not null references public.memory_stories (id) on delete cascade,
  caregiver_id uuid not null references public.profiles (id) on delete cascade,
  created_at   timestamptz not null default now(),
  primary key (story_id, caregiver_id)
);

-- Is this story shared with the current user?
create or replace function public.is_story_shared_with_me(p_story uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (select 1 from public.memory_story_shares
                  where story_id = p_story and caregiver_id = auth.uid());
$$;

-- ----------------------------------------------------------------------- RLS --
alter table public.memory_stories enable row level security;
alter table public.memory_story_shares enable row level security;
alter table public.memory_story_hearts enable row level security;

-- Stories: the senior does everything with her own; family read what she shared.
-- Admins are not given access: these are private life stories.
create policy "memory stories: own"
  on public.memory_stories for all to authenticated
  using (senior_id = auth.uid())
  with check (senior_id = auth.uid());
create policy "memory stories: shared with me"
  on public.memory_stories for select to authenticated
  using (public.is_story_shared_with_me(id));

-- Shares: the senior chooses; the family member sees their own.
create policy "memory shares: senior manages"
  on public.memory_story_shares for all to authenticated
  using (senior_id = auth.uid())
  with check (senior_id = auth.uid());
create policy "memory shares: family sees own"
  on public.memory_story_shares for select to authenticated
  using (caregiver_id = auth.uid());

-- Hearts: a family member hearts stories shared with them; the senior sees them.
create policy "memory hearts: family adds own on shared stories"
  on public.memory_story_hearts for insert to authenticated
  with check (caregiver_id = auth.uid() and public.is_story_shared_with_me(story_id));
create policy "memory hearts: family removes own"
  on public.memory_story_hearts for delete to authenticated
  using (caregiver_id = auth.uid());
create policy "memory hearts: family and senior read"
  on public.memory_story_hearts for select to authenticated
  using (caregiver_id = auth.uid()
         or exists (select 1 from public.memory_stories s
                     where s.id = story_id and s.senior_id = auth.uid()));

-- A family member opened a story shared with them.
create or replace function public.mark_story_seen(p_story uuid)
returns void
language sql security definer
set search_path = ''
as $$
  update public.memory_story_shares set seen_at = now()
   where story_id = p_story and caregiver_id = auth.uid() and seen_at is null;
$$;
revoke execute on function public.mark_story_seen(uuid) from public, anon;
grant execute on function public.mark_story_seen(uuid) to authenticated;

-- -------------------------------------------------------------------- nudges --
create table public.ai_nudges (
  senior_id    uuid not null references public.profiles (id) on delete cascade,
  -- The day in Malaysia, so "once a day" follows her clock.
  day          date not null,
  caregiver_id uuid references public.profiles (id) on delete set null,
  created_at   timestamptz not null default now(),
  primary key (senior_id, day)
);
alter table public.ai_nudges enable row level security;
create policy "ai nudges: own"
  on public.ai_nudges for select to authenticated
  using (senior_id = auth.uid());
-- Written only by take_nudge(), from the Edge Function.

-- Records today's nudge; false when she already had one today.
create or replace function public.take_nudge(p_senior uuid, p_caregiver uuid)
returns boolean
language plpgsql security definer
set search_path = ''
as $$
declare
  v_rows int;
begin
  insert into public.ai_nudges (senior_id, day, caregiver_id)
  values (p_senior, (now() at time zone 'Asia/Kuala_Lumpur')::date, p_caregiver)
  on conflict do nothing;
  get diagnostics v_rows = row_count;
  return v_rows = 1;
end;
$$;
revoke execute on function public.take_nudge(uuid, uuid) from public, anon, authenticated;

-- ------------------------------------------------------------------ realtime --
alter publication supabase_realtime add table public.memory_story_shares;
alter publication supabase_realtime add table public.memory_story_hearts;
