# Sprint 5.5 — AI friend extensions (report)

**Date:** 14 December 2026  **Status:** Built and tested; one documentation task open (below)
**Owner:** Luqmaan  **Plan:** [`SPRINT_5_5_PLAN.md`](SPRINT_5_5_PLAN.md)

The team chose these three features on 14 Dec 2026 to make the AI friend the project's
innovative part. The proposal promises an "AI-Powered Emotional Chatbot" to "combat
loneliness", so they are **extensions of that feature**, not promised scope. The idea that
joins them: **an AI friend that leads seniors back to their family instead of replacing
them.**

## Deliverables

| # | Deliverable | Where |
|---|-------------|-------|
| 1 | **Talk or type.** **Speak** sits between the message box and **Send**, in the AI friend and the memory book.<br>• Tap to start and tap **Stop listening** to end; there is no press-and-hold.<br>• The words appear in the box after anything already typed, and nothing is sent until she taps **Send**.<br>• It listens in the app language: Malaysian English or Malay. It waits 6 seconds through a pause, because older people often stop to think.<br>• When the microphone is refused, the language is missing, nothing is heard or anything fails, a plain message says so and typing still works. | `core/speech/listener.dart`, `speak_button.dart` |
| 2 | **Replies read aloud by themselves.** In Settings, **AI friend replies**: "Show the reply" or "Read it aloud too". This lets a whole conversation be spoken. | `settings_controller.dart`, `settings_screen.dart` |
| 3 | **Memory book (reminiscence).** Reached from the home screen ("My memory book") and from the AI friend.<br>• She picks a topic: growing up, school days, wedding, working life, festivals, food and recipes, or something else.<br>• The AI friend asks **one gentle question at a time** about details: who was there, what it looked or tasted like, how it felt. It does not push on sad memories.<br>• **Make this into a story** writes 80–250 words in the first person, **in her words, adding nothing she did not say**.<br>• She reads or listens to it, can change any words, then chooses **Save to my memory book** or **Throw away**. Leaving mid-story asks first.<br>• The conversation stays on the phone; only stories she saves are stored. | `memory_book.dart`, Edge Function `memory` mode |
| 4 | **Sharing, story by story.** Every story is private until she ticks who may read it, and only linked family can be chosen.<br>• She can change the choice, change the words or delete a story at any time.<br>• Unlinking someone removes their shares.<br>• With nobody linked, she is told the story stays private and offered her family code. | `memory_story_shares` |
| 5 | **Family side.**<br>• On the caregiver's home screen: "Mak Siti shared a story with you".<br>• A **Stories Mak Siti shared** card on her page, with new ones marked.<br>• The story itself, with read aloud and **Send Mak Siti a heart**. She sees "Aminah sent you a heart for this story."<br>• Replying in words comes with Family chat (Sprint 6). | `shared_stories.dart`, `memory_story_hearts` |
| 6 | **Nudges toward people.** When she says she misses someone or feels lonely, the reply can come with **Would you like to call Aminah?**, a **Call Aminah** button and **Not now**.<br>• Only linked family are suggested: the one she named, or else the first. The AI only reports the name she mentioned; family names are never sent to it.<br>• At most once a day (Malaysia time), and never during a crisis.<br>• Without a phone number, she is told so. With nobody linked, the card offers her family code.<br>• The AI never contacts anyone for her. | `nudge_card.dart`, `take_nudge()` |
| 7 | **Database.**<br>• `memory_stories`: only she reads and changes them; admins are not given access.<br>• `memory_story_shares`: the foreign key to the link means she can only share with linked family.<br>• `memory_story_hearts` and `mark_story_seen()`.<br>• `ai_nudges`, written only by the function.<br>• `ai_mode` gains `memory`, so it counts towards the same quota (6 a minute, 60 a day). | `20261214000011_memory_book.sql` |
| 8 | **Guardrails carried over.** Crisis words in memory answers give the fixed Befrienders and 999 reply and alert caregivers. IC and card numbers are hidden. The consent notice gates the memory book too. | `index.ts` |
| 9 | English and Bahasa Melayu for every new string (78 strings). | `app/lib/l10n/` |

## Decisions for review

