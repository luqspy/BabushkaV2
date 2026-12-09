# Screen patterns by feature

Read only the sections you need.

## Contents
1. Senior home
2. SOS
3. Medication reminders and dose check-in
4. "I'm OK" daily check-in
5. Pairing (code, QR) and permissions
6. Onboarding, sign-in, consent (PDPA)
7. Courses, lessons, quizzes
8. Family chat and community channels
9. AI companion and "Is this a scam?"
10. Map, location sharing, geofences
11. Caregiver dashboard
12. Settings
13. Forms and errors
14. Admin web console

---

## 1. Senior home
- A grid of six or fewer big tiles. Each tile has an icon and a label, and the label is required.
- Put the most important item top-left. Today's urgent item (a due dose, a missed check-in) goes in a banner above the grid. Don't add a seventh tile for it.
- Tiles are 2 columns on phones and 1 column when the text scale makes the effective width narrower than about 340dp. Rows grow to fit the tallest label (an `IntrinsicHeight` row). Avoid fixed aspect ratios.
- SOS is pinned to the bottom of the screen, outside the scroll area, and is always visible.
- Avoid a bottom navigation bar with several tabs for seniors. Use a home screen plus pushed screens, each with a large back button.

## 2. SOS
- **Trigger:** press and hold for 2 seconds. A fill or progress bar must show the hold. Letting go early cancels it.
  - A plain tap shows "Keep holding to call for help" and stays on screen.
  - Screen readers get an `onLongPress` semantic action.
  - Holding prevents pocket-dials. The visible progress shows the senior that something is happening.
- **After the trigger:** show a full-screen red state with a 10-second countdown ("Alerting Aminah in 10…") and a huge **Cancel** button. Then send the alert.
- **While active:** show who has been alerted. Offer large **Call Aminah** and **Call 999** buttons using the native dialler. Show "Your location was shared". Use a calm tone.
- **End:** the senior taps "I'm safe now", or a caregiver resolves it. Ask for confirmation before ending an active SOS.
- Don't play an alarm sound on the senior's phone by default, because it can cause panic. The caregiver's phone gets the alarm.

## 3. Medication reminders and dose check-in
- The reminder notification shows the pill name, dose and colour ("Metformin 500 mg — white pill"), with two actions: **Taken** and **Remind me in 10 min**.
- In the app, today's list is ordered by time. Each row has the time in large type, the medicine name, a coloured pill dot, a status icon and a status word, and a single **I took it** button (64dp).
- Allow undo for 5 seconds with a visible Undo button. After that, the senior can correct it from the history screen.
- Missed doses appear as "Missed" with a ⚠ icon, never in red alone. Don't scold.
- Caregivers see an adherence summary in words ("6 of 7 doses this week"), not just a chart.

## 4. "I'm OK" daily check-in
- One huge button on its own screen: **I'm OK today**. Mood (five faces) and a note are optional and come after the main action.
- After tapping, show a warm confirmation ("Thank you, Mak Siti. Aminah can see you're OK.") and a medium haptic.
- If the senior hasn't checked in, the home banner shows a gentle reminder by late morning. A missed check-in alerts the caregiver at a time they configure.

## 5. Pairing (code, QR) and permissions
- **Senior:** a "Link a family member" screen shows the 6-digit code in headlineMedium or larger, split into two groups of three (`482 913`), with a QR code below it. Show the countdown in words ("Valid for 14 more minutes"). Provide a **Share by WhatsApp** button.
- **Caregiver:** six separate large digit boxes with a numeric keyboard, auto-advance between boxes, and paste support. Show an error that says what to do next ("That code didn't work. Ask Mak Siti for a new one.").
- **Permissions:** after linking, the senior sees one card per permission (Health, Location, Alerts). Each card has a plain sentence explaining what the caregiver will see and a large switch. Location is off by default. Changes take effect immediately and are reversible.

## 6. Onboarding, sign-in, consent (PDPA)
- One question per screen. Show progress as "Step 2 of 4" in words.
- Phone-number sign-in is preferred. The OTP screen explains: "We sent a 6-digit code by SMS. **Never share it with anyone** — Babushka will never ask for it by phone."
- Ask for permissions (notifications, location) just in time, at the point of use. Show a pre-prompt screen that explains why before the system dialog appears.
- Caregiver-assisted setup is a first-class path. The caregiver can create the account and hand the phone over.
- Consent is plain language with a summary of three bullet points. The full text sits behind "Read more". **Agree** and **Not now** carry equal visual weight, so the senior isn't steered toward agreeing.

