# Babushka! — Implementation Plan (v2)

> Revision of v1 (Dec 2026). Changes agreed with the team are summarised in
> [§ Changes from v1](#changes-from-v1).

## 1. Overview

**Babushka!** is a mobile app for seniors (60+) in Malaysia that teaches everyday
digital skills and scam awareness, keeps seniors connected to family and peers,
and gives caregivers peace of mind through health check-ins, SOS and geofencing.

| Role | App surface | Purpose |
|------|-------------|---------|
| **Senior** | Android / iOS | Learn, chat, take medication, check in, SOS |
| **Caregiver** | Android / iOS | Pair with seniors, see check-ins, location, alerts |
| **Admin** | Flutter Web | Users, content, moderation, platform statistics |

## 2. Technology Stack

| Component | Choice | Why |
|-----------|--------|-----|
| App (mobile + admin web) | **Flutter 3.38 / Dart 3.10** | One codebase for phone and admin web |
| State / routing | Riverpod, go_router | Testable, role-based redirects |
| Backend | **Supabase** (Postgres, Auth, Realtime, Storage, Edge Functions) | One service instead of Express + Postgres + 3 Firebase products |
| Access control | Postgres Row-Level Security | RBAC enforced in the database |
| Push notifications | Firebase Cloud Messaging (FCM) | Only Firebase product kept |
| Local reminders | flutter_local_notifications | Medication alarms work offline |
| Maps | Google Maps SDK (`google_maps_flutter`) | Free for mobile SDK usage |
| AI | Provider-agnostic Edge Function (Gemini default; OpenAI/Claude swappable) | Keeps API keys off the device, free tier |
| Localisation | `flutter_localizations` + ARB | English + Bahasa Melayu (Chinese/Tamil later) |
| CI | GitHub Actions | `flutter analyze` + `flutter test` |

## 3. Data Model (summary)

Full DDL lives in `supabase/migrations/`.

- **Identity:** `profiles` (1:1 with `auth.users`, role, language, font scale), `senior_caregivers` (many-to-many with per-permission flags), `pairing_codes`, `consents` (PDPA), `device_tokens`, `audit_log`
- **Learning:** `courses`, `lessons`, `quiz_questions`, `enrollments`, `lesson_progress`
- **Health:** `medications`, `medication_schedules`, `dose_logs`, `checkins`, `sos_events`
- **Location:** `geofences`, `location_pings` (auto-purged after 30 days), `geofence_events`
- **Communication:** `conversations` (kind `direct` for family chat, `channel` for community), `conversation_members`, `messages`, `user_blocks`, `reports`, `ai_sessions`, `ai_messages`

## 4. Sprints

Each sprint ends with a deliverables report and a stop for review.

| # | Sprint | Key deliverables |
|---|--------|------------------|
| 0 | **Foundation** | Repo, Flutter app (Android/iOS/Web), senior-friendly design system, EN/BM localisation, routing shell, full Supabase schema + RLS + seed, CI |
| 1 | **Auth & Pairing** | Sign-up/in (email + phone OTP), role onboarding, caregiver↔senior pairing by 6-digit code/QR, PDPA consent screens |
| 2 | **Health & Safety** | Medications + schedules, local reminders, dose check-in, caregiver adherence view, SOS (hold-to-trigger, cancel window, push + call buttons), daily "I'm OK" check-in with missed-check-in alert |
| 3 | **Geofencing & Map** | Opt-in location sharing, live caregiver map, safe zones, enter/exit detection, alerts, 30-day retention |
| 4 | **Learning** | Course catalogue, large-text lesson player with TTS, quizzes, progress, badges, seeded courses (Device Basics, Scam Safety, WhatsApp, Online Banking, plus Booking a Ride and Groceries Online from the proposal's everyday needs) |
| 5 | **AI** | Emotional-support companion, "Is this a scam?" checker, course helper; guardrails (no medical advice, distress → Befrienders hotline + caregiver alert), rate limits |
| 5.5 | **AI friend extensions** | Talk or type (speech input, replies read aloud), Memory book (guided life-story sessions, stories the senior can share with chosen family), nudges toward family (call now; message after Sprint 6). Plan: `docs/sprints/SPRINT_5_5_PLAN.md`, report: `SPRINT_5_5.md` |
| 5.6 | **Reliable AI friend and memory notes** | Gemini retries, Speak fixed, "Remember more", memory notes found by fixed rules (no health claims). Plan: `docs/sprints/SPRINT_5_6_PLAN.md`, report: `SPRINT_5_6.md` |
| 5.7 | **Mascot** | Kuro, a black cat with gold glasses, replaces Oyen and gives the AI friend and the courses one face: poses for waving, listening, thinking, teaching, cheering and encouraging. Decoration only. Plan: `docs/sprints/SPRINT_5_7_PLAN.md`, report: `SPRINT_5_7.md` |
| 6 | **Messaging** | Family 1:1 chat, interest channels ("Groups"), realtime, unread badges, report/block, moderation queue. Plan: `docs/sprints/SPRINT_6_PLAN.md`, report: `SPRINT_6.md` |
| 6.1 | **Friends and live chat details** | Friend requests between older people (accept before any private chat), typing indicator, Sent / Delivered / Seen, a Messages inbox. Plan: `docs/sprints/SPRINT_6_1_PLAN.md`, report: `SPRINT_6_1.md` |
| 7 | **Admin Web** | Dashboard analytics, user management, course CMS, moderation tools, audit log viewer. Admins see totals, never health, places or AI friend chats. Plan: `docs/sprints/SPRINT_7_PLAN.md`, report: `SPRINT_7.md` |
| 8 | **Integration & QA** | Accessibility pass (font scale, contrast, TTS), BM translations, unit/widget/integration tests, demo data, user/caregiver/admin guides, APK build |

### Team mapping (for parallel human work)

Sprints above are the build order. When the team works in parallel, each member
owns their module across sprints:

| Member | Module | Sprints |
|--------|--------|---------|
| Luqmaan Hyder Bhat | Admin & Auth; AI friend extensions; mascot; friends | 1, 5.5–5.7, 6.1, 7 |
| Parisa Abbas | Health Tracker | 2 |
| Raza Momin | Geofencing & Map | 3 |
| Leena Khan | Courses & Learning | 4 |
| Numaan Hussain Suhaff | AI & Communications | 5, 6 |

## 5. Delivery (replaces v1 Phases 4–5)

- Signed Android APK + Flutter Web admin build
- Demo Supabase project with seeded senior/caregiver/admin accounts
- Small informal usability test (5–8 seniors from family/community); formal studies only with ethics approval
- Documentation: setup guide, user guide, caregiver guide, admin guide, API/schema reference

App Store / Play Store publishing, marketing and public launch are out of scope
for the course and listed as future work.

## 6. Risks

| Risk | Mitigation |
|------|-----------|
| Background location drains battery / killed by OEM | Significant-change mode, configurable interval, foreground service on Android |
| Seniors struggle with UI | Design system with ≥18sp text, ≥56dp targets, one action per screen, early testing |
| AI cost or unsafe replies | Free-tier model, server-side rate limits, system-prompt guardrails, crisis keyword handling |
| Privacy (PDPA 2010) | Explicit per-feature consent, RLS, location purge, no AI training on user data |
| Scope creep | Sprint boundaries; extras go to the backlog |

## Changes from v1

1. Backend consolidated to Supabase (+ FCM); Express, Firebase Auth/RTDB/Storage removed.
2. Admin dashboard is Flutter Web, not a mobile screen.
3. Added: family 1:1 chat, daily "I'm OK" check-in, scam checker, caregiver pairing + PDPA consent, AI safety guardrails.
4. SOS uses push + native call buttons instead of paid SMS gateway.
5. Schema corrected (join tables, no password hash, separated schedules and dose logs, new tables for SOS/check-ins/consents/audit).
6. Store submission, marketing and public launch replaced with academic delivery; GDPR dropped (PDPA applies).
7. Sprint table fixed (9 sprints, consistent numbering).
