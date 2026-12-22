# Sprint 6: Messaging (report)

**Date:** 19 December 2026  **Status:** Built and tested. Before the demo, try a family chat between two real phones (see "Still to check").
**Owner:** Numaan  **Plan:** [`SPRINT_6_PLAN.md`](SPRINT_6_PLAN.md)

This sprint builds the proposal's **Module D, AI Messaging and Communications**: "communication channels for the elderly to socialise with each other", and the objective "help elderly connect with friends and family". Family members chat one to one. Older people chat in topic groups. Both have reporting, blocking and an admin moderation queue.

## Deliverables

| # | Deliverable | Where |
|---|-------------|-------|
| 1 | **Database rules.** One migration. A trigger cleans every message: it removes control characters, trims spaces and limits blank lines, then refuses empty text or text over 1,000 characters. Other rules: at most 30 messages a minute, no messages between blocked people, and no messages from someone banned from a group. Each refusal has its own error code, so the app can say what went wrong. Removing a message keeps its words for the admin only. Functions return the inbox (last message, unread count, whether she can write), the groups list, the people in a chat, and the moderation queue. | `supabase/migrations/20261219000013_messaging.sql` |
| 2 | **Access fixes found while building.** Before this sprint, a member could edit their own membership row and make themself a moderator, and an author could rewrite a sent message. Both policies are gone. The admin no longer reads family chats, only groups. Joining is limited to older people (and the admin), to public groups, and never as moderator. | same migration |
| 3 | **Family chat (senior).** The Family chat tile opens one card per linked family member with the last message, its time, and "2 new messages" as an icon and words. The chat screen has large bubbles with name and time, a large text box, Speak, and Send. New messages appear without refreshing (Supabase Realtime). If sending fails, the message stays with "Not sent. Tap to try again." With no family linked yet, the page offers "Show my family code". | `features/chat/family_chat_screen.dart`, `chat_screen.dart` |
| 4 | **Family chat (caregiver).** A "Chat with Mak Siti" card on the senior's page, with the unread count or last message, opens the same chat screen. | `caregiver_senior_screen.dart` |
| 5 | **Groups.** A Groups card on the senior home shows the unread total. The Groups page lists the groups she is in, then the others with a description, member count and a **Join this group** button. Each group has a safety notice ("Never share codes, passwords or bank details") and a **Leave this group** button that asks first. People show the name they chose at sign-up, never a phone number. Opening a group she hasn't joined shows Join, and a group that no longer exists says so. | `groups_screen.dart`, `chat_screen.dart` |
| 6 | **Message options.** Tapping a message (no holding or swiping) opens Copy and, for her own messages, Remove. In groups it also offers Report and Block. Report asks for a reason from four choices with an optional note, then offers Block. Moderators can be reported but not blocked. **People you blocked** is on the Groups page, with Unblock. | `chat_screen.dart`, `report_sheet.dart`, `blocked_people_screen.dart` |
| 7 | **Moderation queue (admin web).** Each report shows who reported, who wrote it, the words (kept even after removal), the group and the reason. There are three buttons: **Remove message**, **Remove and stop them writing in groups**, and **Dismiss, nothing wrong**. Each action is written to the audit log. | `features/admin/moderation_queue.dart`, `admin_shell_screen.dart` |
| 8 | **Sprint 5.5 items finished.** The AI friend's nudge now has **Send Aminah a message**, which opens the family chat with a draft she can change. A caregiver can **Reply in Family chat** to a shared story. | `nudge_card.dart`, `shared_stories.dart` |
| 9 | **Honest limits on screen.** The family chat says "Babushka can't send notifications yet. Aminah sees your message the next time they open the app." Without a server, the tiles open the "Needs an account" page. | `chat_screen.dart` |

## Changes from the plan

- **The four demo channels from Sprint 0's seed are used.** The plan suggested five new starter channels, but `seed.sql` already has Health & wellbeing, Phone & tech tips, Hobbies & recipes and Faith & community, with the admin as moderator. On a real server the admin creates channels.
- **Called "Groups" on screen.** It's a plainer word than "channels" or "community".
- **Report and Block are in groups only.** In a family chat both people are linked by the senior's own code, so removing the link (Sprint 1) is the way out. That keeps a scary "Block your daughter" button off a family screen.
- **People you blocked is on the Groups page**, where blocking happens, not in Settings.
- **Full names, not first names.** Cutting "Mak Siti" down to "Mak" would be wrong.
- **No push notifications.** The proposal doesn't promise them, and they need Firebase. The chat says so (deliverable 9).

## Tests

| Kind | What | Result |
|------|------|--------|
| Database (new, `messaging_test.sql`) | Clean-up and length rules, rate limit, block and ban refusals with their codes, only linked family can open a chat, non-members can't read, the admin can't read family chats, the moderator hole closed, unread counts, join rules (seniors only, never as moderator), leave rules, report rules, Remove keeps the words for the admin, a ban stops writing, the moderation action is in the audit log | 49 pass |
| Database, whole suite on a new empty database | All earlier test files with this migration | 230 pass |
| Widget (new, `messaging_test.dart`) | Family chat list and chat, unread then read, a message arriving live, retry after a failed send, removing her own message, the caregiver's chat, a removed link, nobody linked, the nudge draft and story reply, join, write and leave a group, Join on an unjoined group, a missing group, report then block then unblock, a moderator can't be blocked, a ban, the moderation queue, no overflow at 360dp Extra large in EN and MS, and the tap-target, label and contrast checks | 19 pass |
| Whole Flutter suite | Including the earlier overflow matrix | 292 pass; `flutter analyze` clean |
| In a browser (web build, 412 × 915, local Supabase, demo senior) | Family chat list, sending to Aminah, Aminah's reply arriving without a refresh, the Groups card count, a group chat, reporting a message, and the report in `moderation_queue()` read as the admin. The test rows were deleted afterwards. | As expected |

## Still to check

- **Two real phones.** Realtime was checked in a browser against a local server. Before the demo, send messages between two Android phones on the shared server.
- **The moderation queue on screen.** It was tested in widget tests and read from the database as the admin, but not clicked through in a browser, because the demo admin account hasn't accepted the privacy notice yet. Do this once when preparing the demo.

## Next

Sprint 6.1 (Luqmaan) adds friend requests between older people, typing indicators, and Sent / Delivered / Seen. Plan: [`SPRINT_6_1_PLAN.md`](SPRINT_6_1_PLAN.md).
