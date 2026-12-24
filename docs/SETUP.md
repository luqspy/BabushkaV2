# Developer Setup

## Prerequisites

| Tool | Version | Check |
|------|---------|-------|
| Flutter | 3.38.x (Dart 3.10) | `flutter --version` |
| Node.js | 20+ (for `npx supabase`) | `node --version` |
| Docker Desktop | running | `docker info` |
| Android Studio + emulator | any recent | `flutter doctor` |

No global Supabase CLI is needed: every command below uses `npx supabase`.

## 1. Start the backend

From the repo root:

```powershell
npx supabase start
```

The first run downloads Docker images (several minutes). It then applies every
file in `supabase/migrations/` and loads `supabase/seed.sql`.

| Service | URL |
|---------|-----|
| API | http://127.0.0.1:54321 |
| Studio (database UI) | http://127.0.0.1:54323 |
| Mailpit (sign-up emails) | http://127.0.0.1:54324 |

Useful commands:

```powershell
npx supabase status      # show URLs and keys
npx supabase db reset    # wipe and re-apply migrations + seed
npx supabase test db     # run row-level security tests
npx supabase stop
```

## 2. Configure the app

```powershell
cd app
Copy-Item env/example.json env/local.json
```

Paste the `PUBLISHABLE_KEY` from `npx supabase status` into `env/local.json`.
`env/*.json` is git-ignored; never commit real keys.

> Android emulator: use `http://10.0.2.2:54321` as `SUPABASE_URL` (the emulator's
> alias for your PC). A physical phone needs your PC's LAN IP.

### Google Maps key (optional, Sprint 3)

The web key was added and tested on 11 December (web map drawn, tap-to-place works).
Android and iOS keys are still to be created. Without a key the app works fully, but map areas show "No map in this version" and
everything is described in words instead. To draw real maps:

