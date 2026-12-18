# Sprint 5.6 — Reliable AI friend and memory notes (plan)

**Status:** Approved and built 15 Dec 2026 (see [`SPRINT_5_6.md`](SPRINT_5_6.md))
**Placed:** after Sprint 5.5 and before Sprint 6. Proposed dates are 4 – 10 Mar 2027 (one week), with Sprints 6–8 moving back another week. To be confirmed.
**Owner:** Luqmaan
**Builds on:** Sprint 5.5 (talk or type, memory book, nudges)

## Why this sprint

Testing Sprint 5.5 turned up two faults and two ideas:

1. The AI friend often says **"The AI is not answering right now"**.
2. **Speak** (speech to text) says it cannot work.
3. The memory book's questions are good at helping people recall events. It can be presented as a way to **recall and keep life stories**.
4. The app could notice what she talks about (life events, people, places, favourite subjects) and list it in the memory book. This uses a **rule-based algorithm, not the AI**.

## Link to the proposal

The proposal promises an "AI-Powered Emotional Chatbot" to "provide emotional support and combat loneliness". Items 3 and 4 extend the Sprint 5.5 memory book, which is itself an **extension of that feature**, not promised scope. Items 1 and 2 are fixes.

## 1. Fix: "The AI is not answering"

**What testing showed (15 Dec).** I sent 15 real requests through the local function as the demo senior.

| Cause | Seen | What she sees now |
|-------|------|-------------------|
| Gemini returned `503 UNAVAILABLE` ("high demand") | 1 of the 6 requests that reached Gemini | "The AI is not answering" |
| No AI consent on record: the server refuses with `no_consent` | 10 of 10 before consent was given | "The AI is not answering" (wrong message) |
| Our own limit of 6 requests a minute | after 6 quick messages | "Please wait 1 minute" (correct message, but easy to hit) |

Eight short requests sent straight to Gemini all succeeded in 0.5–1.2 s, so the 503s are short spikes.

**Changes**
- **Retry Gemini:** when Gemini returns 503, 429 or 500, or does not answer in time, try again up to **2 times**, waiting about 1 s and then 3 s. A retry does not use up another request from her limit.
- **Fallback model:** if every retry fails, ask a second model once (set by `GEMINI_FALLBACK_MODEL`; `gemini-3.1-flash-lite`, because `gemini-2.5-flash-lite` returned 404 for this key). Both models are listed in the setup guide.
- **Overall time limit:** the whole attempt, retries included, stops after 40 s. Then she sees the normal "try again in a few minutes" message.
- **Wrong consent message:** when the server says `no_consent`, the app shows the AI notice again so she can agree. It no longer says "not answering".
- **Limits:** raise the per-minute limit from **6 to 10**, because a memory interview is a quick back-and-forth. Keep 60 a day unless the team decides otherwise (see Decisions).
- **Logging:** each failure is logged with the Gemini status and which attempt it was (never her text), so the cause can be found next time.

## 2. Fix: Speak (speech to text)

**What the code shows.** I found two bugs in `app/lib/core/speech/listener.dart`:

- **We give up too early.** Before listening, we look for Malay or English in the phone's list of speech languages. Many Android phones (especially Android 13 and later), all emulators, and desktop builds return that list **empty or incomplete**. We then show "Your phone cannot turn speech in this language into words" even when the phone could recognise it.
- **We send the language in the wrong form.** The id is changed to lowercase (`ms_my`) and that changed id is passed to the phone, which expects `ms_MY` or `ms-MY`. Some phones reject it.

**Changes**
- Pass the language id exactly as the phone gave it.
- If her language is missing from the list, **listen anyway**: first with the preferred id (`ms_MY`, `en_MY`), then with the phone's default language. Only show "cannot" if the phone itself reports an error.
- When the phone reports that the language is unavailable, explain in plain words how to add it. On Android, Malay speech comes from the Google app: Settings → Google → Voice → Languages.
- **Verify on a real Android phone.** Record which phone and Android version were used in the sprint report, along with any message that still appears.