## 7. Courses, lessons, quizzes
- **Course list:** large cards with an icon, the title, an estimated time ("About 15 minutes") and progress as "2 of 3 lessons done".
- **Lesson:** one idea per screen in bodyLarge. Steps are numbered lists. Bold only the key action. There's a **Read aloud** button (TTS) near the top, and Back and Next buttons at the bottom with labels, not just arrows.
- **Quiz:** one question per screen. Answers are full-width buttons, not radio dots.
  - Feedback is instant, with icon, colour and word together ("✓ Correct — real police never ask you to move money").
  - A wrong answer shows the explanation and lets the senior try again. No timers, and no points lost.
- **Scam content:** use real Malaysian examples (Macau scam calls, fake LHDN, parcel SMS). Always end with the action: call **997** (NSRC), then the bank.

## 8. Family chat and community channels
- Familiar WhatsApp layout: own messages on the right, a large text field, and a big **Send** button with a label.
- Voice notes use hold-to-record and must also offer tap-to-start / tap-to-stop, because holding is hard with tremor.
- Show sender names in full in channels. Time is shown as "10:42 am" or "Yesterday", never relative-only ("2m").
- **Report:** a visible "⋯" button opens labelled options (Report, Block). A long-press menu alone isn't enough.
- Links in messages from non-family members show a warning: "Be careful: this link is from someone you don't know."

## 9. AI companion and "Is this a scam?"
- Make it clear this is an AI: "Teman (AI friend)", with an avatar that isn't a photo of a real person.
- Starter prompts appear as big chips ("I feel lonely", "Tell me a story", "Help with my phone").
- Large text bubbles with a Read aloud button on each AI reply. Voice input is a big mic button with a label.
- Guardrail messages (medical, distress) are kind and give the action directly: a tappable **Call Befrienders 03-7627 2929** button and "Should I let Aminah know?" with Yes / No buttons.
- **Scam checker:** a paste area plus "Paste from clipboard" and "Take a photo of the message" buttons.
  - Verdict format: icon, word, colour ("⚠ Likely a scam"), then 2–3 reasons in plain words, then what to do. Never answer only "safe" or "not safe".

## 10. Map, location sharing, geofences
- **Senior side:** a persistent, plain indicator that location is shared ("Aminah can see your location"), with a link to change it. Never share silently.
- **Caregiver map:** the senior's last-known position with the time in words ("5 minutes ago, battery 64%"), and safe zones as labelled circles.
- **Geofence editor:** search for an address or drop a pin, then a radius slider with labelled presets (Small 100 m / Medium 300 m / Large 1 km). Every map interaction also needs a non-map alternative, such as typing an address.
- **Alerts** read "Mak Siti left Home at 3:10 pm", with **Call** and **See on map** actions.

## 11. Caregiver dashboard
- One card per senior. The status line comes first, in words ("All OK today", "Missed 8:00 am dose", "SOS active"), followed by an icon and colour.
- Caregivers can be younger and more fluent, but they're often stressed and on the move, so keep the 48dp+ targets and the clear status words.

## 12. Settings
- Few options, each with a one-line explanation. Text size uses a live preview, with radio rows showing sample text at each size.
- Group settings under: Display, Language, Family & sharing, Notifications, Help.

## 13. Forms and errors
- One column. Labels sit above fields and are always visible, not placeholder-only. Use input types such as a numeric keyboard for phone numbers.
- Validate on submit, or when the user leaves a field, not on every keystroke. Error text goes under the field with an icon and says how to fix it.
- Destructive actions (delete medicine, unlink caregiver, leave channel) need a dialog that names the thing ("Remove Metformin from your list?"). The confirm button names the action ("Remove"), not "OK", and the default focus is on Cancel. For actions that can't be undone, ask a second time.
- No network: "You're offline. We'll send this when you're connected." The action is queued, never lost.

## 14. Admin web console
- Standard desktop density is fine: 14–16px body, 40px controls, data tables. It still has to meet the 4.5:1 contrast rule and work with a keyboard.
- Navigation rail on wide screens and a bottom bar on narrow ones (already in `admin_shell_screen.dart`).
- Destructive moderation actions (delete message, suspend user) need a confirmation and a reason, and write to the audit log.
- Charts include a text summary and an accessible data table.
