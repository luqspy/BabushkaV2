# Sprint 4 — Learning (report)

**Date:** 13 December 2026  **Status:** Complete, waiting for review
**Module (plan §4):** Courses & Learning (team mapping: Leena)

## Deliverables

| # | Deliverable | Where |
|---|-------------|-------|
| 1 | **Course catalogue.** The **Learn** tile on the senior home opens every course with its progress in words ("Not started · about 15 minutes", "2 of 4 lessons done", "✓ Finished"). At the top: **Carry on learning** with the next lesson of the course used last, and **My badges** ("1 of 9 earned") | `learn_screen.dart` |
| 2 | **Course page.** What it covers, how far she is, one button for the obvious next step (**Start the first lesson**, **Continue: …** or **Read again from the start**), then every lesson with "✓ Done · 1 of 2 right first time", "Up next" or "Not read yet". No lesson is locked | `course_screen.dart` |
| 3 | **Large-text lesson player.** One short lesson per screen, in paragraphs, bullets and numbered steps with bold key words, at the senior's chosen text size (up to Extra large) | `lesson_screen.dart`, `parseLessonText()` |
| 4 | **Read aloud (TTS).** **Read it to me** reads the title and each paragraph with the phone's own voice, a little slower than normal, shading the part being read; **Stop reading** stops, and leaving the page stops too. If the phone has no voice for the app's language it says so and where to add one, instead of showing a button that does nothing | `read_aloud.dart`, `core/speech/speaker.dart` (`flutter_tts`) |
| 5 | **Quizzes.** One question per screen with large answer cards. A wrong answer says "✗ Not this one" and shows why; she tries again until she finds the right one (nobody fails a lesson). The explanation scrolls into view by itself. Questions can be read aloud with their numbered answers | `quiz_screen.dart` |
| 6 | **Progress and scores.** Only the **first** answer to each question counts. The server grades it, keeps the best score, records when the lesson and the course were finished, and the result page says "You got 1 of 2 right on the first try." with **Next lesson** | `complete_lesson()` |
| 7 | **Badges.** First step (first lesson), one per course (Phone explorer, Scam spotter, Keeping in touch, Safe banker, Ready to ride, Smart shopper), Full marks (a quiz all right first time) and Digital champion (every course). New badges show on the result page; **My badges** lists earned ones with the date and the rest with how to earn them | `badges_screen.dart`, `badges`, `user_badges` |
| 8 | **Seeded courses.** The four from the plan (Getting to know your phone, Staying safe from scams, WhatsApp and video calls, Online banking safely) plus two everyday-needs courses from the proposal (Booking a ride, Buying groceries online): **6 courses, 21 lessons, 42 questions**, all in English and Bahasa Melayu | `supabase/seeds/learning.sql` |
| 9 | **Database.** Progress and badges are written only by `complete_lesson()` (security definer): it checks the caller is a senior and the lesson is published, needs exactly one answer per question within the options, grades on the server, keeps the first completion time and best score, finishes the course and awards badges once. A quiz's right answer must be one of its options; a course badge must name its course | `20261213000009_learning.sql` |
| 10 | English and Bahasa Melayu for every new string (47 strings; one Sprint 0 placeholder string removed) | `app/lib/l10n/` |

## Decisions for review

- **Learning progress is private to the senior.** The team chose (13 Dec) not to show it
  to caregivers. The old policies that let a linked caregiver read enrollments and lesson
  progress were replaced: only the senior and admins (for Sprint 7 statistics) can read
  them. If the team later wants a caregiver view, it should be a new permission the
  senior turns on, like Health or Location.
- **Mastery, not marks.** A wrong answer is never a dead end; the score counts first tries
  only, so it still shows what she knew. The app has the right answers (to explain at
  once), so the score is a learning aid, not an exam.
- **Two extra courses.** The proposal's "basic daily needs" and its motivation (booking
  cabs, online groceries) added Booking a ride and Buying groceries online to the plan's
  four.