## 3. Pitch: "Remember your life, one story at a time"

The memory book stays as it is. Its **wording and one new feature** change.

**Wording**
- The new description says what it does without medical claims: *"Gentle questions help you remember and keep the stories of your life. A small memory exercise you can do any day, and share with family if you wish."*
- **Allowed in the report:** "helps older people recall and keep life stories", "a daily memory exercise", "brings back memories to share with family". These rest on the reminiscence evidence in `docs/research/REMINISCENCE_EVIDENCE.md`.
- **Not allowed:** "treats", "improves" or "slows" forgetfulness, amnesia or dementia. The Cochrane review (Woods et al. 2018) found only small, inconsistent effects for people with dementia. The app has not been tested. The "not therapy" note stays.

**New: Remember together**
- On any saved story: **Remember more about this.** The friend reads the story back, or shows it, and asks **one or two new open questions** about it ("Who else was at the wedding?").
- She can add what she remembers to the story, or leave it unchanged.
- **Never a quiz.** No "Do you remember…?", no right or wrong answers, and **Skip this question** is always shown. Being tested and getting it wrong can upset someone with memory loss.
- The Sprint 5 crisis checks still apply to everything she says.

## 4. Memory notes: what she often talks about

The app keeps notes of what she brings up in the AI friend and the memory interviews. They appear in the memory book as **Things you often talk about** and **Life events you mentioned**. Each one can start a new story.

### The algorithm (no AI)

It runs in the Edge Function after each message she sends. It is pure TypeScript with no network calls, and the same input always gives the same result. It reads her text **after private numbers are masked**.

1. **Clean the text:** split it into words; remove common words using Malay and English stop-word lists. For Malay, cut words down to their root by stripping common affixes. Prefixes: `me-`, `mem-`, `men-`, `meng-`, `meny-`, `ber-`, `di-`, `ter-`, `ke-`, `pe-`. Suffixes: `-kan`, `-an`, `-i`, `-nya`, `-lah`, `-kah`. A root is accepted only if it is in a dictionary of known roots, so *memasak* becomes *masak*. English uses a light stemmer.
2. **Find phrases (RAKE):** stop words split the text into candidate phrases. Each word scores (degree ÷ frequency), and each phrase scores the sum of its words' scores. Phrases longer than 3 words are dropped.
3. **Rank across her chats:** a phrase ranks high when she says it in many separate messages. A fixed list of everyday words keeps "makan" or "today" from winning. (The plan first said TF-IDF; it was dropped while building, because over her own messages it would push down exactly what she talks about most. See the report.)
4. **Sort each phrase into a kind using word lists:**
   - **Person:** family words in Malay and English (*cucu, anak, suami, isteri, arwah, mak, ayah, abang, kakak, adik, grandson, wife…*), plus a capitalised name next to them ("cucu saya **Aiman**").
   - **Place:** a list of Malaysian states and federal territories (16) and major towns, plus "di / ke / dari + capitalised word".
   - **Theme:** cooking, faith, work, school, festivals, health, gardening, travel. Each theme has its own word list.
5. **Detect life events with patterns:** marriage (*kahwin, nikah, married*), births (*lahir, born*), moving house (*pindah, moved*), first job and work (*kerja, kilang, started working*), retirement (*pencen, retired*), studying (*sekolah, school*), the death of someone close (*arwah, meninggal, passed away*), and festivals. A year from 1930 to now or an age ("masa umur 20") is attached when it appears in the same sentence.
6. **Score and keep:** each topic's score is a sum of mentions, with recent ones counting more (a mention from 30 days ago counts half). The 10 strongest topics are shown, and a topic must come from at least **2 separate messages** before it appears, so one passing mention is not listed.

