# Sprint 6.1: Friends and live chat details (report)

**Date:** 20 December 2026  **Status:** Built and tested, including a live check between two signed-in seniors.
**Owner:** Luqmaan  **Plan:** [`SPRINT_6_1_PLAN.md`](SPRINT_6_1_PLAN.md)

This sprint is a detailed design of the proposal's communication module ("communication channels for the elderly to socialise with each other", "connecting elderly with each other"). Two older people can become friends, and only then talk privately. Every one-to-one chat (family and friends) now shows when the other person is typing, and whether her latest message was Sent, Delivered or Seen. A Messages page lists all her private chats.

## Deliverables

| # | Deliverable | Where |
|---|-------------|-------|
| 1 | **Friendships in the database.** A `friendships` table (pending, accepted, declined) that no one can write to directly. Every change goes through a function that checks who is signed in: send by user (only someone she shares a group with) or by full phone number, accept or decline (only the person asked), cancel (only the sender), remove. Asking someone who already asked you makes you friends. A request is refused for: herself, anyone who isn't an older person, a block either way, a number that doesn't take requests by phone, or a sender declined in the last 30 days. Phone requests that fail all get the same answer, so nobody can find out who uses the app by trying numbers. At most 10 requests a day (error `BB006`). Blocking someone ends the friendship. | `supabase/migrations/20261219000014_friends.sql` |
| 2 | **The messaging gate, in every layer.** A private chat between two people is allowed only while they are linked family or accepted friends, and neither has blocked the other (`may_message`). This is checked when a chat starts, on every message sent, on who may see the other member's row, on Delivered and Seen marks, and on joining the private typing room in Realtime. The app shows the matching reason when a chat is closed. | same migration; `chat_screen.dart` |
| 3 | **Delivered and Seen.** Each member has a delivered mark and a read mark. Only she can move her own marks, and only forward. Her app moves the delivered mark when it loads her inbox, and the read mark when the chat is open. | same migration; `chat_providers.dart` |
| 4 | **Typing.** A private Realtime room per chat (`typing:<chat id>`). The database decides who may join (`may_signal`), so an ex-friend or stranger is refused. Signals are never stored. Presence tells the app when the other person has left. | same migration; `supabase_backend.dart` |
| 5 | **Friends & requests page.** A safety notice, then three counted lists: Asking to be your friend (Accept, Decline, which asks first), Your friends (Message, More: Remove friend, Block, Report), and Waiting for an answer (Cancel request). Below them: Add a friend by phone number, and "Who can send you friend requests". Every result stays on screen until she closes it. | `features/chat/friends_screen.dart` |
| 6 | **Add a friend from a group.** Tapping someone's message in a group offers "Add Pak Ali as a friend". | `chat_screen.dart` |
| 7 | **In the chat.** "Pak Ali is typing…" in words, with three dots that fade (still when the phone asks for less motion), read out by screen readers as it appears. It goes after 5 seconds, when their message arrives, or when they leave. Under her latest message only: a tick and "Sent", two ticks and "Delivered", or two ticks and "Seen 10:42" in bold. Friend chats offer Report and Block on messages; family chats still don't. | `chat_screen.dart` |
| 8 | **Messages inbox.** The home tile is now **Messages**. It opens Friends & requests (with "1 person is asking to be your friend"), then Family, then Friends, each newest first with the last message, its time and the new-message count. | `features/chat/messages_screen.dart`, `initial_avatar.dart`, `router.dart` |

## Changes from the plan

- **The setting lives on the Friends page**, next to Add a friend, rather than in Settings. That's where she'll think about who can ask her.
- **"Groups" on screen**, as in Sprint 6, instead of "channels".
- **Previews are cut at 90 characters** on a word boundary, not at one line. At Extra large text one line holds two or three words.
- **Unread chats show "2 new messages" with an icon**, the Sprint 6 pattern, rather than bold text.
- **Sending…** uses Sprint 6's own sending bubble. The new status line shows once the message is saved.
- **A closed chat counts nothing as new**, and its read mark doesn't move, so an ex-friend can't learn when she reads.
- **Report and Block in friend chats too.** The plan put them on the Friends page only. A friend is someone she met recently, so the same safety tools as groups apply.
- **An extra helper, `is_senior`,** so the rules "older people only" read the same everywhere.

## Found during the live check

The typing signal was never sent from the app. The Realtime library writes into the payload map it is given, and the app passed a constant map, so it threw and the error was swallowed. The app now passes a new map. It also sends only once the private room has joined; before that, the library would fall back to a public REST broadcast that the other person's private room never hears.

## Tests

| Kind | What | Result |
|------|------|--------|
| Database (new, `friends_test.sql`) | Asking from a group and by phone, the same answer for unknown and closed numbers, asking back accepts, decline and the 30-day wait, cancel, remove, block ends a friendship, the daily limit, the gate on starting and sending, member visibility, Delivered and Seen marks (only forward, only her own, not in a closed chat), the typing room for friends, an ex-friend, a stranger and a caregiver | 57 pass |
| Database, whole suite on a new empty database | All files with both Sprint 6 migrations | 287 pass |
| Widget (new, `friends_test.dart`) | Accept then chat, Decline asks first, add from a group then cancel, by phone (sent, unknown, closed), the setting, the daily limit, no chat without a friendship, remove keeps the chat readable, block ends the friendship, Report and Block in friend chats only, Sent → Delivered → Seen under the latest message, the app marking Delivered, typing showing and clearing three ways, sending at most every 2 seconds, an ex-friend's typing ignored, reduced motion and the screen-reader label, no overflow at 360dp Extra large in EN and MS, and the tap-target, label and contrast checks | 20 pass |
| Whole Flutter suite | Including the earlier matrices; tests for "Family chat" now look for "Messages" | 312 pass; `flutter analyze` clean |
| In a browser (web build, 412 × 915, local Supabase, two seniors on two origins) | A test senior asked Mak Siti by phone; the request appeared on her Messages page without a refresh; she accepted and wrote; her message went Sent → Delivered (when he opened his inbox) → Seen (when he opened the chat); "Pak Ali is typing…" appeared and cleared after 5 seconds; when he removed her as a friend her chat closed by itself, and Realtime then refused him the typing room ("Unauthorized"). The test account and rows were deleted afterwards. | As expected, after the fix above |

## Still to check

- **Two real phones**, as for Sprint 6: friend requests, typing and Seen between two Android phones on the shared server.

## Next

Sprint 7 (Luqmaan): the admin web.
