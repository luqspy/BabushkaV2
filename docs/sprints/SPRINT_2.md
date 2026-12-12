# Sprint 2 — Health & Safety (report)

**Date:** 10 December 2026  **Status:** Complete, waiting for review
**Module (plan §4):** Health Tracker (team mapping: Parisa Abbas)

## Deliverables

| # | Deliverable | Where |
|---|-------------|-------|
| 1 | **"I'm OK today"**: one large green button on its own screen; afterwards a warm thank-you naming who can see it ("Aminah can see that you are OK today"), then an optional mood (five labelled choices, no emoji) and note. The home card changes to "Done at 9:12 AM. Thank you." | `app/lib/features/checkin/checkin_screen.dart` |
| 2 | **Missed check-in**: each senior has an expected check-in time (default 11:00 AM). Caregivers see "Not checked in yet. Expected by 11:00 AM", then "⚠ Missed today's check-in" after that time, and can change the time | `caregiver_senior_screen.dart`, `checkin_settings` table |
| 3 | **My medicine (today)**: doses in time order, each with the time in large type, the pill's picture (64dp) **and** its name in words ("Red and yellow capsule"; older medicines with only a colour show a coloured dot and "White pill"), the instructions, the status as icon + word (Not yet time / Not taken yet / ⚠ Missed / ✓ Taken at 8:05 AM) and one 64dp **I took it** button. A dose can be marked only inside its **window: 2 hours before to 2 hours after** its time, or half the gap to the same medicine's next time if that is shorter (8 AM and 11 AM → 1½ hours each), so two doses never overlap. Outside it, the button is replaced by a sentence ("You can mark it from 6:00 PM", "Too late to mark it. The time ended at 10:00 AM"). A late-evening dose stays markable just after midnight. After tapping, a visible **Undo** stays for 5 seconds | `app/lib/features/medicine/medicine_today_screen.dart` |
| 4 | **Add / change / stop a medicine**: name, amount, **"Which looks most like your pill?"** (one question: 14 large picture tiles with their names, plus "None of these"), times (add, change, remove), every day or chosen days, how to take it. Stopping asks first and keeps the dose history. Used by the senior **and** by caregivers with health access | `medicine_list_screen.dart`, `medicine_form_screen.dart` |
| 5 | **Medicine reminders on the phone** (`flutter_local_notifications`): one per medicine time, ringing even when the app is closed, showing "Metformin 500 mg / White pill. Take with food" with **Taken** and **Remind me in 10 min** buttons. "Taken" records the dose only inside the same window. Kept in step with the medicine list automatically | `app/lib/core/reminders/` |
| 6 | **Reminders screen**: says whether reminders are on, explains why before the system permission prompt (just-in-time), says where to turn them on if refused, lists every reminder time, and can send a test reminder | `app/lib/features/reminders/reminders_screen.dart` |
| 7 | **SOS**: hold for 2 seconds (from Sprint 0), then a full red screen counting down "Alerting Aminah in 10…" with one huge **Cancel, I'm OK** button. Then the alert is saved and the senior sees who was alerted, large **Call Aminah** and **Call 999** buttons (native dialler), and **I'm safe now** (confirmed). An SOS left open shows on the home screen and reopens instead of alerting twice. No alarm sound on the senior's phone | `app/lib/features/sos/sos_screen.dart` |
| 8 | **Caregiver**: a red banner on the home screen for any open SOS; each senior's card shows today's status in words; the senior's page is a **short summary**: Call, the open SOS (Call, **Mark as dealt with**, confirmed), then one card per section with its status in words ("⚠ Missed today's check-in", "⚠ 1 dose missed today", "Shares: Health, Alerts"), each opening its own page: **Daily check-in** (mood, note, the expected time), **Medicines** (**adherence in words**, "6 of 7 doses taken in the last 7 days", today's doses and their status, **Add or change medicines**) and **What she shares** (with **Remove link**). Sections the senior has not shared say "Not shared with you" | `caregiver_home_screen.dart`, `caregiver_senior_screen.dart`, `senior_status.dart` |
| 9 | **Live updates**: the caregiver's screens refresh by themselves when the senior takes a dose, checks in or presses SOS (Supabase Realtime) | `healthChanges` in `supabase_backend.dart` |
| 10 | **Database**: `checkin_settings`; `save_medicine()` (add or edit in one step, keeping the history of times that did not change); `raise_sos()` (one open SOS per senior); SOS can only move forward, and who closed it is filled in by the database; check-ins cannot be back-filled; doses cannot be logged days ahead; "I took it" (and its Undo) is accepted only inside the dose's window, worked out from the medicine's times and checked by the database clock (`dose_window()`, `dose_window_open()`); the picked pill picture (`medications.pill_look`, only the 14 offered); medicine changes by caregivers and every SOS are written to the audit log | `supabase/migrations/20261210000007_health_safety.sql` |
| 11 | English and Bahasa Melayu for every new string (140 strings) | `app/lib/l10n/` |