1. In the [Google Cloud console](https://console.cloud.google.com/), create a project and
   add a billing account (Google asks for one even for free use).
2. Enable **Maps SDK for Android**, **Maps SDK for iOS** and **Maps JavaScript API**.
3. Create an API key and **restrict** it:
   - APIs: only the three above.
   - Android apps: package `my.usm.babushka.babushka` plus your debug keystore's SHA-1
     (`keytool -list -v -keystore $env:USERPROFILE\.android\debug.keystore -alias androiddebugkey -storepass android`).
   - iOS apps: bundle ID `my.usm.babushka.babushka`.
   - Websites: `http://localhost:8088/*` (and the demo site's address, if any).
   One key with all three restrictions is not allowed; create one key per platform if needed
   and use the matching one in each build.
4. Put the key in `env/local.json` as `"MAPS_API_KEY"` (Android and web read it from there).
5. For iOS, also create `ios/Flutter/MapsKey.xcconfig` (git-ignored) containing
   `MAPS_API_KEY = your-key`.

The phone's own position comes from its GPS (`geolocator`), which costs nothing; the
paid Geolocation API is not used. Map loads in the Android and iOS apps are not charged;
the web map counts against Google's monthly free allowance, which a class demo stays
well inside. Check the current Google Maps Platform pricing before going public.
Typing an address to find a place uses the phone's own geocoder (free) and so works in
the phone app only.

### Gemini key (Sprint 5, for the AI features)

The AI friend, scam checker and lesson helper call the `ai` Edge Function, which keeps
the key on the server. Without a key they say "The AI helper is not switched on yet"
(the crisis reply and family alert still work).

1. Create a free key at https://aistudio.google.com (Get API key). No card is needed.
   On the free tier Google may use the text to improve its products; the in-app notice
   says so.
2. Create `supabase/functions/.env` (git-ignored, never commit it):

   ```
   GEMINI_API_KEY=paste-your-key-here
   ```

   Optional: `GEMINI_MODEL=` another Gemini model id (default `gemini-3.5-flash-lite`).
   Optional: `GEMINI_FALLBACK_MODEL=` the model tried once when the main one is busy
   after 3 tries (default `gemini-3.1-flash-lite`; set it empty to turn the fallback off).
3. Serve the function with the key, in its own terminal, while you try the AI features:

   ```powershell
   npx supabase functions serve ai --env-file supabase/functions/.env
   ```

For a hosted project: `npx supabase secrets set GEMINI_API_KEY=...` then
`npx supabase functions deploy ai`.

## 3. Run

```powershell
flutter run --dart-define-from-file=env/local.json            # phone / emulator
flutter run -d chrome --dart-define-from-file=env/local.json  # admin web
```

Without `--dart-define-from-file` the app still runs in offline preview mode.

### Building the web demo

```powershell
flutter build web --pwa-strategy=none --dart-define-from-file=env/local.json
```

`--pwa-strategy=none` turns off Flutter's offline cache (service worker). Without it,
browsers keep showing the **previous** build after every rebuild. If a browser still shows
an old version, press **Ctrl+Shift+R** once.

## 4. Test

```powershell
cd app
flutter analyze
flutter test
```

## Demo accounts (local only)

Created by `supabase/seed.sql`. Password for all: `babushka-demo-1`.

| Email | Role | Notes |
|-------|------|-------|
| senior@demo.babushka.test | Senior | "Mak Siti", 2 medications, 2 safe zones, prefers Malay |
| caregiver@demo.babushka.test | Caregiver | "Aminah", linked to Mak Siti with all permissions |
| admin@demo.babushka.test | Admin | Moderator of all community channels |

### Demo phone numbers (no SMS is sent)

No SMS provider is connected, so phone sign-in only works with Supabase's test
numbers (`auth.sms.test_otp` in `supabase/config.jsonc`). The code is always
**123456**. Builds with `"SMS_DEMO": true` in `env/local.json` say this on screen.

| Number | Account |
|--------|---------|
| 012-000 0001 | Mak Siti (senior) |
| 012-000 0002 | Aminah (caregiver, linked to Mak Siti) |
| 012-000 0003, 012-000 0004 | Free: use them to try signing up |

After changing `supabase/config.jsonc`, restart the stack
(`npx supabase stop` then `npx supabase start`).

### Trying Sprint 2 (health and safety)

- Sign in as Mak Siti: **I'm OK today**, **My medicine** (Metformin at 8 AM and 8 PM,
  Amlodipine at 8 AM), **Reminders**, and hold **SOS** for 2 seconds (then Cancel within
  10 seconds, or let it send).
- Sign in as Aminah on another device or browser profile to see the check-in, doses and
  SOS arrive live, and to change the check-in time or mark an SOS as dealt with.
- The demo medicines count from the moment the database was reset, so doses earlier
  that day are not listed.
- Medicine reminders ring only in the **phone** app (Android / iOS). The first time, the
  Reminders screen asks for permission. The web build says it cannot ring.
- No push service (FCM) is connected: caregivers see alerts in the app while it is open.
- To start again from clean demo data: `npx supabase db reset`.

### Trying Sprint 3 (location and safe places)

- The demo data already has Mak Siti sharing her location with Aminah, and two safe
  places: **Home** (200 m) and **Klinik Kesihatan** (150 m).
- Sign in as Mak Siti and open **My location**: it says who can see her, asks the phone
  for permission only after explaining why, and can **Stop sharing with everyone**.
  While shared, the phone app sends a position when she moves about 50 m (and at least
  every 15 minutes); Android shows a "Babushka is sharing your location" notification.
- Sign in as Aminah: Mak Siti's page shows where she is ("At Home", "Last seen 5 minutes
  ago. Battery 64%"), **See on map** and **Safe places**. Leaving or arriving at a safe
  place shows an alert on Aminah's home screen while her app is open.
- Without a phone, simulate Mak Siti walking with SQL in Supabase Studio's SQL editor
  (http://127.0.0.1:54323). Run the block once per position, changing the latitude:
  **5.3560** (at Home), then **5.3695** (1.5 km north: "Mak Siti left Home"), then
  **5.3562** (back: "arrived at Home"). The first position only records where she is.

  ```sql
  set role authenticated;
  select set_config('request.jwt.claims',
    '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', false);
  insert into location_pings (senior_id, latitude, longitude, accuracy_m, battery_pct)
    values ('11111111-1111-4111-8111-111111111111', 5.3560, 100.3010, 15, 64);
  reset role;
  ```

- Hold SOS as Mak Siti with location allowed: the alert carries her position and Aminah
  gets a **See on map** button. SOS never asks for permission in an emergency.
- Positions and arrive/leave history older than 30 days are deleted every night
  (`purge-old-location-data`, pg_cron).

### Trying Sprint 4 (learning)

- Sign in as Mak Siti and tap **Learn**: six courses, **My badges**, and (after the first
  lesson) **Carry on learning**.
- Open a course, start a lesson, then **Answer 2 questions**. Try a wrong answer first:
  it explains why and lets you try again. Only first answers count towards the score.
- **Read it to me** uses the phone's text-to-speech. A Bahasa Melayu voice may need to be
  downloaded in the phone's settings (Settings → Text-to-speech); without one the app
  says so. Some browsers have no voices.
- Course content is in `supabase/seeds/learning.sql` (loaded by `npx supabase db reset`).
- To clear Mak Siti's progress and badges, run in Supabase Studio's SQL editor:

  ```sql
  delete from lesson_progress where user_id = '11111111-1111-4111-8111-111111111111';
  delete from enrollments     where user_id = '11111111-1111-4111-8111-111111111111';
  delete from user_badges     where user_id = '11111111-1111-4111-8111-111111111111';
  ```

### Trying Sprint 5 (AI)

- Sign in as Mak Siti and tap **AI friend** (bottom bar) or **Talk to a friend**. The
  first time, the AI notice asks for agreement; **Turn off the AI features** (at the end
  of the chat) withdraws it.
- **Is this a scam?** (bottom of the home screen): paste a message and check it.
- On any lesson: **Ask a question about this lesson**.
- Typing "I want to die" (or "nak mati") in the AI friend shows Befrienders and 999 and
  tells Aminah "Mak Siti may need support" (open her app to see it and clear it). This
  path does not need the Gemini key.
- Limits: 6 AI requests a minute and 60 a day per senior.
- To clear the AI data: `delete from ai_sessions; delete from ai_requests;
  delete from support_alerts;` in Supabase Studio's SQL editor.

### Trying Sprint 5.5 (AI friend extensions)

Serve the `ai` function with the Gemini key, as for Sprint 5.

- **Talk or type:** in the AI friend, tap **Speak**, talk, then **Stop listening**. The
  words appear in the box; tap **Send**. Needs a phone or a browser with a microphone
  (Chrome or Edge on `localhost`). Settings → **AI friend replies** → **Read it aloud too**
  reads each reply by itself.
- **Memory book:** **My memory book** on the home screen → **Tell a new story** → a
  topic → answer two or three questions → **Make this into a story** → **Save** → tick
  Aminah. Then sign in as Aminah (012-000 0002): "Mak Siti shared a story with you".
- **Nudges:** tell the AI friend "I miss Aminah". The card to call her comes at most
  once a day; to see it again, run `delete from ai_nudges;` in Supabase Studio.
- To clear it all: `delete from memory_stories; delete from ai_nudges;`

### Trying Sprint 6 (messaging)

If your local database was set up before 19 December, add the new migration without
wiping your data: `npx supabase migration up`.

- **Family chat:** sign in as Mak Siti (012-000 0001) → **Messages** → **Aminah** →
  write and **Send**. In a second browser window (or a private window), sign in as Aminah
  (012-000 0002) → **Mak Siti** → **Chat with Mak Siti**. Messages appear in the other
  window without a refresh. Nobody gets a notification; the chat says so.
- **Groups:** as Mak Siti → **Groups**. She is already in Phone & tech tips and Hobbies &
  recipes; **Join this group** adds her to the others. Tap any message for Copy, Remove
  (her own), Report or Block.
- **Moderation:** sign in as `admin@demo.babushka.test` on the web build. Reports appear
  in the moderation queue with **Remove message**, **Remove and stop them writing in
  groups** and **Dismiss, nothing wrong**.
- To clear it all: `delete from reports; delete from removed_messages; delete from
  channel_bans; delete from user_blocks; delete from messages;` (the channels and the
  memberships from the seed stay).

### Trying Sprint 6.1 (friends, typing, Seen)

Add the new migration with `npx supabase migration up`. You need two older people, so
use two windows on different addresses (for example `http://localhost:8088` and
`http://127.0.0.1:8088`), since each address keeps its own sign-in.

- **Second senior:** in the second window, **Create an account** → **For me** → any name
  → 012-000 0003 → code 123456.
- **Ask:** as the new senior → **Messages** → **Friends & requests** → type
  012-000 0001 → **Send request**. Mak Siti's Messages page shows "1 person is asking to
  be your friend" without a refresh. She can **Accept** or **Decline**.
- **Chat:** after Accept, **Message**. Under her latest message: Sent, then Delivered
  once the other window opens Messages, then "Seen" once it opens the chat. Typing in one
  window shows "… is typing…" in the other.
- **The gate:** **More** → **Remove friend**. The chat stays readable but can't be
  written in.
- To clear it: `delete from friendships; delete from friend_request_attempts;` and delete
  the test user from `auth.users`.

### Trying Sprint 7 (admin web)

Add the new migration with `npx supabase migration up`, then sign in as
admin@demo.babushka.test on a wide window (1280 wide is good). The demo admin first sees
the privacy notice, like everyone else.

- **Dashboard:** totals from your local data. Totals from 1 to 4 show as "fewer than 5".
- **Users:** search "siti" → **Open**. Pausing asks for a reason. As Mak Siti in a
  second window (for example `http://127.0.0.1:8088`), the home screen then says her
  account is paused: groups, friends and the AI friend are closed, family chat still works.
  **Lift the pause** to undo it.
- **Courses:** **New course** → fill in English → **Create draft** → **Add lesson**.
  **Publish** stays off until every Malay text is filled in; the missing ones are listed.
- **Audit log:** each of the above appears with its reason.
- To clear a test course: delete it in the editor before anyone starts it.

## Project layout

```
app/lib/
  core/        config, theme (design tokens), settings, routing, shared widgets
  features/    one folder per module: welcome, senior, caregiver, admin, settings, ...
  l10n/        app_en.arb, app_ms.arb (+ generated code in l10n/gen)
supabase/
  migrations/  identity → learning → health → location → communication → messaging → friends
  seed.sql     demo users, courses (EN/BM), channels
  tests/       pgTAP row-level security tests
```

## Conventions

- **Accessibility first:** body text ≥ 20sp, touch targets ≥ 64dp, contrast ≥ 4.5:1
  (7:1 in high-contrast mode). `test/theme_contrast_test.dart` enforces contrast, and
  the overflow tests render every screen at every text size in both languages.
- **Every user-visible string** goes in both `app_en.arb` and `app_ms.arb`.
- **Every new table** gets RLS policies and at least one test in `supabase/tests/`.
- **Schema changes** go in a new migration file; never edit an applied one.
