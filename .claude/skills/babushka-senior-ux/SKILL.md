---
name: babushka-senior-ux
description: UI/UX design and review rules for Babushka!, a Flutter app for Malaysian seniors (60+), their caregivers and admins. Use whenever building, changing, reviewing or auditing any screen, widget, theme, copy or flow in this project — senior home, SOS, medication reminders, "I'm OK" check-in, pairing codes, family chat, AI companion, scam checker, courses and quizzes, maps and geofences, settings, onboarding, or the admin web dashboard — even if the user only says "add a screen", "make this look better", "fix the layout" or "is this accessible?". Adapts Apple Human Interface Guidelines principles (via dickwu/apple-design-skill) to Flutter/Material and to older users with reduced vision, hearing, dexterity and digital confidence.
---

# Babushka! Senior UX

Babushka's users are people in their 60s–80s who may have presbyopia, cataracts,
tremor, arthritic fingers, hearing loss, mild cognitive decline, and — most of all —
**low confidence with phones and a real fear of scams and of "breaking something"**.
Every design decision should make the next step obvious, forgiving, and calm.

The general HIG rules (default 17pt text, 44pt targets, 4.5:1 contrast) are the
floor for the general public. Babushka sets a higher floor because its audience
needs it. When this skill and generic platform advice disagree, this skill wins
for senior and caregiver screens; the admin web console may use standard
desktop density.

## Where things live

| What | File |
|------|------|
| Design tokens (colours, sizes, radius) | `app/lib/core/theme/app_theme.dart` |
| Text-size / language / contrast settings | `app/lib/core/settings/settings_controller.dart` |
| Shared widgets (AppPage, TappableCard, ActionCard, ChoiceCard, InfoPanel, SosButton) | `app/lib/core/widgets/` |
| Why each design decision was made (cites G1–G25) | `docs/design/DESIGN_DECISIONS.md` |
| Strings (must exist in both) | `app/lib/l10n/app_en.arb`, `app_ms.arb` |
| Contrast + overflow tests | `app/test/theme_contrast_test.dart`, `app/test/widget_test.dart` |

Reference files in this skill — read the ones the task needs:

| Read | When |
|------|------|
| `references/research-guidelines.md` | **Always** when designing a screen: 25 evidence-based guidelines for older adults (Gomez-Hernandez et al., 2023), numbered G1–G25, each mapped to how Babushka applies it |
| `references/tokens.md` | Choosing any size, colour, spacing, radius, duration |
| `references/screen-patterns.md` | Building or reviewing a specific feature (SOS, meds, chat, AI, map, quiz, pairing, onboarding, admin) |
| `references/flutter-patterns.md` | Writing the Flutter code: semantics, text scaling, motion, haptics, layout that grows |
| `references/review.md` | Asked to review, audit or critique UI — contains the report format and code-audit search patterns |

## The eight principles, read for seniors

Apple's design principles, each with the question to ask on a Babushka screen:

1. **Purpose** — Does this screen do one job? A senior should be able to say what it's for in one sentence.
2. **Agency** — Is the senior in control? Nothing happens to them without warning; caregivers see only what the senior has allowed.
3. **Responsibility** — Could this screen cause harm (money moved, data shared, alarm raised by mistake)? Then it confirms clearly and can be undone or cancelled.
4. **Familiarity** — Does it look and behave like WhatsApp, their banking app, the phone dialler? Reuse those mental models; don't invent gestures.
5. **Flexibility** — Does it still work at Extra-large text, in Bahasa Melayu, in high contrast, with TalkBack, with one shaky finger?
6. **Simplicity** — Can anything be removed? Every extra button is a chance to get lost.
7. **Craft** — Are spacing, alignment and wording consistent with the rest of the app?
8. **Delight** — Warmth, not novelty: a kind word after a check-in, a badge after a lesson. Never at the cost of clarity.

## Non-negotiables (treat violations as Critical)

These come from HIG accessibility guidance, raised to senior levels. Each has a reason; keep the reason in mind when a case is borderline.

- **Text:** body ≥ 20sp, nothing below 16sp anywhere on senior/caregiver screens. Weights Regular–Bold only, never Thin/Light — thin strokes vanish for ageing eyes.
- **Scaling:** every screen must work from Normal to Extra-large in-app text *on top of* the OS font scale (capped at 2.0× total) without clipping, truncating or overflowing. Text wraps; it never ellipsises a label the user needs to read. Layouts stack vertically or drop to one column as text grows.
- **Targets:** ≥ 64dp tall for primary actions, ≥ 48dp for anything tappable, ≥ 16dp gap between adjacent targets. Tremor and broad fingertips make near-misses common.
- **Contrast:** ≥ 4.5:1 for all text and icons that carry meaning (≥ 7:1 in high-contrast mode). Don't use grey-on-cream "subtle" text.
- **Colour is never alone:** status always has an icon and a word as well (✓ "Taken", ⚠ "Missed"). Red/green colour-blindness is common in older men.
- **Every icon has a label** — visible text, not just a tooltip. Seniors don't decode icons.
- **No gesture-only actions:** swipe, long-press, pinch and double-tap must have a visible button alternative. (SOS hold is the one deliberate exception — see screen-patterns.)
- **Nothing important disappears on a timer.** SnackBars/toasts are for trivia only; anything the senior must read or act on stays until dismissed.
- **Both languages:** every string in `app_en.arb` and `app_ms.arb`. Malay runs ~20–30% longer — design for the longer one.
- **Screen readers:** meaningful `Semantics` labels on custom widgets; tiles read as one button with one label.
- **Plain words:** no jargon ("sync", "authenticate", "OTP" without explanation). Write like you're talking to your grandmother — respectfully, not childishly.

## How to work

### When building UI
1. Identify the role (senior / caregiver / admin) and the one job of the screen.
2. Read `references/tokens.md` and the relevant section of `references/screen-patterns.md`.
3. Use theme tokens (`Theme.of(context)`, `AppTokens`) — never hard-code hex colours or font sizes in feature code; add a token instead.
4. Add strings to both ARB files.
5. Add the route to the overflow test matrix in `app/test/widget_test.dart` so it's rendered at every text size × language × phone size.
6. Run `flutter analyze` and `flutter test`.

### When reviewing UI
Follow `references/review.md`: establish context → five lenses in order (Accessibility, Senior comprehension, Platform conventions, Visual craft, Content & copy) → report with severities. Cite the rule or say "judgment"; give numbers, not adjectives ("label is 14sp; raise to 20sp" not "text feels small").

### When improving visual design
- Ground it in the subject: warmth, trust, family, Malaysia — not a generic "app template".
- Watch for generic AI-generated looks the apple-design-skill warns about (cream + terracotta + serif; big-number-over-tiny-label with gradient accent; decorative 01/02/03 markers). Babushka's cream/blue/terracotta palette is close to the first one — keep it purposeful (terracotta only for "talk"/companion features, blue for actions) and don't drift further toward the cliché.
- Keep one signature element (the large rounded feature tile) and remove accessories that don't help a senior act.

## Working rules
- Numbers over adjectives. Cite the rule, or label it as judgment.
- Speak Flutter: `TextScaler`, `Semantics`, `MediaQuery.disableAnimationsOf`, `RadioGroup`, `SafeArea` — not UIKit names.
- Name trade-offs (e.g. bigger tiles = more scrolling; one column at large text is acceptable).
- Review the whole flow, not just one frame: how did they get here, how do they get back, what if they're interrupted?
- Don't over-critique: if a screen is good, say what works and stop.
