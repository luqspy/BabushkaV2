# Sprint 5.6 — Reliable AI friend and memory notes (report)

**Date:** 15 December 2026  **Status:** Built and tested. Speech still needs a check on a real Android phone (below).
**Owner:** Luqmaan  **Plan:** [`SPRINT_5_6_PLAN.md`](SPRINT_5_6_PLAN.md)

Testing Sprint 5.5 turned up two faults (the AI friend often "not answering", and Speak not working) and two ideas (present the memory book as a way to recall life stories, and keep notes of what she talks about). The memory book is an **extension of the proposal's "AI-Powered Emotional Chatbot"**, not promised scope.

## What was wrong

I tested on 15 Dec by sending real requests through the local Edge Function as the demo senior.

| Fault | Cause | Fix |
|-------|-------|-----|
| "The AI is not answering" | Gemini's free tier sometimes answers `503 UNAVAILABLE` ("high demand"). 1 of the 6 requests that reached Gemini failed this way, and the function gave up at once. | Retries, then a fallback model (deliverable 1). In the next live test a 503 happened and the retry recovered it: she got her reply in 3.3 s. |
| Same message, wrong cause | With no AI consent on record, the server answers `no_consent`; the app showed it as "not answering". | Its own message, and the memory book now re-checks consent so the AI notice is shown (deliverable 2). |
| "Please wait 1 minute" during a memory interview | 6 AI requests a minute is easy to reach in a quick back-and-forth. | 10 a minute; 60 a day is unchanged. |
| Speak: "Your phone cannot turn speech in this language into words" | (a) Before listening, the app looked for her language in the phone's list of speech languages. Many phones (Android 13 and later, emulators, desktops) give an empty or partial list, so it gave up. (b) The language id was lower-cased (`ms_my`) before being passed to the phone. | Deliverable 3. |

## Deliverables

| # | Deliverable | Where |
|---|-------------|-------|
| 1 | **Gemini retries.** When Gemini answers 408, 429 or 5xx, cannot be reached, or sends a reply the function cannot read, it tries the main model 3 times (waiting 1 s, then 3 s), then the fallback model once.<br>• Everything, retries included, stops after 40 s. Each try has its own 20 s limit.<br>• A reply blocked by the safety filter is not retried, because it would be blocked again.<br>• Retries do not use up more of her quota: one request is still counted once.<br>• The log records the status and which try it was, never her words. | `index.ts` `askGemini()`, `logic.ts` `geminiAttempts()` |
| 2 | **Consent message.** `no_consent` now says "Please read and agree to the AI notice first". The memory book re-checks consent, so the notice appears again (the AI friend already did this). | `ai_shared.dart` `recheckAiConsent()` |
| 3 | **Speak fixed.**<br>• The language id is passed exactly as the phone wrote it (`ms-MY` or `ms_MY`).<br>• If the phone's list lacks her language, it listens anyway: first with the usual id (`ms_MY`, `en_MY`), then in the phone's default language.<br>• If the phone reports the language unavailable while listening, it starts again in the default language instead of stopping.<br>• Only when the phone itself still cannot recognise speech does she see the "cannot" message, and typing always works. | `core/speech/listener.dart` |
| 4 | **New wording for the memory book**: "Gentle questions help you remember and keep the stories of your life. A small memory exercise you can do any day, and share with family if you wish."<br>• No claim that it treats or slows forgetfulness or dementia (see "Wording rules"). | `app_en.arb`, `app_ms.arb` |
| 5 | **Remember more about this.** On any saved story, the AI friend shows the story and asks new, open questions about details not in it yet.<br>• **Update my story** writes the story again, keeping everything already in it and adding only what she said. She can still change any words.<br>• **Keep the story as it was** leaves it unchanged.<br>• The function loads the story itself (by id, only her own), so the app cannot send someone else's. | `memory_book.dart`, `logic.ts` `memoryAskPrompt()` / `memoryWritePrompt()` |
| 6 | **Never a quiz.** **Skip this question** is offered under every question. The AI is told never to ask "do you remember", that there are no right or wrong answers, and to move on if she cannot recall. | `memory_book.dart`, `logic.ts` |
| 7 | **Memory notes: the algorithm (no AI).** Rules in TypeScript run on each message she sends to the AI friend or in a memory interview, after private numbers are masked. The steps are below. | `supabase/functions/ai/notes.ts` |
| 8 | **Memory notes: storage and privacy.**<br>• A separate consent, `memory_notes`, that is off until she turns it on. Turning it off deletes every note (a database trigger does this).<br>• `memory_topics`: key, kind, her label, mentions, score.<br>• `memory_events`: type, year, age, and one quote of her own words (at most 120 characters). One row per event type and year.<br>• `record_memory_notes()` is callable only by the Edge Function. It skips everything without consent and keeps at most 200 topics.<br>• `remove_memory_note()` deletes a note and keeps only a SHA-256 fingerprint of it, so it is not noted again.<br>• Only she can read her notes: no family, no admins. | `20261215000012_memory_notes.sql` |
| 9 | **Memory notes: screens.** In **My memory book**, after her stories:<br>• **Things you often talk about**: subjects mentioned in at least 2 separate messages, strongest first, at most 10. Themes are translated; people and places are in her own words. Each shows "Talked about 5 times".<br>• **Life events you mentioned**: in order of year, with "In 1968 · At age 19" and "You said: …".<br>• Each note has **Tell this story**, which starts an interview on that subject without the topic list, and **Remove**, which asks first.<br>• A line explains that the notes come from simple word rules, not the AI, so some may be wrong.<br>• **Turn on / Turn off memory notes**. Turning off asks first. | `memory_notes.dart` |
| 10 | English and Bahasa Melayu for every new string: 44 new strings, 2 changed. | `app/lib/l10n/` |

