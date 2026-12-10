# Sprint 1 — Auth & Pairing (report)

**Date:** 9 December 2026  **Status:** Complete, waiting for review
**Module owner (plan §4):** Luqmaan Hyder Bhat (Admin & Auth)

## Deliverables

| # | Deliverable | Where |
|---|-------------|-------|
| 1 | Sign-up in four steps (who it's for → name → mobile number → SMS code), one question per screen with "Step 2 of 4" | `app/lib/features/auth/auth_flow_screen.dart` |
| 2 | Sign-in by mobile number + SMS code, or email + password | same file |
| 3 | Role onboarding: senior or caregiver chosen at sign-up; the database refuses "admin" | `handle_new_user` in `supabase/migrations/` |
| 4 | PDPA privacy notice: three plain points, full text behind "Read the full notice", "I agree" and "Not now" with equal weight; both answers kept in the consent history | `app/lib/features/auth/consent_screen.dart` |
| 5 | Senior "My family": 6-digit code shown as `482 913`, QR code, time left in words, Share by WhatsApp, and the linked family list that **updates live** (Supabase Realtime) | `app/lib/features/family/senior_family_screen.dart` |
| 6 | Senior permissions: one card per permission (Health, Location, Alerts) with a plain sentence, a large switch and "On/Off" in words; location starts off; removing someone asks first | `link_permissions_screen.dart` |
| 7 | Caregiver linking: six large digit boxes (paste and SMS autofill work), optional relationship, QR scanning on phones; then the linked senior with a Call button and what they share | `caregiver_link_screen.dart`, `scan_code_screen.dart`, `caregiver_senior_screen.dart` |
| 8 | Router: signed-out people see only public pages; the privacy notice comes first; each role stays in its own area | `app/lib/core/routing/router.dart` |
| 9 | Backend layer: one `Backend` interface, a Supabase implementation, and an in-memory fake for tests | `app/lib/core/backend/` |
| 10 | Database: phone number copied to the profile; every permission change and unlink written to the audit log; links cannot be moved to other people; links published to Realtime | `supabase/migrations/20261209000006_auth_pairing.sql` |
| 11 | Sign out and "Signed in as" in Settings | `app/lib/features/settings/settings_screen.dart` |

## Honest demo alternative: SMS

The proposal asks for phone sign-in with an SMS code, which needs a paid SMS
provider (e.g. Twilio). We don't have one, so:

- The real Supabase phone sign-in is used, with Supabase's **test numbers**:
  `012-000 0001` (Mak Siti), `012-000 0002` (Aminah), `012-000 0003` and
  `012-000 0004` (free for signing up). The code is always `123456`. No SMS is sent.
- The sign-in screen says so in an amber "Demo: SMS is not connected" panel
  (only when the build sets `SMS_DEMO`).
- Any other number gets "We couldn't send the SMS: this demo has no SMS service".
- **What remains for real SMS:** put a Twilio account SID, messaging service SID and
  auth token (as the env var `SUPABASE_AUTH_SMS_TWILIO_AUTH_TOKEN`) into
  `supabase/config.jsonc`, remove `test_otp`, and build without `SMS_DEMO`.
  No app code changes.

Email + password works fully and needs nothing extra.

## Verification

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | **124 / 124 passed** (96 from Sprint 0 + 28 new): phone parsing, QR parsing, router rules, the full sign-up → notice → home flow, wrong number / wrong code / unknown account / wrong password / short password errors, "Not now" signs out and is recorded, a failed save keeps the notice on screen, the code card and its live update, linking with a good and a bad code, turning location on, removing a link with confirmation, sign out, no overflow at 360dp with extra-large text in EN and BM, and Flutter's tap-target, label and contrast checks in both colour modes |
| `supabase test db` | **23 / 23 passed** (7 new): phone copied with "+", a caregiver cannot change their own permissions, the senior can and it is audited, a link cannot be moved to someone else, either side can unlink, unlinking removes access, unlinking is audited |
| Real stack in the browser (web build + local Supabase) | Signed in as Mak Siti with `012-000 0001` / `123456`; "My family" showed a real code and QR; a caregiver signed up by API and redeemed it; **Hafiz appeared on the senior's open screen without a refresh** and the used code was cleared; reusing the code was refused; turning on location saved, and the database showed the change and its audit entry |

A bug the tests caught and fixed: the code boxes did not submit on the sixth
digit (a lazily initialised field swallowed the first change).

## Not in this sprint / notes

- **Caregiver-assisted setup** (a caregiver creating the senior's account on the senior's phone) works with the current screens, but has no dedicated guided path yet. Backlog.
- **Forgot password** for email accounts is not built; phone sign-in needs no password. Backlog for Sprint 7 (admin web).
- **Notifications and location permissions** are asked just in time, in Sprints 2 and 3, as the skill requires.
- QR scanning was checked in code and tests only: it needs a phone camera, and no Android emulator or device run has been done yet.
- Share by WhatsApp opens `wa.me`; not tested on a phone with WhatsApp installed.
