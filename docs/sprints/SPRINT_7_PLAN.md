# Sprint 7: Admin web (plan)

**Status:** Approved and built, 21 Dec 2026. Report: [`SPRINT_7.md`](SPRINT_7.md).
**Placed:** 8 to 21 Apr 2027 (two weeks), after Sprint 6.1.
**Owner:** Luqmaan
**Builds on:** Sprint 1 (roles, audit log), Sprint 4 (courses), Sprint 6 (reports and moderation queue), Sprint 6.1 (friends)

## Why this sprint

The admin console has four sections, and three of them still say "Coming in Sprint 7". Only the moderation queue from Sprint 6 works. This sprint fills in the rest, so an admin can see how the app is used, look after accounts, edit the courses, and check what every admin has done.

## Link to the proposal

The proposal's **Users and Admin Module** lists:

| Proposal | This sprint |
|----------|-------------|
| "a dashboard responsible for account management, account functions, platform functions ensuring activity stays within acceptable use" | Users section, moderation, suspension |
| "Implement different user accounts" | Roles (senior, caregiver, admin) shown and managed in Users |
| "Manage senior accounts" | Users section: find, view, suspend |
| "Manage senior interaction" | Moderation queue (Sprint 6) plus a user's report history and group bans |
| "Managing courses and lessons" | Courses section (the course editor) |
| "Utilize the dashboard for statistics" and, under Expected Outcomes, "An admin dashboard that presents analytics overview on platform usage" | Dashboard section |

The implementation plan adds an **audit log viewer**, which the proposal's "acceptable use" duty needs: admins are also checked.

## Privacy rule for the whole console

Admins look after the platform. They don't need to read people's private lives. So the console **never shows**:

- private chat messages (family or friends), except a message someone reported, which the queue already shows;
- AI friend conversations or memory book stories;
- medicines, check-in details or locations of a named person.

The dashboard shows **totals only**. A total below 5 is shown as "fewer than 5", so a small number can't point to one person. This follows PDPA 2010's data minimisation and the consent screens from Sprint 1, which never told seniors an admin could read these things.

## 1. Dashboard

Real figures from the database, worked out by one admin-only database function (`admin_stats`). No figure is made up or estimated.

**Top row (four numbers):**

| Figure | Source |
|--------|--------|
| Seniors / caregivers / admins | `profiles.role` |
| Active in the last 7 days | last sign-in (`auth.users.last_sign_in_at`) |
| Lessons completed in the last 30 days | `lesson_progress` |
| Open reports | `reports` where status is `open` |

Each number shows what it compares to ("+3 vs previous 7 days").

**One main chart:** people active each week, last 12 weeks (line).

**Below it, smaller lists:**

- **Courses:** each course with how many people started it, finished it, and the average quiz score.
- **Safety, last 30 days:** SOS raised, missed "I'm OK" check-ins, safe-zone alerts, AI friend support alerts. Totals only; the names stay with the families.
- **Community, last 30 days:** messages sent in groups and in private chats (counts only), new friendships, reports opened and closed.

A note under the dashboard says when it was worked out, with a **Refresh** button.

## 2. Users

- **Search** by name, phone or email, and filter by role and by "suspended".
- A table (one column per field on a wide screen, a list on a narrow one): name, role, joined, last active, status.
- **A person's page:** name, role, phone, language, joined, last active; who they are linked to (caregivers and seniors) and since when; reports made about them and their outcome; group bans. No health, location or chat content (see the privacy rule).

**Actions** (each asks first, needs a reason of 5 to 300 characters, and goes in the audit log):

| Action | Rule |
|--------|------|
| **Suspend** / **Lift suspension** | An admin can't suspend themself |
| **Make admin** / **Remove admin** | An admin can't remove their own admin role, and the last admin can't be removed |
| **Change senior ↔ caregiver** | For a person who picked the wrong role at sign-up; only before they are linked to anyone |

Admins do **not** edit a person's name, phone or settings. People change those themselves.

### What suspension does

A suspended person can still use everything that keeps them safe: **SOS, "I'm OK" check-in, medicines, reminders and their family chat**. They can't:

- write in groups;
- send or accept friend requests, or message friends;
- use the AI friend or the scam checker (to stop misuse of the free AI quota).

These rules are enforced in the database, not only hidden in the app. The app shows a calm notice on the affected screens: "Your account is paused for group chats and friends. Your family chat, SOS and medicines still work. Contact Babushka support to ask why."

