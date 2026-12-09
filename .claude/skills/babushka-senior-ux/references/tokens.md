# Babushka design tokens

Source of truth: `app/lib/core/theme/app_theme.dart` (`AppTokens`, `BabushkaColors`).
If you need a value that isn't here, add a token rather than hard-coding it in a feature.

The palette started from the team's Figma template (teal care palette, tinted icon badges,
bordered cards). It was then adjusted so every pair passes the contrast rules below. The
template's gradients, blurred blobs, uppercase eyebrows and 13–16px text were not adopted.
The primary later moved from teal to an accessible green (#007A3C) after the Grab reference.

## Typography (sp, before user scaling)

Font: **Atkinson Hyperlegible Next** (`AppTokens.fontFamily`), a bundled variable font.
Set weights with `style.weighted(FontWeight.wX00)`, not `copyWith(fontWeight:)` alone,
because a variable font needs the matching `wght` axis value. Weights 400–600 only.

| Style | Size / line height | Weight | Use |
|-------|-------------------|--------|-----|
| headlineMedium | 32 / 1.2 | 600 | Big numbers (pairing code, dose time) |
| headlineSmall | 28 / 1.2 | 600 | Page titles |
| titleLarge | 24 / 1.3 | 600 | Card titles, primary buttons, section headers |
| titleMedium | 22 / 1.3 | 500 | Choice labels, secondary buttons |
| titleSmall | 20 / 1.3 | 500 | |
| bodyLarge | 22 / 1.45 | 400 | Page descriptions, lesson text |
| bodyMedium | 20 / 1.45 | 400 | Default body, card descriptions |
| bodySmall / labelLarge | 18–20 | 400–500 | The smallest text a senior screen uses |
| labelMedium / labelSmall | 18 / 16 | 500 | Material internals only |

**Scaling:** the in-app steps are Normal 1.0×, Large 1.2× and Extra-large 1.4×. They multiply the phone's own text setting, and the total is clamped to 1.0–2.0×.

## Colour

| Token | Standard | High contrast | Role |
|-------|----------|---------------|------|
| primary | #007A3C green | #00401F | Main buttons, selection, links |
| band | #0B5A3A | primary | Senior home header band (white title, #D3EBDD lead) |
| secondary | #5B4BA8 indigo | #2E2273 | Conversation features (family chat, AI friend) |
| background | #F6F4EF warm paper | #FFFFFF | Scaffold (plain: no washes, glows or gradients) |
| surface | #FFFFFF | #FFFFFF | Cards |
| ink (onSurface) | #172220 | #000000 | Text |
| muted | #465552 | #1F2A28 | Descriptions (still ≥ 7:1 on white) |
| interactiveBorder | #758783 | #000000 | 2px border on everything tappable (≥ 3:1 against background) |
| divider | #C4D3D0 | #000000 | Decorative lines only, never the only boundary of a control |
| danger | #B3261E | #8C0000 | SOS, destructive actions, "missed" |
| success | #007A3C | #0B3F1F | Taken, I'm OK, safe |

**Icon badges** (tinted square plus icon) are used only on interactive cards. They are
**neutral** unless the colour means something:

| Tint | Background | Icon | Use |
|------|-----------|------|-----|
| neutral | #E7EEEC | #172220 | Default for every feature card |
| teal (mint) | #E3F5EA | #007A3C | Clay-icon tiles, positive panels, selected bottom-bar pill |
| sky | #DBEEFF | #1F5F8B | Neutral information panels |
| lilac | #EAE4FF | #5B4BA8 | Reserved for conversation panels |
| amber | #FFEDCF | #8A5A00 | Warnings: scam checker, not ready yet |

In high contrast, badges become white with a black border.

## Size and spacing (dp)

| Token | Value | Use |
|-------|-------|-----|
| minTouchTarget | 64 | Primary actions, card minimum height |
| minSecondaryTarget | 48 | Anything else tappable |
| gap | 16 | Between cards and controls |
| pagePadding | 20 | Screen edges (G7: keep controls off the edge) |
| radius | 24 | Cards, panels, SOS. Buttons are fully rounded (StadiumBorder) |
| cardPadding | 20 | Inside cards |
| borderWidth | 2 | Interactive card border; 3 when pressed or selected |
| readingWidth | 640 | Maximum content width on tablets and web |
| badge | 56 | Icon badge square |
| iconSize | 28 | Every icon in controls and rows |
| badgeIconSize | 32 | Icons inside badges (SOS is the only other size) |

## Feedback and motion

| Event | Visual | Haptic | Sound |
|-------|--------|--------|-------|
| Card or choice pressed | 3px primary border and tinted fill while held | `selectionClick` | — |
| Choice selected | Filled check box and the word "Selected" | `selectionClick` | — |
| SOS hold | Dark fill grows over 2 s and the text changes to "Keep holding…" | `selectionClick` at start | — |
| SOS triggered | Navigates to the SOS screen | `heavyImpact` | `SystemSoundType.alert` |

- Double-tap guard: `TappableCard` ignores a repeat tap within 700 ms (G21).
- When `MediaQuery.disableAnimationsOf(context)` is set, motion becomes an instant change. The SOS fill still shows, because it carries information.
- Never rely on vibration alone (G24).

## Signature: the calendar leaf

`CalendarLeaf` (dark band with the month, big day number, next leaf peeking behind) is the
app's one signature detail. Use it **only** where the screen is about a day or a time: the
daily check-in, medicine dose times. Never as decoration elsewhere. The accent (green) is
likewise kept for the one most important thing on a screen; "Open" and icons use ink.

## Surfaces, buttons and feel

- Pages are plain warm paper (#F6F4EF). No colour washes, glows, gradient text or gradient
  buttons anywhere (removed in the unslop premium pass). The senior home's dark green band is
  the one exception.
- Filled buttons are green (#007A3C) with white text; outlined buttons are ink; both fully rounded.
- Cards: white, 2px border (kept for G13) and `AppTokens.cardShadow`, a soft two-layer neutral
  shadow. Pressed: shadow goes flat, border turns 3px green and the card shrinks to 98% for
  120ms (off when the OS asks for reduced motion).
- Icons: Material **Rounded** variants only (`Icons.home_rounded`…), so line icons match the
  clay art. Every icon keeps its label.
- Top-row buttons are round white icon circles **with their label beside them**.
- Senior home has a flat full-width bottom bar (`SeniorNavBar`): Home, Medicine and AI friend
  (Oyen), each with a word under the icon; the current one is green on a mint pill.

## Clay icons and Oyen

Feature tiles use original clay-style SVGs (`assets/illustrations/`, `ClayIcon` /
`IllustrationTile`) on a mint square: medicine, learn, family_chat, scam_check (on amber),
oyen_head (AI friend). Oyen, the orange kampung cat, is the mascot for onboarding, empty
states and the AI friend. Always decorative: the label beside it carries the meaning. Never
use another company's logos, mascots or artwork.
