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

## Project layout

```
app/lib/
  core/        config, theme (design tokens), settings, routing, shared widgets
  features/    one folder per module: welcome, senior, caregiver, admin, settings, ...
  l10n/        app_en.arb, app_ms.arb (+ generated code in l10n/gen)
supabase/
  migrations/  identity → learning → health → location → communication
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
