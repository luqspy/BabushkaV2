# Sprint 0 — Foundation (report)

**Date:** 9 December 2026  **Status:** Complete

## Deliverables

| # | Deliverable | Where |
|---|-------------|-------|
| 1 | Revised implementation plan (v2) | `docs/IMPLEMENTATION_PLAN.md` |
| 2 | Flutter app for Android, iOS and Web | `app/` |
| 3 | Senior-friendly design system: ≥20sp text, ≥64dp targets, high-contrast mode | `app/lib/core/theme/app_theme.dart` |
| 4 | English + Bahasa Melayu localisation, plus in-app language, text-size (3 steps) and contrast settings that are remembered between launches | `app/lib/l10n/`, `app/lib/core/settings/` |
| 5 | Screens: welcome, senior home (6 large tiles + hold-to-activate SOS), caregiver home, admin web shell, settings | `app/lib/features/` |
| 6 | Complete database: 30 tables over 5 migrations, with row-level security on every table | `supabase/migrations/` |
| 7 | Caregiver pairing backend: 6-digit codes expiring after 15 minutes, a limit of 10 attempts per hour, and per-feature permissions controlled by the senior | `20261209000001_identity.sql` |
| 8 | Seed data: 3 demo accounts, 4 courses / 10 lessons / 4 quiz questions in EN + BM, 4 community channels | `supabase/seed.sql` |
| 9 | CI pipeline (format, analyze, tests, migrations, RLS tests) | `.github/workflows/ci.yml` |
| 10 | README and setup guide | `README.md`, `docs/SETUP.md` |

## Verification

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | **32 / 32 passed**: contrast ratios, settings persistence, BM translation, SOS needing a long press, and a no-overflow check of every screen × 3 text sizes × 2 languages × 2 phone sizes |
| `supabase start` (migrations + seed) | Applied cleanly on Postgres 17 |
| `supabase test db` | **16 / 16 passed**: sign-up can't claim admin; no self-promotion; unlinked caregivers see nothing; revoking health sharing takes effect; pairing works; location isn't shared by default; admins can't read private AI chats |
| Real API sign-in (demo caregiver) | Sees the senior's 2 medications; an anonymous request sees 0 |
| `flutter build web` | Built; screens checked in the browser at phone size |

A bug the tests caught and fixed: with extra-large text, the senior home tiles
overflowed on small phones. The layout now switches to a single column of wide
tiles, and rows grow to fit their content.

## UX revision (applied the `babushka-senior-ux` skill)

| Problem found in audit | Change |
|------------------------|--------|
| "Coming in Sprint N" was a SnackBar that vanished after 4s (button effectively did nothing) | `PlannedFeature` screens: each unbuilt feature says what it will do (from the proposal) and which sprint delivers it, with a full-width Back button |
| SOS was a long-press with no feedback; a tap did nothing | 2-second hold with a fill bar, "Keep holding…" text, a hint that stays on screen after a tap, a heavy haptic, and a screen-reader action |
| Settings and back were unlabelled icons | `AppPage` header with labelled **Back** and **Settings** buttons that stack at large text |
| Six identical tiles, no hierarchy | Filled "I'm OK today" first, four everyday tiles, scam checker with an explanation, SOS pinned |
| Decorative heart icon, cream background close to a generic template look | Removed; neutral background, radius 20 → 14 |
| Text-size options had no preview | Each option renders at its real size |
| Admin title built by string concatenation | Its own translated string |
| Material small text styles (12sp) still reachable | All text styles raised; nothing below 16sp |

Tests at that point: 48 / 48, adding Flutter's `androidTapTargetGuideline`, `labeledTapTargetGuideline`
and `textContrastGuideline` on every phone screen (normal and high contrast), SOS hold/cancel/tap
behaviour, the planned-feature flow, and admin layout in Malay.

## UI regeneration (research guidelines + Figma template)

The UI was rebuilt from the 25 guidelines in Gomez-Hernandez et al. (2023) and the team's Figma
template. Every decision and its guideline number, and what was and wasn't taken from the
template, are in [`docs/design/DESIGN_DECISIONS.md`](../design/DESIGN_DECISIONS.md).

| Before | After |
|--------|-------|
| Blue/terracotta palette | Teal palette from the Figma template; borders darkened to pass 3:1 |
| Icon tiles in a grid, chevrons | One-column list of cards: tinted icon badge, title, one-line description and the word "Open" (G16) |
| Faint ripple on tap | 3px teal border and tinted fill while pressed, haptic tick, repeat taps within 700 ms ignored (G21, G23) |
| Radio buttons and a switch in Settings | Large choice cards that say "Selected"; high contrast is two named choices |
| Plain text notices | Tinted, borderless information panels that can't be mistaken for buttons (G13) |
| Fixed page header | Back/Settings pinned; title scrolls with the content so very large text fits |
| SOS: vibration only on trigger | Vibration and alert sound (G24) |
| Admin rail with labels under icons | Labels beside icons on wide screens, like the template's sidebar |

Tests: **75 / 75**. New: contrast of every badge, panel and card border in both themes, the
repeat-tap guard, the pressed-border feedback, and the "Selected" wording.

## Polish pass (unslop)

Audited with the *unslop* skill: light slop only. Added the calendar-leaf date on "I'm OK
today" (the app's signature detail), switched to the bundled Atkinson Hyperlegible Next font,
lowered weights to 400–600, made badges neutral except the scam warning, cut icon sizes to
two, and dropped trailing full stops on short labels. Details in
[`DESIGN_DECISIONS.md`](../design/DESIGN_DECISIONS.md#polish-pass-unslop). Tests: **81 / 81**.

## Final redesign (reference screens)

Near-white background with soft card shadows, radius 24, dark ink rounded buttons, two-line
titles, pale gradient washes, round labelled top buttons (Back, Reminders, Settings), and a
labelled senior bottom bar with an AI-friend bubble. Each item, its safeguard and the
approved/skipped list are in
[`DESIGN_DECISIONS.md`](../design/DESIGN_DECISIONS.md#final-redesign-reference-nomi-medicine-app-screens).
Tests: **101 / 101**.

## Grab-inspired redesign

Accessible green theme (#007A3C), a dark green header band on the senior home, a two-column
service tile grid with original clay-style SVG icons, a flat labelled bottom bar, Settings
options as chips, the welcome screen as onboarding, and Oyen the kampung-cat mascot (original
SVG artwork, drawn with AI assistance). Details, safeguards and the deferred items are in
[`DESIGN_DECISIONS.md`](../design/DESIGN_DECISIONS.md#grab-inspired-redesign-green-theme-clay-icons-oyen).
Tests: **103 / 103** (two new contrast checks for the header band).

## Premium polish pass (unslop)

Warm paper background, colour washes removed, a soft layered card shadow, a slight press-down
on cards and tiles, and Material Rounded icons throughout; each change approved by the team.
Details in
[`DESIGN_DECISIONS.md`](../design/DESIGN_DECISIONS.md#premium-polish-pass-unslop).
Tests: **96 / 96** (the seven wash contrast checks went with the washes; the press test now
also checks the card sinks).

## Not in this sprint / notes

- Role buttons on the welcome screen are a preview; real sign-in replaces them in Sprint 1.
- Not yet run on an Android emulator or a physical device (web and widget tests only).
- The location-purge function exists; its daily schedule (pg_cron) is set up in Sprint 3.
- CI has not run on GitHub yet: the repo is initialised locally with no commits or remote.