The placeholder screens for check-in, medicine, reminders and SOS ("planned for
Sprint 2") are gone; those buttons now open the real screens.

## Honest demo alternatives

**Push notifications (Firebase Cloud Messaging).** The plan uses FCM to alert a
caregiver whose app is closed. FCM needs a Firebase project and its config files,
which we don't have yet. So:

- Caregivers see SOS alerts, check-ins and doses **in the app**, live, while it is open.
  When an SOS arrives with the app open, the phone also plays a sound, vibrates and
  shows a notification (`showNow` in `reminders.dart`).
- The senior's SOS screen says exactly what happened: "They see it in their Babushka
  app. Call them or 999 below." It never claims a text or push was sent.
- **What remains for real push:** a Firebase project, `google-services.json` /
  `GoogleService-Info.plist`, saving FCM tokens in `device_tokens` (the table exists),
  and an Edge Function triggered by new `sos_events` (and by a missed check-in time)
  to send the push. No screen changes.

**Missed check-in alert.** Caregivers see "Missed today's check-in" as soon as the time
passes, whenever they open the app. Sending it to a closed app is part of the push work
above (a scheduled job that checks `checkin_settings` against `checkins`).

**Location on SOS.** `sos_events` has latitude/longitude columns, but location sharing is
Sprint 3, so this sprint sends no location and the screen does not say it does.

**Web build.** Browsers cannot schedule reminders, so the web version shows
"Reminders ring on the phone app" instead of a switch that would do nothing.

## Verification

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | **154 / 154 passed** (30 new): dose status (upcoming, not taken yet, missed, taken) and the two-hour window either side, the window shrinking for close doses (8 and 11 AM; 11 PM and 1 AM), the pill picture picker (one question, "None of these" first, saved with its colour, named on the reminder) and the picture shown to the senior and the caregiver, a missed dose with no button, a late-evening dose marked after midnight, a late reminder's "Taken" ignored, chosen days, times added late, weekly adherence, check-in waiting/missed/done; the check-in flow with mood and note and what the caregiver sees; missed check-in; I took it + Undo and the 5-second window; adding a medicine (name required, saved, reminder scheduled); stopping a medicine (asks first, reminder removed); caregiver adherence sentence and adding a medicine for the senior; nothing shown without permission; reminder permission granted, refused and on the web; "Taken" on a reminder records the dose and "Remind me in 10 min" snoozes; SOS cancelled (nothing sent), sent after 10 seconds and ended, an open SOS reopened not resent; the caregiver's banner, phone alert and "Mark as dealt with"; changing the check-in time; every Sprint 2 screen at 360dp with extra-large text in EN and BM; Flutter's tap-target, label and contrast checks in both colour modes |
| `supabase test db` | **54 / 54 passed** (31 new, in `health_safety_test.sql`, including marking a dose 30 minutes early (allowed), 3 hours early and 3 hours late (refused), the window of 2 hours and of 1½ hours for doses 3 hours apart, Undo not touching an old dose, and the pill picture saved or refused) |
| Real stack in the browser (web build + local Supabase, 375px wide) | As Mak Siti (`012-000 0001`): checked in ("Thank you, Mak Siti. Aminah can see…", home card "Done at 7:55 PM"); tapped **I took it** on the 8 PM Metformin ("Taken at 7:55 PM" + Undo); opened SOS, watched the countdown and saw "Aminah has been alerted" with Call buttons. As Aminah (`012-000 0002`): the red "Mak Siti pressed SOS" banner, "Checked in at 7:55 PM", "1 of 1 dose taken in the last 7 days" and the taken dose; changed the check-in time to 10:00 AM; marked the SOS as dealt with. The database showed the dose, the check-in, the SOS resolved by Aminah with the time set by the database, the `sos.raised` / `sos.resolved` audit rows and the new check-in time |

Bugs the tests caught and fixed during the sprint:

- The database test found that `raise_sos()` could not write its audit entry (seniors
  may not call `log_audit` directly). The entry is now written by a trigger.
- Waiting for the vibration call (`HapticFeedback`) before updating the screen could
  leave "I took it" and SOS stuck; the app no longer waits for it.
- The "Mark as dealt with" button was white text on the theme's white button fill.

## Not in this sprint / notes

- **Not run on a phone yet.** Reminders, the Taken / Remind-me buttons, the exact-alarm
  fallback, the dialler and the SOS sound on the caregiver's phone are written to the
  `flutter_local_notifications` setup guide (Android receivers, permissions and
  desugaring; iOS notification delegate) but have only been tested with a fake in
  widget tests. There is still no Android emulator or device on this machine (the
  Android SDK licences have not been accepted), and iOS needs a Mac.
- When a reminder's "Taken" button opens the app before the senior is signed in, the
  dose is not recorded; My medicine still shows it with its **I took it** button.
- The demo medicines in `seed.sql` start "existing" when the database is reset, so doses
  earlier that day are not listed (by design: a time added at 10 am doesn't count the
  8 am dose as missed).
- Statuses that change with the clock (e.g. "Not taken yet" → "Missed") update when the
  screen reloads (opening it, or any live change), not on a timer.
- **Changed after the 11 December review:** doses could at first be marked at any time of
  the day (an 8 PM dose at 11 AM, or a missed 8 AM dose at 2 PM). Marking is now limited
  to a window around the dose time, in the app and in the database: 2 hours either side,
  following ISMP's guideline for once- or twice-daily medicines, shrinking to half the gap
  when the same medicine's times are less than 4 hours apart. The value is one constant
  (`takeWindow`) plus `dose_window()` in the migration.
- **Pill pictures (11 December):** the colour chips were replaced by one picture question.
  The 14 pictures are **generic, AI-generated pills** (no brand, imprint or packaging), made
  for this app: the source sheet is `docs/design/pills/pill_sheet.jpg` and
  `tool/slice_pills.py` cuts it into the transparent PNGs in `app/assets/pills/`. The form
  says the pictures show the shape and colour only, not the exact medicine, and the
  words are always shown next to the picture.
- A missed dose cannot be marked later, even if the senior did take it; the caregiver sees
  it as missed.
