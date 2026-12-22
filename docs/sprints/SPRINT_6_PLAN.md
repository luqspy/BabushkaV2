# Sprint 6: Messaging (plan)

**Status:** Approved and built 19 Dec 2026 (see [`SPRINT_6.md`](SPRINT_6.md))
**Placed:** after Sprint 5.7. Scheduled 18 to 31 Mar 2027 (two weeks).
**Owner:** Numaan (AI and Communications module)
**Builds on:** Sprint 0 (communication tables), Sprint 1 (senior and caregiver links), Sprint 5.5 (nudges toward family, shared stories)
**Followed by:** Sprint 6.1, friends and live chat details ([`SPRINT_6_1_PLAN.md`](SPRINT_6_1_PLAN.md))

## Link to the proposal

The proposal (`CAT304_ExtendedProposal_Group42.pdf`) promises:

- Objective: "Help elderly connect with friends and family".
- Module D, AI Messaging and Communications: "Communication channels for the elderly to socialise with each other".
- Uniqueness: "Social Communication", the ability "to interact with like-folks though the application's communication features".
- The comparison table counts "community channels" and "connecting elderly with each other" as what other apps lack.

The implementation plan (v2) turns this into: family 1:1 chat, interest channels, realtime, unread badges, report and block, and a moderation queue.

## What already exists

- Tables from Sprint 0: `conversations` (`direct` or `channel`), `conversation_members` (with `last_read_at`), `messages`, `user_blocks`, `reports`, with row-level security.
- `get_or_create_direct_conversation`: only allows a chat between a linked senior and caregiver.
- `messages` is already in the realtime publication.
- The senior home has a **Family chat** tile that opens a "coming in Sprint 6" page.
- Sprint 5.5 left two items for this sprint: the nudge button **Send Aminah a message**, and family replying in words to a shared story.

## Deliverables

| # | What |
|---|------|
| 1 | **Family chat (senior).** The Family chat tile opens a list of her linked family, each with the last message, time and an unread count. Tapping one opens the chat. |
| 2 | **Family chat (caregiver).** A **Chat** card on the senior's page, and the same chat screen. |
| 3 | **Chat screen.** Large bubbles with name and time, a big text box, **Speak** to dictate (the Sprint 5.5 button), and **Send**. New messages appear at once via Supabase Realtime. Tapping a message opens a sheet: **Copy**, **Report**. No long-press or swipe needed. |
| 4 | **Unread badges.** The count shows on the Family chat tile and in the list as a number and a word ("2 new"), never colour alone. Opening a chat marks it read (`last_read_at`). |
| 5 | **Interest channels.** A **Community** page: a short list of channels made by the admin (for example health, cooking, phone help, gardening), each with a plain description. She can **Join** and **Leave**. Channel messages show the name each person chose (built as **Groups**, reached from a Groups card on the home screen). |
| 6 | **Report and block.** **Report** a group message (reason picked from a short list, plus optional words). **Block** a person: their messages are hidden from her and they can't message her. Unblock from People you blocked, on the Groups page. Moderators can be reported but not blocked. |
| 7 | **Moderation queue.** Reports land in a queue on the admin web, with the message, who reported it and why, and **Remove message**, **Dismiss** and **Block from channels**. Channel moderators can remove a message in that channel. The full admin tools come in Sprint 7. |
| 8 | **Sprint 5.5 items.** The nudge card's **Send Aminah a message** opens Family chat with a short draft that she edits and sends herself; the AI never sends anything. On a shared story, family can **Reply**, which sends a chat message quoting the story title. |
| 9 | **Tests.** Widget tests for every screen (overflow at all text sizes, EN and BM, tap targets, contrast), database tests for every rule below, and the fake backend extended. |

## Rules enforced in the database

- Only members of a conversation can read or send in it (exists).
- A direct chat can only be started between linked family (exists). Sprint 6.1 adds accepted friends.
- No message can be sent to or from someone who has blocked the sender, in either direction.
- Channel messages are hidden from anyone who blocked the sender.
- Message text is trimmed, must have 1 to 1,000 characters, and control characters are removed by a trigger. The app shows messages as plain text, so nothing in a message can run as code.
- At most 30 messages a minute per person, so a stuck button or a spammer can't flood a channel.
- Reports can only be read by the reporter and the admin. Removing a message keeps it for the admin's record but shows "Message removed" to everyone else.

## Senior UX choices

- Everything has a visible button. Tapping a message (not holding it) opens the actions.
- No message disappears on a timer. The text box keeps a draft if she leaves the screen.
- "Sending…" and "Not sent, tap to try again" are written in words, with an icon.
- Channels show the name each person chose, never phone numbers.
- At Extra large text the bubbles take the full width and the time moves under the name.

## Honest limits

- **No push notifications.** Firebase Cloud Messaging is still not connected (see Sprint 2). New messages show at once while the app is open, and the unread counts are waiting when it opens. The app never claims a notification was sent.
- **No pictures, voice notes or video calls.** Text only. Calling stays with the phone's dialler (the Call buttons from Sprint 2).
- **Channel content:** the starter channels have names and descriptions only. No made-up messages or members.

## Tasks

| ID | Task | Depends on |
|----|------|-----------|
| S6-T01 | Migration: block and rate rules, text clean-up trigger, unread counts function, channel functions (the four seed channels are used), moderation actions | |
| S6-T02 | Backend: chat models, realtime message stream, send, mark read, report, block (Supabase and fake) | T01 |
| S6-T03 | Family chat list and chat screen (senior) | T02 |
| S6-T04 | Family chat for caregivers | T03 |
| S6-T05 | Community channels: list, join, leave, channel chat | T03 |
| S6-T06 | Report, block, People you blocked, moderation queue on the admin web | T02 |
| S6-T07 | Unread badges; Sprint 5.5 message nudge and story reply; routes | T03 |
| S6-T08 | Sprint 6 widget, database and function tests | T03–T07 |
| S6-T09 | Sprint 6 report, setup guide, schedule and implementation plan update | T08 |

## Decisions (19 Dec 2026)

1. **Channels.** The four demo channels already in `supabase/seed.sql` since Sprint 0 are used (Health & wellbeing, Phone & tech tips, Hobbies & recipes, Faith & community), so no new ones were added. On a real server the admin makes them. In the app they are called **Groups**, a plainer word.
2. **Who moderates.** The admin only for now (the seed makes the admin a moderator of each channel). Volunteer moderators come later.
3. **Changes made while building** (see the report): Report and Block are offered in groups only, not in family chat; People you blocked is on the Groups page rather than in Settings; channels show the name each person chose at sign-up (never a phone number), since splitting a name like "Mak Siti" into a first name gives the wrong word.
