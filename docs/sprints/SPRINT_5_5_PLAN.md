# Sprint 5.5 — AI friend extensions (plan)

**Status:** Built 14 Dec 2026 (see [`SPRINT_5_5.md`](SPRINT_5_5.md))  **Placed:** between Sprint 5 (AI) and Sprint 6 (Messaging), 25 Feb – 3 Mar 2027 in the schedule
**Owner:** Luqmaan
**Why an extra sprint:** the team chose these three features (14 Dec 2026) to make the AI
friend the project's innovative part. They are kept out of Sprint 5, which is finished.

## Link to the proposal

The proposal promises an "AI-Powered Emotional Chatbot" to "provide emotional support and
combat loneliness" (Key features), and criticises competitors for lacking "a catered
emotional companion". It does not name voice input, reminiscence or nudges, so the
report must describe them as **extensions of that feature**, not as promised scope.

The idea that joins them: **an AI friend that leads seniors back to their family instead
of replacing them.**

## 1. Talk or type

- In the AI friend, a **Speak** button sits beside **Send**. Typing works exactly as it does now, and both options are always shown.
- **Tap to start, tap to stop.** No press-and-hold, because that is hard with tremor (babushka-senior-ux: no gesture-only actions).
- The words appear in the message box as she speaks, so she can check or fix them. **Nothing is sent until she taps Send.**
- Recognition follows the app language (Malay or English).
- If the phone cannot recognise Malay, or she refuses the microphone, the app explains this in plain words and typing still works.
- A setting, **Read replies aloud**, makes the friend speak every reply, so a whole conversation can happen by voice. The read-aloud already exists (Sprint 4 speaker).
- **Privacy:** the phone's own speech service turns speech into text. On many Android phones that service is Google's, so the AI notice must say so. No recordings are kept.

## 2. Memory book (reminiscence)

- From the AI friend: **Tell me a story from your life**, with topics to choose from: growing up, school days, wedding, first job, Hari Raya / festivals, favourite recipes, or "something else".
- The friend asks **one gentle question at a time** and follows what she says. This is the usual way reminiscence sessions are run.
- When she is ready: **Make this into a story.** The AI writes a short story **in her words and her language**, in first person, without adding facts she did not say.
- She hears it read aloud, can **fix** anything, then chooses **Save to my memory book** or **Throw away**.
- **My memory book** lists her saved stories, newest first. She can read, listen to, edit or delete any of them.
- **Sharing is her choice, story by story.** All stories are private by default. She can tick which linked family members may read each one.
- Caregivers see the stories shared with them on her page, can send a **heart**, and can see "Mak Siti shared a new story" on their home screen. Replying in words comes with Family chat (Sprint 6).
- Sad memories are allowed: the friend stays gentle and does not push. The Sprint 5 crisis checks still apply to everything she says.
- **Documentation:** the report must cite peer-reviewed evidence on reminiscence therapy for older adults, such as loneliness, depression and wellbeing outcomes. It must also say honestly that the app is **not therapy**. (Done: see `docs/research/REMINISCENCE_EVIDENCE.md`.)

## 3. Nudges toward people

- When she says she misses someone, feels lonely, or mentions a linked family member, the friend's reply can come with a **card**: **Would you like to call Aminah?** with a **Call Aminah** button and a **Not now** button.
- Only **linked** family members appear, never anyone else. If she has none, the card suggests showing her family code instead (the existing **My family** screen).
- **At most one nudge a day.** **Not now** is respected and never shown as a failure.
- After Sprint 6: a second button, **Send Aminah a message**, opens Family chat with a short draft that she edits and sends herself. **The AI never sends anything for her.**
- Saving a story also offers a nudge: **Share this story with Aminah?**

## Tasks

| ID | Task | Depends on |
|----|------|------------|
| S5.5-T01 | Migration: memory stories, per-story sharing with RLS (senior owns, chosen caregivers read), hearts, nudge log (once a day) | S5-T09 |
| S5.5-T02 | Edge Function: memory-interview and write-the-story modes (in her words, no invented facts), nudge suggestion in companion replies | S5.5-T01 |
| S5.5-T03 | Talk or type: speech service, Speak button, microphone permission and explanation, Read replies aloud setting, AI notice update | S5-T09 |
| S5.5-T04 | Memory book screens: choose a topic, interview, review and edit, save or throw away, my memory book, share with | S5.5-T02 |
| S5.5-T05 | Caregiver side: shared stories on her page, hearts, "shared a new story" on home | S5.5-T04 |
| S5.5-T06 | Nudge card in the AI friend (call now; message after Sprint 6) | S5.5-T02 |
| S5.5-T07 | Tests: widget, database and function, overflow at Extra large in EN/MS, accessibility | S5.5-T03 to T06 |
| S5.5-T08 | Report, with cited reminiscence evidence and the "not therapy" note; setup guide | S5.5-T07 |

## Decisions to confirm before starting

- **Dates (decided 14 Dec):** one week; Sprints 6–8 move back a week. Submission is
  28 Dec 2026, so dates will be adjusted later.
- **Speech service:** use the phone's built-in recognition (free, but quality varies) or
  send the audio to Gemini (sends more data to Google).
- **Lesson helper voice:** the Speak button could also go on the lesson helper at almost
  no cost. It is left out unless the team wants it.
