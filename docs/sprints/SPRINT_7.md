# Sprint 7: Admin web (report)

**Date:** 21 December 2026  **Status:** Built and tested, including a live check in a browser as a signed-in admin.
**Owner:** Luqmaan  **Plan:** [`SPRINT_7_PLAN.md`](SPRINT_7_PLAN.md)

The proposal's admin module asks for "dashboard and analytics", "user management", "content management" for courses, and moderation. Before this sprint the console had four sections and only the moderation queue worked. Now an admin can see how the app is used, look after accounts, write and publish courses in both languages, deal with reports and group bans, and read what every admin has done.

## Decided before building (21 December)

- **Admins never read AI friend conversations.** The dashboard shows how many support alerts were raised, never who raised them or what was said.
- **Pausing an account** closes groups, friends, the AI friend and the scam checker. SOS, check-in, medicines, reminders and family chat keep working. The database enforces this, not only the app.
- **Any admin can make another admin**, with a reason that goes in the audit log. Nobody can remove their own admin role, and the last admin can't be removed.

## Deliverables

| # | Deliverable | Where |
|---|-------------|-------|
| 1 | **Admins see less private data.** In the database, admins can no longer read medicines, doses, check-ins, locations, safe zones, support alerts or flagged AI friend messages. They see profiles only. | `supabase/migrations/20261221000015_admin.sql` |
| 2 | **Dashboard.** People by role and how many are paused, people active in the last 7 days and lessons finished in the last 30, each against the period before, and reports waiting. A line chart of people active each week for 12 weeks, with a hover and tap readout, a "Show the numbers" table and a screen-reader summary. Per course: started, finished and average quiz score. Safety and community totals for 30 days. Any total from 1 to 4 shows as "fewer than 5", and a week like that is a hollow dot not joined to the line. | `admin_stats()`; `features/admin/admin_dashboard.dart` |
| 3 | **Users.** Search by name, email or phone digits, filter by role or paused. A person's page shows their details, who they're linked to, reports about them and their group ban. Actions are Pause / Lift the pause, Make admin / Remove admin, and Change to family member / senior (only before any link or friendship). Each one asks for a reason of 5 to 300 characters. All are disabled on your own account. | `admin_find_users`, `admin_user_details`, `admin_set_suspended`, `admin_set_role`; `admin_users.dart`, `admin_person_screen.dart` |
| 4 | **Pausing, enforced.** A paused person can't post in groups, send or accept friend requests, write in friend chats, or use the AI friend and scam checker (error `BB007`; the AI function answers `paused`). Family chat is untouched. Role and pause changes only happen inside the admin functions; a direct update is refused. | migration; `supabase/functions/ai/index.ts` |
| 5 | **Paused notice.** On the senior home, Friends, Groups, AI friend, scam checker and memory book: "Your account is paused", saying first what still works. A closed group or friend chat says why. | `core/widgets/paused_notice.dart`, `chat_screen.dart` |
| 6 | **Course editor.** Create a draft, edit the title and summary in English and Malay side by side, topic, minutes, difficulty and picture. Add, edit, move and delete lessons. The lesson editor has the text in both languages, a preview that uses the lesson screen's own blocks at Large text, and up to 10 quiz questions of 2 to 5 answers. A course can only be published with at least one lesson and every Malay text filled in; the missing ones are listed. A started course or lesson can't be deleted. Every change is audited. | `admin_save_course`, `admin_save_lesson`, and the rest; `admin_courses.dart`, `course_editor_screen.dart`, `lesson_editor_screen.dart`, `bilingual_field.dart` |
| 7 | **Moderation additions.** Waiting / Dealt with / All filters, a link from each report to the person's page, and the list of people stopped from writing in groups, with Let them write in groups (a reason is asked). | `moderation_queue()` now gives `reported_id`; `admin_channel_bans`, `admin_lift_channel_ban`; `moderation_queue.dart` |
| 8 | **Audit log.** Newest first, 50 a page, filtered by what happened, who did it and dates, each entry in plain words with its reason. Nobody can change or delete an entry (a trigger refuses it). Entries about medicines, SOS, safe zones, location and check-ins are left out. | `admin_audit_log`, `admin_audit_filters`; `audit_log_view.dart` |
| 9 | **Console shell.** A labelled sidebar on wide screens (bottom bar below 800px), and each section explains it needs a signed-in admin in a preview build. The old "coming soon" pages are gone. | `admin_shell_screen.dart`, `router.dart` |

## Changes from the plan

- **"Active" means a recorded action**: a dose taken, a check-in, a finished lesson, a message sent, an AI friend request or an SOS. The plan said "signed in", but sign-in times only show the last one, not each day. Opening the app isn't recorded.
- **Safety shows check-ins made, and doses taken and missed**, instead of "missed check-ins", which the app doesn't store.
- **Admins lost access to health and location data** that earlier sprints had let them read. Nothing in the console needed it, and the dashboard only needs totals.
- **The course list hides small numbers too** ("Started by fewer than 5 people"), like the dashboard. Found during the live check.
- **Removing an admin makes them a family member account**, the role every admin starts from.

## Found during the live check

- **The selected item in the sidebar was unreadable** (green text on a green fill). It now uses the app's own selected colours, and the admin accessibility test now checks contrast too. With the old colours that check fails.
- **The course list said "Started by 1 person"**, which could point to one senior. Now masked in the database.
- **Filter chips said "seniors"** in lower case, and **"Minutes for the whole course" was cut off**. Both fixed.

## Tests

| Kind | What | Result |
|------|------|--------|
| Database (new, `admin_test.sql`) | Admins can't read health, location, alerts or AI messages; pausing (groups, friends, AI kept out; family chat kept); reasons; not on yourself; the last admin; role switch only without links; direct updates refused; stats and masking; course save, publish checks (lesson needed, Malay needed), delete refused once started, lesson move and delete; audit log can't be changed; audit reader leaves health entries out | 74 |
| Database (changed) | `ai_test.sql`: admins see no flagged AI messages and no support alerts. `messaging_test.sql`: the queue gives the reported person's id | 26 and 50 |
| Database, whole suite on a new empty database | All files | 363 pass |
| Widget (new, `admin_test.dart`) | Dashboard masking and the numbers table; search, pause with a reason (too short refused), lift; own account disabled; linked senior can't switch; last admin; write a course and lesson, Malay listed and Publish disabled; a full course publishes and seniors see it; move a lesson; a started course can't be deleted; lift a group ban and see it in the audit log; paused home, family chat still open, group closed, AI refused, friend request refused; no overflow at 800 and 1280 in Malay at Large text; tap-target, label and contrast checks | 17 pass |
| Whole Flutter suite | Old "planned feature" tests replaced | 328 pass; `flutter analyze` clean |
| In a browser (web build, 1280 × 850, local Supabase) | Signed in as a temporary admin: dashboard on real data (small totals hidden, weeks starting Monday in Malaysia time), users list and Mak Siti's page (no health or places shown; the role switch is refused because she is linked), course list and editor, audit log. Checked by SQL as the demo admin: 0 medicines and 0 support alerts visible. The temporary admin was deleted afterwards; the demo accounts weren't changed | As expected, after the fixes above |

## Still to check

- **The hosted server**: apply the migration there and repeat the live check.

## Next

Sprint 8 (whole team): integration and QA.
