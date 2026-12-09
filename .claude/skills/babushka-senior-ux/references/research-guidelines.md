# Research guidelines for older adults

Source: Gomez-Hernandez, M., Ferre, X., Moral, C., & Villalba-Mora, E. (2023).
*Design Guidelines of Mobile Apps for Older Adults: Systematic Review and Thematic
Analysis.* JMIR mHealth and uHealth, 11, e43186.

Cite these by number (e.g. "G13") in reviews and in `docs/design/DESIGN_DECISIONS.md`.
The wording below is paraphrased. The right-hand column says how Babushka applies each one.

## Golden rules

| # | Guideline | How Babushka applies it |
|---|-----------|------------------------|
| G1 | **Simplify** the product concept and anything the user must understand. | One job per screen. The home screen is a short list in priority order. Features not yet built say so plainly. |
| G2 | **Larger controls, more space between them**; the touch area can exceed the visual. | Primary actions ≥ 64dp, everything ≥ 48dp, 16dp gap. Whole cards are the touch target, not only their text. |

## Navigation

| # | Guideline | How Babushka applies it |
|---|-----------|------------------------|
| G4 | Simple navigation, few alternative paths. | A home list leading to a feature, then back. No tab bars or drawers on senior and caregiver screens. |
| G5 | A **safe exit** on every screen. | `AppPage` always shows a labelled **Back** when there is somewhere to go back to. Pushed screens also have a full-width Back at the bottom. |
| G6 | Keep focus on the current action; hide secondary functions. | One filled (primary) control per screen. Everything else is outlined or plain. |

## Visual design

| # | Guideline | How Babushka applies it |
|---|-----------|------------------------|
| G7 | Keep controls away from the screen edges. | 20dp page padding and a 20dp margin around the pinned SOS button. |
| G8 | Fewer elements and options per screen. | Settings uses three short sections. The home screen shows only what the proposal requires. |
| G9 | Concrete, familiar icons. | A pill bottle for medicine, a phone for lessons and SOS, people for family, a warning sign for scams. |
| G10 | **Labels on icons.** | No icon-only controls on phone screens; tooltips don't count. |
| G11 | Icons semantically close to the function. | Choose icons by what the user will see or do, not by abstract metaphor. |
| G12 | Large font sizes. | Body 20sp, minimum 16sp, plus three in-app text sizes on top of the phone's setting. |
| G13 | **Make touchable elements obvious.** | Interactive cards have a 2px border with ≥ 3:1 contrast and an action word ("Open"). Information panels have no border and a tinted fill, so they look different from buttons. |
| G14 | High foreground/background contrast. | Text ≥ 4.5:1 (≥ 7:1 in high contrast). Interactive borders ≥ 3:1. Enforced by `theme_contrast_test.dart`. |

## Cognitive load

| # | Guideline | How Babushka applies it |
|---|-----------|------------------------|
| G15 | Simple, familiar, unambiguous language. | Plain English and Malay. No jargon. Every button says what it does. |
| G16 | **Don't assume users know conventional symbols** (`?`, `→`, chevrons, switches). | Rows say "Open". Choices say "Selected" (not just a filled circle). High contrast is two named choices, not a switch. |
| G17 | Short instructions and messages. | Descriptions are one short line. Longer explanations sit on their own screen. |

## Interaction

| # | Guideline | How Babushka applies it |
|---|-----------|------------------------|
| G18 | Prefer taps over gestures. | Everything works with a single tap. The only hold is SOS, and it is deliberate. |
| G19 | Avoid complex gestures. | No swipe, pinch or double-tap actions. |
| G20 | Minimise keyboard use. | Prefer choices, pickers and voice. Codes use numeric keypads. |
| G21 | **Reduce touch sensitivity** to prevent accidental taps. | `TappableCard` ignores a second tap within 700 ms. SOS needs a 2 s hold. |
| G22 | Multisensory feedback. | Taps give visual, haptic and system-sound feedback. SOS gives a fill bar, text, a strong haptic and a sound. |
| G23 | **Clear, bold feedback on tap.** | Pressed cards switch to a green 3px border and a tinted fill (not a faint ripple). |
| G24 | Don't rely on vibration alone. | Haptics are always paired with visible change. |
| G25 | Longer time-outs; messages stay long enough. | No SnackBars or toasts for anything that matters. Status text stays until the user moves on. |