## 3. Courses (course editor)

The admin RLS rules from Sprint 0 already allow admins to write courses, lessons and quiz questions. This sprint builds the screens.

- **Course list:** title, category, number of lessons, published or draft, and **New course**.
- **Course details:** title and summary in **English and Bahasa Melayu side by side**; category, difficulty, minutes, icon; **Publish** / **Unpublish**.
- **Lessons:** add, edit, move up / move down (buttons, not drag), delete. The lesson body uses the same small Markdown the lesson player already reads (paragraphs, lists, **bold**), with a **Preview** that renders it exactly as a senior would see it, at Large text.
- **Quiz:** 2 to 5 options per question, pick the right answer, optional explanation, in both languages.

**Rules:**

- English is required (as in the schema); a course can't be published while any lesson or question is missing its Malay text. The editor lists what is missing.
- A course or lesson that people have already started can't be deleted (their progress would disappear). It can be unpublished instead.
- Every save, publish and delete goes in the audit log.
- No pictures or video yet. `media_url` stays unused; uploading needs Supabase Storage and a size and safety check, which is future work.

## 4. Moderation

The Sprint 6 queue stays and gains:

- filters: **Open**, **Decided**, **All**;
- **Group bans:** a list of people stopped from writing in groups, with **Lift ban** (asks first, reason, audit log);
- a link from each report to the person's page in Users.

AI friend conversations are **not** reviewed by admins (see the privacy rule). The dashboard shows only how many support alerts the AI safety checks raised. The Sprint 7 placeholder text that promised "AI conversations flagged by the safety checks" is corrected.

## 5. Audit log

A fifth section, read-only:

- newest first, 50 per page, with **Older** / **Newer**;
- filter by action type, by who did it, and by date range;
- each entry: when, who (name and role), what ("Suspended Mak Siti", "Published lesson 3 of Staying safe from scams"), and the reason;
- nobody, including admins, can edit or delete audit entries. The database already allows only reads; a test proves it.

## Security and data checks

- Every admin function starts by checking `is_admin()`; a suspended admin is not an admin (already true since Sprint 0).
- Role and suspension changes go only through the new functions, which need a reason and write the audit log. The Sprint 0 guard trigger stays.
- Course text is checked in the database: English present, lengths limited, quiz answer index inside the options.
- Database tests: a senior, a caregiver and a suspended admin each try every admin function and are refused; self-suspension, removing the last admin and deleting a started course are refused; suspension blocks group posts, friend requests and the AI friend but not SOS, check-in or family chat; totals below 5 come back as "fewer than 5".

## Admin UX choices

The console runs as Flutter Web on a laptop, so it may use desktop density (the senior UX skill allows this). It still:

- has labelled navigation (icon and word);
- asks before every change that affects a person or published course, and says what will happen;
- shows status with an icon and a word, never colour alone;
- works in English and Bahasa Melayu;
- works with a keyboard (tab order, Enter to confirm).

## Honest limits

- "Active" means signed in. The app doesn't record every screen a person opens, and this sprint won't start.
- Figures are worked out when the admin opens or refreshes the dashboard, not live.
- There are no pictures or videos in lessons yet.

## Tasks

| ID | Task | Depends on |
|----|------|-----------|
| S7-T01 | Migration: `admin_stats`, user search and details, suspend / role functions with reasons, suspension rules, course save checks and audit, audit log reader; database tests | Sprint 6.1 |
| S7-T02 | Backend: admin functions (Supabase and fake) | T01 |
| S7-T03 | Dashboard section | T02 |
| S7-T04 | Users section and a person's page | T02 |
| S7-T05 | Course editor with preview | T02 |
| S7-T06 | Moderation additions and the Audit log section | T02 |
| S7-T07 | Paused-account notice on senior and caregiver screens | T02 |
| S7-T08 | Sprint 7 widget tests | T03 to T07 |
| S7-T09 | Sprint 7 report, schedule and implementation plan update | T08 |

## Decided

Decided by Luqmaan on 21 Dec 2026:

1. **AI friend conversations:** never shown to admins. The dashboard counts support alerts only.
2. **What suspension blocks:** groups, friends and the AI friend and scam checker. SOS, check-in, medicines, reminders and family chat keep working.
3. **Who can make admins:** any admin, from Users, with a reason and an audit entry. Nobody can remove their own admin role, and the last admin can't be removed.
4. **Owner and dates:** Luqmaan, 8 to 21 Apr 2027, as in the schedule.
