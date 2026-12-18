-- =============================================================================
-- Babushka! — Sprint 5.6: memory notes, and a higher per-minute AI limit
--
-- * memory_notes consent: a separate yes/no for keeping notes of what she talks
--   about. Off until she turns it on; turning it off deletes every note.
-- * memory_topics: what she often talks about (people, places, themes, other
--   phrases), with a score that halves every 30 days and grows by one for each
--   message that mentions it. Found by fixed rules in the `ai` Edge Function
--   (notes.ts), never by the AI.
-- * memory_events: life events she mentioned (marriage, moving house...), with
--   a year or age and one short quote of her own words.
-- * memory_note_blocks: a fingerprint (SHA-256) of each note she removed, so
--   it is not noted again; the words themselves are deleted.
--
-- Only she can read or remove her notes. Family and admins never see them.
-- Only the Edge Function (service role) writes them.
-- =============================================================================

alter type public.consent_type add value if not exists 'memory_notes';

-- A memory interview is a quick back-and-forth: 6 a minute was easy to reach.
create or replace function public.ai_limits()
returns jsonb
language sql immutable
set search_path = ''
as $$ select jsonb_build_object('per_minute', 10, 'per_day', 60) $$;

-- -------------------------------------------------------------------- topics --
create table public.memory_topics (
  id         bigint generated always as identity primary key,
  senior_id  uuid not null references public.profiles (id) on delete cascade,
  note_key   text not null check (char_length(note_key) between 3 and 120),
  kind       text not null check (kind in ('person', 'place', 'theme', 'phrase')),
  label      text not null check (char_length(btrim(label)) between 1 and 80),
  -- Messages that mentioned it, and the score as it was at last_at.
  mentions   int not null default 1 check (mentions >= 1),
  score      real not null default 1 check (score > 0),
  first_at   timestamptz not null default now(),
  last_at    timestamptz not null default now(),
  unique (senior_id, note_key)
);
create index memory_topics_senior_idx on public.memory_topics (senior_id, last_at desc);

-- -------------------------------------------------------------------- events --
create table public.memory_events (
  id         bigint generated always as identity primary key,
  senior_id  uuid not null references public.profiles (id) on delete cascade,
  event_type text not null check (event_type in
               ('marriage', 'birth', 'moved', 'work', 'retired', 'school', 'loss', 'festival')),
  year       int check (year between 1900 and 2100),
  age        int check (age between 1 and 120),
  quote      text not null check (char_length(btrim(quote)) between 1 and 120),
  mentions   int not null default 1 check (mentions >= 1),
  first_at   timestamptz not null default now(),
  last_at    timestamptz not null default now()
);
-- One row per kind of event and year ("married in 1968" twice is one note).
create unique index memory_events_once
  on public.memory_events (senior_id, event_type, coalesce(year, 0));

-- -------------------------------------------------------------------- blocks --
create table public.memory_note_blocks (
  senior_id  uuid not null references public.profiles (id) on delete cascade,
  key_hash   text not null,
  created_at timestamptz not null default now(),
  primary key (senior_id, key_hash)
);