- **Course content lives in `supabase/seeds/learning.sql`**, loaded by `supabase db
  reset` after `seed.sql`. Admins will edit it in the Sprint 7 course CMS.

## Honest notes

**Lesson text was drafted with AI assistance** (Claude) from official Malaysian advice
and checked against it, then reviewed for plain language. The Bahasa Melayu text should
be read by a native speaker in the team before the user test (Sprint 8). Facts used:

- National Scam Response Centre, hotline **997** (NFCC / PDRM, Bank Negara Malaysia).
- PDRM CCID **Semak Mule**, `semakmule.rmp.gov.my`: check a phone or account number.
- Bank Negara Malaysia consumer alerts (`bnm.gov.my`): banks never ask for a TAC, OTP or
  PIN; download banking apps only from official stores.
- WhatsApp Help Center (`faq.whatsapp.com`): never share the 6-digit registration code.

E-hailing and grocery lessons stay general ("an e-hailing app, such as Grab") because
app screens change often; they teach checks that stay true (price before booking, plate
and driver, pay in the app or cash).

**Read aloud depends on the phone's voices.** Android and iOS usually have English; a
Bahasa Melayu voice may need to be downloaded in the phone's text-to-speech settings,
and the app says so. Browsers differ: the in-app browser used for testing has no voices
at all, so the web build showed the "cannot read aloud" note there (correct behaviour).

## Verification

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | **205 / 205 passed** (21 new, `learning_test.dart`): lesson text parsing (paragraphs, bullets, steps, bold, plain text for reading aloud), progress and "carry on" logic, catalogue with progress, empty and failed loads (with Riverpod's own retry), a full lesson (wrong then right answer, only first answers sent, score, First step badge, next lesson, score on the course page), finishing a course (Scam spotter and Full marks), a lesson without questions, a failed save that keeps the first answers, reading aloud (title and blocks, stop, numbered answers), no Malay voice, badges page; overflow at 360 px, Extra large text in English and Malay; tap-target, label and contrast checks (normal and high contrast) on every new screen and quiz state |
| `supabase test db` | **114 / 114 passed** (24 new, in `learning_test.sql`): content (6 courses, every lesson has a quiz, Malay titles), right answer within options, course badges name a course, no direct writes to progress or badges, answer count and range checked, grading, best score kept, badges once, course finished on its last lesson, Digital champion after every course, caregivers cannot read progress or badges or take lessons, admins can read, unpublished courses hidden and not completable |
| Real stack in the browser (web build + local Supabase, 375 px wide) | As Mak Siti: Learn listed the six courses in order with "Not started · about 15 minutes"; Staying safe from scams → **Start the first lesson** showed the lesson with bold words and bullets and the "cannot read aloud" note (this browser has no voices); a wrong answer showed "Not this one" and the explanation scrolled into view; the right answer turned green with "Right answer"; **Finish the lesson** saved "You got 1 of 2 right on the first try." and **New badge: First step**; the course then showed "1 of 4 lessons done" and **Continue: Never share your TAC or OTP**; Learn showed **Carry on learning** and "1 of 9 earned"; My badges showed First step "Earned on 13 December 2026" and the rest with how to earn them. The test progress was deleted afterwards |

Bugs found and fixed during the sprint:

- Courses came back in reverse order: `supabase_flutter`'s `.order()` sorts descending
  unless told otherwise. Courses and badges now ask for ascending order.
- Browsers load their voices a moment after the page opens, so asking at once could
  wrongly say "no voice". The web build now waits up to about two seconds.
- The "cannot read aloud" note repeated on every question; it now shows on the lesson
  page only.

## Not in this sprint / notes

- **Not run on a phone yet** (no Android SDK licences on this machine, iOS needs a Mac).
  Text-to-speech on Android needs the `TTS_SERVICE` query added to the manifest (done).
- The **AI course helper** is Sprint 5 (AI module).
- Lessons have no pictures yet (`lessons.media_url` exists); the Sprint 7 CMS can add them.
- Progress is saved when a lesson's questions are finished, not while reading.