## The memory-notes algorithm

For each message she sends:

1. **Words and roots.** Text is split into sentences and words. Malay prefixes (`meng-`, `meny-`, `mem-`, `men-`, `ber-`, `ter-`, `di-`, `ke-`, `pe-`, `per-`, `se-`, with the meN- letter changes) and suffixes (`-kan`, `-an`, `-i`, `-nya`, `-lah`, `-kah`), plus English `-s`, `-es`, `-ed` and `-ing`, are removed. A root is kept **only if it is a word the lists know**, so *memasak* → *masak* and *perkahwinan* → *kahwin*, while an unknown word is left alone rather than mangled.
2. **Candidate phrases (RAKE).** Stop words in Malay and English split each sentence into phrases of 1–3 words. Each word scores degree ÷ frequency, and each phrase scores the sum of its words (Rose et al., 2010).
3. **Kinds**, sorted with word lists:
   - **Person:** about 50 family and relationship words in Malay and English, plus a capitalised name after one ("cucu saya **Aiman**" → "Aiman (cucu)").
   - **Place:** Malaysia's 16 states and federal territories, plus about 40 towns and places, and "di / ke / dari / in / to / from" + a capitalised name.
   - **Theme:** 10 themes (cooking, faith, work, school, festivals, health, gardening, travel, family, music), each with its own words.
   - **Other phrases:** kept only with a RAKE score of at least 4.
   - At most 6 topics per message.
4. **Life events** with word patterns per sentence: marriage, birth, moving home, work, retiring, school, losing someone, and festivals. A year (1930 up to the current year) or an age (3–110) is attached only from the same sentence.
5. **Across messages** (in the database): a topic's score **halves every 30 days** and grows by 1 for each message that mentions it, so recent subjects rank first. A topic is shown once it has come up in **2 separate messages**, so one passing mention is never listed.

**Change from the plan:** the plan proposed TF-IDF to rank topics. TF-IDF lowers the weight of words that appear in many documents, and here every document is one of her own messages. It would therefore push down exactly the subjects she talks about most, which is the opposite of what this list is for. Topics are instead ranked by how many separate messages mention them, with recent ones weighted more; stop words and the RAKE threshold keep everyday words out.

