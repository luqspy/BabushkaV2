# Sprint 6.1: Friends and live chat details (plan)

**Status:** Approved and built, 20 Dec 2026. Report: [`SPRINT_6_1.md`](SPRINT_6_1.md), which lists the changes from this plan.
**Placed:** after Sprint 6, once family chat works. 1 to 7 Apr 2027 (one week). Sprints 7 and 8 moved back one week.
**Owner:** Luqmaan
**Builds on:** Sprint 6 (chat screen, channels, report and block)

## Why this sprint

Sprint 6 lets older people talk to their family and meet others in interest channels. It doesn't yet let two of them become friends and talk privately. This sprint adds:

- friend requests that must be accepted before any private chat;
- a typing indicator;
- message status ("Sent", "Delivered", "Seen");
- an inbox of all private chats.

## Link to the proposal

The proposal promises "Communication channels for the elderly to socialise with each other", "connecting elderly with each other" and the ability "to interact with like-folks". A friend you have accepted is the safe version of that: people meet in an interest channel or in person, and only talk privately once both agree. This is a **detailed design of the promised communication module**, not new scope.

## 1. Friend requests

### Finding people

The proposal stresses that scammers target older people. An open directory where anyone can search the names of other older people would give a scammer a list of targets. So people are found in only two ways:

- **From a channel.** Tap a person's name on a channel message, then **Add friend**.
- **By phone number.** Type a friend's full phone number. If no one has that number, or that person doesn't accept requests by phone, the app says the same thing in both cases: "We couldn't send a request to this number." Nobody can find out who uses the app by trying numbers.

### Request states

- A request is `pending` until the other person picks **Accept** (`accepted`) or **Decline** (`declined`).
- The sender can **Cancel** a pending request.
- Either friend can **Remove friend**. **Block** from Sprint 6 also ends the friendship and turns down any pending request.
- After a decline, the sender is not told. The request just leaves both lists. The same person can't ask again for 30 days.
- At most 10 new requests a day per person, so nobody can send requests to everyone.

### Friends & Requests page

Three sections on one page, in this order:

1. **Asking to be your friend.** Each request shows the person's name, which channel you share (if any), and two large buttons, **Accept** and **Decline**. Decline asks first: "Decline Mary's request? Mary won't be told."
2. **Your friends.** Each friend has a **Message** button and a **More** button (Remove friend, Block, Report).
3. **Waiting for an answer.** Your sent requests, each with **Cancel**.

Each section header shows how many items it holds. Empty sections say what to do ("No requests right now").

### The messaging gate

The rule: **a private chat between two older people is only possible while their friendship is `accepted`.** It is enforced in four places:

| Layer | How |
|-------|-----|
| Starting a chat | `get_or_create_direct_conversation` allows linked family **or** accepted friends; anyone else gets an error |
| Sending | The `messages` insert policy checks, for a direct chat, that the other member is still linked family or an accepted friend and that neither has blocked the other |
| Realtime | Supabase Realtime uses the same row-level security, so a message stream only delivers rows she may read. Typing signals use a **private** Realtime channel, whose access policy checks membership and the friendship |
| App | The **Message** button only appears for friends. After **Remove friend**, the chat stays readable but the text box is replaced by "You are no longer friends, so you can't send messages here." |

## 2. Live chat details

Sprint 6 already makes new messages appear without refreshing. This sprint adds the following, in **every one-to-one chat**, family and friends alike, since both use the same chat screen.

### Typing indicator

- "Mary is typing…" under the last message, with three dots that fade in and out.
- The dots stay still when the phone asks for reduced motion; the words always show.
- The app sends a typing signal at most once every 2 seconds while she types. The indicator clears 5 seconds after the last signal, as soon as a message arrives, or when the other person leaves the chat or loses connection (Realtime Presence).
- Typing signals are never stored.

### Message status

| Status | Means | Shown as |
|--------|-------|----------|
| **Sending…** | not yet saved | clock icon + "Sending…" |
| **Sent** | saved on the server | one tick + "Sent" |
| **Delivered** | the other person's app has received it (it was open, or they have opened the app since) | two ticks + "Delivered" |
| **Seen** | the other person had the chat open and the message on screen | two ticks + "Seen 10:42" |

- The status shows only under her **latest** message, as WhatsApp and Instagram do, so the chat isn't covered in labels.
- Status is always an icon **and** a word, never colour alone.
- It is stored as two marks per person per chat, `last_delivered_at` and `last_read_at` (the second exists from Sprint 0). A message is Delivered or Seen when the other person's mark has reached it.
- Only the person themself can move their own marks forward, never back, through a database function that also checks membership and the friendship.
- Channels have no ticks and no typing indicator. With many members it would be noise.

### Inbox

The **Messages** page lists every private chat, family first, then friends:

- each with the name, the last message (one line, cut with "…"), the time, and an unread count ("3 new");
- unread chats in bold;
- newest first, updating live.

The senior home's chat tile becomes **Messages**. It opens this inbox, and the total unread count shows on the tile.

## 3. Security and data checks

- Every function checks `auth.uid()`. Logged-out users can do nothing.
- Nobody can read, send to, or change a conversation they are not a member of. Nobody can send as someone else, since `sender_id` must equal the signed-in user.
- Nobody can edit another person's message, delivery marks or read marks.
- Friend requests: only the receiver can accept or decline, and only the sender can cancel. Nobody can send a request to themself or to someone who blocked them.
- Message text gets the Sprint 6 clean-up: trimmed, 1 to 1,000 characters, control characters removed, shown as plain text.
- Database tests cover each rule, including a stranger, an ex-friend and a blocked person trying to read, send, start a chat, send a typing signal and move a read mark.

## Senior UX choices

- Accept and Decline are full-width, 64dp tall, with 16dp between them. Decline asks first.
- "Mary is typing…" is in words, not just dots.
- No swipe-to-delete or swipe-to-reply. Every action is a visible button.
- A friend's name is shown with a plain initial avatar. There are no profile photos yet.

## Honest limits

- **Delivered** means the app received it, not that the phone was notified. Push notifications are still not connected (Sprint 2 note).
- Read receipts are always on in this sprint. There is no setting to turn them off yet.

## Tasks

| ID | Task | Depends on |
|----|------|-----------|
| S6.1-T01 | Migration: `friendships`, request rules and limits, the friends-or-family gate on chats and messages, delivery marks, private Realtime channel policy | Sprint 6 |
| S6.1-T02 | Backend: friends, requests, typing signals, delivery and read marks (Supabase and fake) | T01 |
| S6.1-T03 | Friends & Requests page, Add friend from a channel and by phone number | T02 |
| S6.1-T04 | Typing indicator and message status in the chat screen | T02 |
| S6.1-T05 | Messages inbox; home tile renamed; routes | T03, T04 |
| S6.1-T06 | Sprint 6.1 widget and database tests | T03–T05 |
| S6.1-T07 | Sprint 6.1 report, schedule and implementation plan update | T06 |

## To decide

Decided by Luqmaan on 19 Dec 2026:

1. **How people find each other:** from a channel and by full phone number only, with no name search. A setting, "Who can send me friend requests", offers **People in my channels and people with my number** (default) or **Only people in my channels**.
2. **Who can have friends:** older people only. Caregivers already talk to their seniors through Family chat.
3. **Typing and status in family chat too:** yes, in every one-to-one chat.
4. **Owner:** Luqmaan.

5. **Dates:** 1 to 7 Apr 2027, confirmed 20 Dec 2026.