**Optional AI touch, off by default:** the AI may suggest a nicer label for a topic (for example "Rendang for Hari Raya" instead of "masak rendang"). The list, the counts and the events always come from the algorithm.

**Known limits:** rules catch clear words and phrases. They miss indirect ways of saying things ("the year we lost the farm") and words outside the lists. The report must state this.

### What is stored

- `memory_topics`: senior, topic text, kind (person, place, theme), score, mention count, first and last mentioned.
- `memory_events`: senior, event type, year or age (if found), and **one short quote of her own words (at most 120 characters)** so she can see why it was noted.
- Her full messages are **not** copied anywhere new. The companion history already stored (last 20 messages) is unchanged.

### Privacy (PDPA)

- **A separate consent:** a new consent type `memory_notes` with its own switch: *"Let Babushka keep notes of what you talk about, to help you remember. Only you can see them."* It is off until she turns it on, and turning it off **deletes all notes**.
- **Only she sees the notes.** Family never see topics or events. They see a story only when she shares it (as in Sprint 5.5).
- **She can delete any single note** with a visible **Remove** button, not a swipe.
- RLS: only the senior can read and delete her notes; only the Edge Function can write them.

### Screens

- In **My memory book**: a **Things you often talk about** section (topic, kind icon and label, "talked about 5 times"), followed by **Life events you mentioned** (event, year if known, her quote).
- Each item has two buttons: **Tell this story** (starts an interview on that topic) and **Remove**.
- An empty state explains the feature and links to the switch.

## Tasks

| ID | Task | Depends on |
|----|------|------------|
| S5.6-T01 | Edge Function: Gemini retries with backoff, fallback model, 40 s overall limit, failure logging; retries do not use quota | S5.5-T02 |
| S5.6-T02 | App: `no_consent` shows the AI notice again; per-minute limit raised to 10 | S5.6-T01 |
| S5.6-T03 | Speech: exact language ids, listen anyway when the list lacks her language, clear help when unavailable; check on a real Android phone | S5.5-T03 |
| S5.6-T04 | Topic and event algorithm in TypeScript (cleaning, Malay root stripping, RAKE, kinds, event patterns, recency score), with unit tests | — |
| S5.6-T05 | Migration: `memory_notes` consent, `memory_topics`, `memory_events`, RLS, delete-all when consent is withdrawn | S5.5-T01 |
| S5.6-T06 | Edge Function: run the algorithm on companion and interview messages when she has consented | S5.6-T04; S5.6-T05 |
| S5.6-T07 | Memory book: new wording, **Remember together**, the notes sections with **Tell this story** and **Remove**, consent switch | S5.6-T05; S5.6-T06 |
| S5.6-T08 | Tests: algorithm accuracy on a labelled test set, database (RLS, delete), function, widget (overflow at Extra large in EN/MS) | S5.6-T01 to T07 |
| S5.6-T09 | Report: causes and fixes, how the algorithm works and its limits, accuracy results, the wording rules, privacy | S5.6-T08 |

## Measuring the algorithm

- **Test set:** about **40 sentences in Malay and English**, written for testing and clearly labelled as test data in `supabase/functions/ai/`. Each one is hand-labelled with the topics and events it contains. They are never shown in the app.
- The report gives **how many labelled events were found** (recall) and **how many found events were correct** (precision). Target: at least **80% of each** on the test set.
- These numbers describe the test set only and are reported as such.

## Decisions to confirm before starting

- **Dates:** one week, 4 – 10 Mar 2027, with Sprints 6–8 moved back a week (like Sprint 5.5).
- **Daily AI limit:** keep 60 requests a day, or raise it to 100. The Gemini free tier for the chosen model must allow the higher number for the whole demo.
- **Fallback model:** `gemini-3.1-flash-lite` (`gemini-2.5-flash-lite` returned 404 for this key).
- **Quote in events:** keep a short quote of her words (clearer for her) or store only the event type and year (stores less).
- **Optional AI labels for topics:** leave off (algorithm only) or allow.