**Known limits.** Rules catch clear words and phrases. They miss indirect ways of saying things ("the year we lost the farm"), words outside the lists, and most spelling mistakes. A capitalised word after "di" is taken as a place even when it is not one. This is why every note can be removed.

### Accuracy on a labelled test set

40 sentences (Malay, English and mixed), written for testing and labelled by hand with 34 life events. They are not taken from any real person and are never shown in the app. They live in `supabase/functions/ai/notes.test.ts`.

| Measure | Result |
|---------|--------|
| Events found (recall) | 33 of 34 = **97.1%** |
| Events found that were correct (precision) | 33 of 34 = **97.1%** |

The miss: "kahwin dengan **arwah** suami" was labelled as also mentioning a loss ("arwah" means "the late"), which the loss pattern does not cover. The extra: "terus kerja di sawah" was noted as work, which the label had left out.

**These numbers describe this test set only.** It was written by the same person who wrote the rules, so real conversations will score lower. A fair evaluation needs real, consented conversations, and that needs ethics approval.

## Wording rules for the report

- **Allowed:** "helps older people recall and keep their life stories", "a daily memory exercise", "brings back memories to share with family".
- **Not allowed:** "treats", "improves" or "slows" forgetfulness, amnesia or dementia. For people with dementia, the Cochrane review found only small, inconsistent effects on cognition (Woods et al., 2018; see [`REMINISCENCE_EVIDENCE.md`](../research/REMINISCENCE_EVIDENCE.md)).
- **The memory book is not therapy and has not been tested.**

## Tests

| Suite | Before | After | New |
|-------|--------|-------|-----|
| Flutter (`flutter test`) | 250 | **263** | speech language ids; consent message; note ranking and fading; notes off → on; notes shown in her words; notes added while she chats appear when she returns; Tell this story; Remove; turning off deletes; Skip; Remember more (update and keep). The 5.5 overflow and accessibility runs now also cover a story from a note, Remember more and its review, with notes on. |
| Database (`npx supabase test db`) | 161 | **181** | `memory_notes_test.sql` (20): limits, consent, counting, fading, RLS (she reads, family cannot, nobody writes directly), remove and fingerprint, turning off deletes all. `ai_test.sql` updated for 10 a minute. |
| Function logic (`node --test`) | 13 | **26** | retry order and statuses (2); `notes.test.ts` (11): roots, RAKE, topics, events, years and ages, fading, labelled set. |

`flutter analyze`: no issues. `deno check` on `index.ts`: no errors. CI now runs `notes.test.ts` too.

**Checked in the real app (web build, local backend, 15 Dec):** I signed in as the demo senior, turned on memory notes and sent two messages to the AI friend. The memory book then showed Muar and Family ("Talked about 2 times") and the life events, for example "Getting married · In 1968" with her quote. **Tell this story** opened "My wedding" without the topic list, the first question used 1968, and **Skip this question** was shown. This check found one bug, now fixed and tested: the notes list was cached, so notes added while she was chatting did not appear until the app restarted. It now reloads each time the memory book opens.

**Also fixed:** an older test (`ai_test.dart`, "the chat is kept…") only passed on 14 Dec 2026, because the chat shows a date for messages from another day. It now accepts both forms.

**Local data:** the live tests on 15 Dec added rows for the demo senior (consents, 9 AI requests, 8 chat exchanges, a nudge and notes). They were deleted afterwards, because the database tests expect the seed data.

## Still to check

- **Speak on a real Android phone**, in English and Malay: record the phone model, Android version and result here. Malay recognition on Android comes from the Google app (Settings → Google → Voice → Languages).
- **Fallback model:** `gemini-3.1-flash-lite` (set `GEMINI_FALLBACK_MODEL`, or set it to empty to turn the fallback off). `gemini-2.5-flash-lite`, suggested in the plan, returned 404 for this key, so it was not used.

## Decisions taken (the plan's defaults, approved 15 Dec)

- Dates: one week, 4–10 Mar 2027; Sprints 6–8 move back a week.
- Daily AI limit stays 60; the per-minute limit is 10.
- Life events keep one short quote of her words.
- No AI-written topic labels: notes come from the rules only.