- **Speech uses the phone's own recognition** (free). On many Android phones that is Google's service. Sending audio to Gemini was the alternative, but it would send more to Google. On iOS and Android the system shows its own permission notice. The screen says "Your phone turns what you say into words in the box".
- **Stories are invisible to admins.** They are private life stories, not safety data. Moderation stays on the companion's flagged messages.
- **The interview is not saved.** If she leaves, it is gone, so the app asks first. This keeps stored data to what she chose to keep.
- **The lesson helper does not get Speak** (left out, as planned). It is one line to add.

## Reminiscence evidence

**S5.5-T08.** Nine peer-reviewed studies were checked against their PubMed or Crossref records and are summarised in [`docs/research/REMINISCENCE_EVIDENCE.md`](../research/REMINISCENCE_EVIDENCE.md), with suggested wording for the final report.

- Meta-analyses report small-to-moderate gains in well-being, life satisfaction and depressive symptoms, and less loneliness, in older adults (Pinquart & Forstmeier, 2012; Bohlmeijer et al., 2007; Xu et al., 2023; Yang et al., 2025). Long-term effects on depression are uncertain (Lin et al., 2024).
- A Malaysian study found culturally relevant reminiscence acceptable across religions and ethnicities (Syed Elias et al., 2019).
- **Babushka's memory book is not therapy.** The studies tested facilitated programmes, often in groups; the app is self-guided, has not been evaluated and claims no health benefit. Group and professionally led formats did better (Yang et al., 2025), which is why stories can be shared with family.

## Verification

| Check | Result |
|-------|--------|
| `flutter analyze`, `dart format` | No issues |
| `flutter test` | **250 / 250** (25 new, `memory_test.dart`), covering:<br>• **Speech:** spoken words fill the box after typed ones and are not sent until Send; Malay; all four problems explained with typing still working.<br>• **Read aloud:** only when chosen in Settings.<br>• **Nudges:** call, Not now, no phone, nobody linked.<br>• **Memory book:** from home and the AI friend; the whole flow from topic to share; too short; a failed answer put back; crisis words; leaving and throwing away; editing, unsharing, deleting; private with nobody linked.<br>• **Family:** banner, reading marks it seen, heart; unshared stories never shown.<br>• **Layout:** no overflow at 360 px Extra large in EN and MS; tap-target, label and contrast checks in normal and high contrast.<br>The run also caught a real bug: leaving the screen while listening crashed. It is fixed. |
| `supabase test db` | **161 / 161** (22 new, `memory_test.sql`), covering:<br>• Only she writes and changes her stories.<br>• Topics and titles are checked.<br>• No sharing with someone not linked.<br>• Family and admins see nothing until she shares.<br>• Family can read but not change a story.<br>• Seen marks; hearts from shared family only.<br>• A stranger sees nothing.<br>• Unlinking removes shares.<br>• One nudge a day. |
| `node --test …/logic.test.ts` | **13 / 13** (3 new): story and question readers; nudges only ever pick linked people. |
| Real Gemini (`gemini-3.5-flash-lite`, through the local function) | • **Nudges:** "I miss Aminah. She has not visited for weeks." brought a nudge to call Aminah. A second lonely message the same day did not.<br>• **Malay memory chat:** one question at a time, in Malaysian Malay. The first try greeted with "Selamat pagi" whatever the time, so the prompt was fixed.<br>• **Story:** it kept her own sentences and added nothing.<br>• **Too short:** one-word answers were refused with "tell a little more". |
| Real stack in the browser (web build, local Supabase, real Gemini, 390 px) | • **As Mak Siti:** chose *Growing up*, answered two of the AI's questions about her kampung house, and got "My Childhood Home in Kampung Pulai", faithful to her words. She saved it and ticked Aminah.<br>• **As Aminah:** "Mak Siti shared a story with you" was on home. She opened it (marked seen) and sent a heart (stored).<br>• Trial data deleted afterwards. |

## Not checked / notes

- **Not tried on a phone.** Speech recognition only runs on a device or in a browser with a microphone. It is tested with a stand-in (`FakeListener`). Malay recognition depends on the phone.
- No read-aloud voice in the test browser, so read aloud was checked in the widget tests only.
- **Messages** to family from a nudge come after Sprint 6.