-- ------------------------------------------------------------------- helpers --
-- Has she said yes to memory notes (her latest answer)? Compared as text: the
-- new enum value cannot be used in the transaction that adds it.
create or replace function public.has_memory_notes_consent(p_user uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select coalesce((
    select granted from public.consents
     where user_id = p_user and consent_type::text = 'memory_notes'
     order by created_at desc, id desc
     limit 1), false);
$$;
revoke execute on function public.has_memory_notes_consent(uuid) from public, anon, authenticated;

create or replace function public.memory_note_hash(p_key text)
returns text
language sql immutable
set search_path = ''
as $$ select encode(extensions.digest(lower(p_key), 'sha256'), 'hex') $$;

-- Saying no deletes every note (and the fingerprints of removed ones).
create or replace function public.memory_notes_consent_changed()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if new.consent_type::text = 'memory_notes' and not new.granted then
    delete from public.memory_topics where senior_id = new.user_id;
    delete from public.memory_events where senior_id = new.user_id;
    delete from public.memory_note_blocks where senior_id = new.user_id;
  end if;
  return new;
end;
$$;
create trigger consents_memory_notes after insert on public.consents
  for each row execute function public.memory_notes_consent_changed();

-- ------------------------------------------------------- written by the function --
-- Adds one message's notes: p_topics = [{key, kind, label}], p_events =
-- [{type, year, age, quote}]. Skips everything without consent, and notes she
-- removed. Keeps at most 200 topics (the weakest go first).
create or replace function public.record_memory_notes(
  p_senior uuid, p_topics jsonb, p_events jsonb
)
returns int
language plpgsql security definer
set search_path = ''
as $$
declare
  v_t     jsonb;
  v_count int := 0;
begin
  if not public.has_memory_notes_consent(p_senior) then
    return 0;
  end if;

  for v_t in select * from jsonb_array_elements(coalesce(p_topics, '[]'::jsonb)) loop
    continue when exists (select 1 from public.memory_note_blocks
                           where senior_id = p_senior
                             and key_hash = public.memory_note_hash(v_t->>'key'));
    insert into public.memory_topics as m (senior_id, note_key, kind, label)
    values (p_senior, lower(v_t->>'key'), v_t->>'kind', left(btrim(v_t->>'label'), 80))
    on conflict (senior_id, note_key) do update
       set mentions = m.mentions + 1,
           -- Halve the old score for every 30 days since, then add this mention.
           score = m.score * power(0.5, extract(epoch from now() - m.last_at) / 2592000.0) + 1,
           last_at = now();
    v_count := v_count + 1;
  end loop;

  for v_t in select * from jsonb_array_elements(coalesce(p_events, '[]'::jsonb)) loop
    continue when exists (select 1 from public.memory_note_blocks
                           where senior_id = p_senior
                             and key_hash = public.memory_note_hash(
                               'event:' || (v_t->>'type') || ':' || coalesce(v_t->>'year', '')));
    insert into public.memory_events as e (senior_id, event_type, year, age, quote)
    values (p_senior, v_t->>'type', (v_t->>'year')::int, (v_t->>'age')::int,
            left(btrim(v_t->>'quote'), 120))
    on conflict (senior_id, event_type, coalesce(year, 0)) do update
       set mentions = e.mentions + 1,
           age = coalesce(e.age, excluded.age),
           last_at = now();
    v_count := v_count + 1;
  end loop;

  delete from public.memory_topics
   where senior_id = p_senior
     and id in (select id from public.memory_topics where senior_id = p_senior
                 order by score * power(0.5, extract(epoch from now() - last_at) / 2592000.0) desc
                 offset 200);
  return v_count;
end;
$$;
revoke execute on function public.record_memory_notes(uuid, jsonb, jsonb)
  from public, anon, authenticated;

-- ------------------------------------------------------------ used by the app --
-- She removes one note: the row is deleted and only a fingerprint is kept so
-- it is not noted again.
create or replace function public.remove_memory_note(p_kind text, p_id bigint)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_key text;
begin
  if p_kind = 'topic' then
    delete from public.memory_topics
     where id = p_id and senior_id = auth.uid()
    returning note_key into v_key;
  elsif p_kind = 'event' then
    delete from public.memory_events
     where id = p_id and senior_id = auth.uid()
    returning 'event:' || event_type || ':' || coalesce(year::text, '') into v_key;
  else
    raise exception 'Unknown note kind' using errcode = '22023';
  end if;
  if v_key is null then
    raise exception 'Note not found' using errcode = 'P0002';
  end if;
  insert into public.memory_note_blocks (senior_id, key_hash)
  values (auth.uid(), public.memory_note_hash(v_key))
  on conflict do nothing;
end;
$$;
revoke execute on function public.remove_memory_note(text, bigint) from public, anon;
grant execute on function public.remove_memory_note(text, bigint) to authenticated;

-- ----------------------------------------------------------------------- RLS --
alter table public.memory_topics enable row level security;
alter table public.memory_events enable row level security;
alter table public.memory_note_blocks enable row level security;

-- She reads her own notes. Writing goes through the functions above only.
create policy "memory topics: own read"
  on public.memory_topics for select to authenticated
  using (senior_id = auth.uid());
create policy "memory events: own read"
  on public.memory_events for select to authenticated
  using (senior_id = auth.uid());
-- memory_note_blocks: no policies (fingerprints are never read by the app).

grant select on public.memory_topics, public.memory_events to authenticated;
revoke insert, update, delete on public.memory_topics, public.memory_events from authenticated, anon;
revoke all on public.memory_note_blocks from authenticated, anon;

-- Realtime: the memory book updates when a note arrives.
alter publication supabase_realtime add table public.memory_topics, public.memory_events;
