# Design decisions (Sprint 0 UI)

The Sprint 0 interface is based on two sources:

1. **Research.** Gomez-Hernandez, Ferre, Moral & Villalba-Mora (2023), *Design Guidelines of Mobile Apps for Older Adults: Systematic Review and Thematic Analysis*, JMIR mHealth and uHealth 11, e43186. The guidelines are numbered G1–G25 in `.claude/skills/babushka-senior-ux/references/research-guidelines.md`.
2. **Visual reference.** The team's Figma template ("Senior Caregiver App", a React prototype). Its palette and card style were adopted. Parts that conflict with the research were left out (see the last table).

## What each screen does and why

| Decision | Where | Guideline |
|----------|-------|-----------|
| One short list per screen, in order of importance; no tab bars on phone screens | Senior home, caregiver home | G1, G4, G8 |
| A labelled **Back** pinned at the top of every pushed screen, plus a full-width Back on "not ready yet" screens | `AppPage`, `PlannedFeatureScreen` | G5 |
| Exactly one filled control per screen ("I'm OK today", "Link a family member") | Senior home, caregiver home | G6 |
| 20dp page padding; SOS sits 20dp above the bottom edge | `AppTokens.pagePadding`, `AppPage.bottom` | G7 |
| Concrete icons: pill bottle, book, family, warning sign | `PlannedFeature` icons | G9, G11 |
| Every icon has a text label; no icon-only buttons on phone screens | All screens | G10 |
| Body text 20sp, nothing under 16sp, three in-app sizes on top of the phone's setting | `AppTheme`, Settings | G12 |
| Tappable cards are white with a 2px border (≥ 3:1 contrast); information panels are tinted and borderless | `TappableCard`, `InfoPanel` | G13 |
| Text ≥ 4.5:1 (≥ 7:1 in high contrast), tested automatically | `theme_contrast_test.dart` | G14 |
| Cards say **Open**, choices say **Selected**, and high contrast is two named choices instead of a switch | `ActionCard`, `ChoiceCard`, Settings | G16 |
| One-line descriptions; the longer explanation lives on its own screen | All cards | G17 |
| Single taps only; the one hold (SOS, 2 s) is deliberate, explained on screen and available to screen readers as a long-press action | `SosButton` | G18, G19 |
| A repeat tap within 700 ms is ignored | `TappableCard` | G21 |
| A pressed card switches to a 3px teal border and a tinted fill, plus a haptic tick | `TappableCard` | G22, G23 |
| SOS gives a fill bar, changing text, a strong vibration **and** an alert sound | `SosButton` | G22, G24 |
| No toasts or SnackBars; the SOS hint stays until the user moves on | `SosButton` | G25 |

## What we took from the Figma template, and what we didn't

| Template element | Decision | Reason |
|------------------|----------|--------|
| Teal primary (#075E57), pale blue-grey background (#EDF4F7) | **Adopted** | Calm, high contrast (7.4:1 on white) |
| Bordered white cards, 2px border | **Adopted**, with the border darkened to #7A8F8A | The template's #B8C9C5 border is 1.6:1; WCAG 1.4.11 needs 3:1 (G13) |
| Tinted square icon badges (mint, blue, lilac, amber) | **Adopted** | Groups features by colour *and* icon *and* text |
| Medicine "Mark as taken" flow and confirmation text | **Kept for Sprint 2** | Matches the proposal's medication feature |
| Gradient hero cards, blurred background blobs, glass effects | **Not adopted** | Decoration with no meaning; reduces text contrast |
| UPPERCASE letter-spaced eyebrow labels | **Not adopted** | Harder to read for older eyes; extra words on every card (G17) |
| 13–16px text, 38–58px headings with negative letter-spacing | **Not adopted** | Below our 20sp body minimum (G12); oversized titles push content down |
| Icon-only header buttons (bell, profile, back arrow) | **Not adopted** | G10, G16 |
| Six-item bottom nav whose labels hide on small phones | **Not adopted** | G4, G10 |
| "Wellness score 92", sample names (Arthur, Maria, Dr. Patel) | **Not adopted** | Not in the proposal, and the project rules forbid fake data shown as real |
| Plus Jakarta Sans web font | **Not adopted** | Would need bundling or network loading; the system font reads well in Malay and English |

## Polish pass (unslop)

The screens were then audited with the *unslop* skill (by Damir Sokolovsky, CC BY 4.0).
It found light slop only, so the brand and layout were kept. Where unslop's rules
conflict with the research (smaller icons, no greeting), the research wins.

**Direction**

- **Product:** helps Malaysian seniors stay safe, keep up with daily routines and stay in
  touch with family, while caregivers keep an eye from afar.
- **Character:** patient, homely, steady.
- **World:** a Malaysian home kitchen: the tear-off day calendar on the wall, the weekly
  pill box, the family WhatsApp group.
- **Moment:** the "I'm OK today" card shows today's date on a calendar leaf.
- **Signature:** the calendar leaf (`CalendarLeaf`), used only where the app is about a
  day or a time: the check-in now, medicine times from Sprint 2.

| Change | Reason |
|--------|--------|
| Font: **Atkinson Hyperlegible Next**, bundled (SIL OFL 1.1, `app/assets/fonts/OFL.txt`) | Designed by the Braille Institute for low vision; easily confused letters are drawn differently (G12) |
| Weights 600 for titles, 500 for labels, 400 for body (was 700) | Hierarchy comes from size; sizes unchanged |
| Icon badges neutral grey with ink icons; only the scam checker keeps amber | Colour now means something (a warning) instead of decorating every card |
| "Open" in ink, not teal | The accent is kept for the one card that matters |
| Two icon sizes: 28 (controls, rows), 32 (badges), plus SOS | Was five sizes |
| No full stop on one-line hints; "Hello" without "!" | Short labels end without punctuation. Greeting kept, as a warm first word suits seniors |
| Hover uses the palette's pale teal | Material's default grey was outside the palette |
| Caregiver steps icon: phone (was a "123" glyph) | G9, G11 |

Known limit: the leaf reads the date when the screen is built, so if the app stays open past
midnight it shows yesterday until the screen is reopened. Sprint 2 (check-in) adds a refresh
on resume and at midnight.

## Final redesign (reference: "Nomi" medicine app screens)

The team supplied reference screens from the same design family as the Figma template.
Each idea was listed as *apply now*, *later sprint* or *skip*, and the team approved the list.

**Applied in Sprint 0**

| # | Change | Safeguard |
|---|--------|-----------|
| 1 | Near-white background (#F7F8F8), white cards with a soft neutral shadow | Card border kept (#758783, ≥ 3:1 on background, white and washes) so cards still look tappable (G13) |
| 2 | Cards and panels radius 24; buttons fully rounded | |
| 3 | Main buttons dark ink instead of teal | Teal kept for selection and the "I'm OK" card |
| 4 | Two-line titles: muted lead ("Hello", "Welcome to") over a large title | Screen readers hear one heading ("Welcome to Babushka!") |
| 5 | Roomier cards (20dp padding), icons without a tinted box, wider gap before the scam checker | Sizes unchanged |
| 12 | Pale lilac and mint washes at the top and bottom of pages | **Team decision against the earlier advice** (G14, unslop). Kept pale: every text colour is tested at ≥ 4.5:1 on the darkest wash colour; off in high contrast |
| 15 | Round back button, a bell, a bottom bar and a raised AI bubble | **Labels kept** on every one (G10, G16): "Back", "Reminders", "Home / Medicine / AI friend". The bell opens the Sprint 2 reminders screen rather than doing nothing |

**Approved for later sprints:** pill pictures drawn in each medicine's colour and shape
(Sprint 2, adds `pill_colour` and `pill_shape` to `medications`), the single-dose "Time to take
your medicine" screen, the medicine detail with Close, the next-medicine time on the home card
(Sprint 2), the family member strip with a labelled Call button (Sprint 1–2), and the AI
companion's voice screen (Sprint 5).

**Skipped:** gradient text, very thin type and 10–12px captions, the doctor-visit card (not in
the proposal), sample people, the reference's font, and the presentation slides (insight chart,
phone mockups).

Known trade-off: on a phone, SOS plus the bottom bar take about a quarter of the screen, so two
feature cards are visible before scrolling.

## Grab-inspired redesign (green theme, clay icons, Oyen)

The team supplied Grab screenshots and asked to copy the UI. Each idea was listed as
*apply now*, *later sprint* or *skip*, and the team approved the list. Nothing of Grab's own
is used: no logo, wordmark, mascots, illustrations or exact colours.

**Applied in Sprint 0**

| # | Change | Safeguard |
|---|--------|-----------|
| 12 | **Green theme.** Primary #007A3C, a darker version of Grab's #00B14F (that one is 2.6:1 on white). Main buttons are green with white text again | White on green ≈ 5.4:1; green text on the mint tile tint ≥ 4.5:1 (theme_contrast_test.dart). High contrast uses #00401F |
| 12 | **Header band on the senior home.** Dark green (#0B5A3A) band with white title and a pale green lead; it replaces the washes on that screen only | White ≈ 8:1, lead #D3EBDD ≥ 4.5:1 on the band (tested). Other screens keep the pale washes |
| 1 | **Service tile grid.** Medicine, Learn, Family chat and AI friend as two-column tiles: clay icon on a mint square, title, one-line hint | Whole bordered card is the target (≥ 64dp, G2, G13). Falls back to one wide card per row when the text size would squeeze the tiles. "Open" stays on the full-width cards (I'm OK, scam checker) |
| 2 | **Clay-style 3D icons** for medicine, learning, family chat and the scam checker | Drawn as SVG in code for this project (`app/assets/illustrations/`), concrete objects older users recognise (G9, G11). Decorative: excluded from screen readers because the label says the same |
| 3 | **Flat bottom bar.** Full width under SOS, icon with its word underneath, current item green on a mint pill | Labels kept (G10, G16); SOS stays above it and away from the edge (G7) |
| 4 | **Settings as chips.** Text size and colour options as rounded chips; the selected one is solid green with a tick and the word "Selected" | Colour is never the only signal (G23). One chip per row when the text is large |
| 5 | **Welcome as onboarding.** Mascot, large title, one line, then a filled "I am a senior" and an outlined "I look after someone" button | Administrator stays a quiet text button; the preview notice stays |

**Mascot: Oyen** (replaced by Kuro in Sprint 5.7, see below). An orange *kampung* cat (in Malaysia, "oyen" is the everyday name for a
ginger cat). Original artwork, drawn as SVG with AI assistance for this project. It appears
on the welcome screen, the caregiver's empty state and as the AI friend's icon, so the AI
companion has a friendly face while every screen still says plainly that it is an AI
(see the planned companion screen).

**Approved for later sprints:** summary cards (Sprint 2), an SOS step tracker (Sprint 2), a
location-permission explainer before the OS prompt and the map with safe zones (Sprint 3),
pill tabs in messaging (Sprint 6) and initials avatars on profiles (Sprint 1).

**Skipped:** promotional banners and offers, the wallet and payments, the search bar on the
home screen, Grab's own brand assets.

Known trade-off: the tile hints wrap to three lines at 360dp wide, which makes the tiles tall;
still easier to read than shortening the hints.

## Premium polish pass (unslop)

Audit found light slop only, so this was a polish pass. Direction: *warm, steady, unhurried*;
the world is a kampung house in the morning (the tear-off wall calendar, warm paper, a ginger
cat); the clay icons and Oyen are the bright moments and the calendar leaf stays the
signature. The team approved each change individually.

| Change | Safeguard |
|--------|-----------|
| Warm paper background #F6F4EF instead of cold grey #F7F8F8 | All text, border and icon pairs re-tested on it (theme_contrast_test.dart) |
| Colour washes removed from Welcome, Settings and Caregiver (reverses the Nomi item 12) | Fewer surfaces to test; the green band on the senior home stays |
| Soft two-layer neutral card shadow instead of elevation 3 | 2px border kept, so cards still read as tappable (G13); flat in high contrast |
| Cards shrink to 98% for 120ms while pressed | Adds to the bold border (G23); off when the OS asks for reduced motion |
| One icon style: Material Rounded everywhere | Labels unchanged on every icon (G10, G16) |

**Declined by the team:** white "I'm OK" card with a green edge, neutral info panels, the
"I'm OK" card overlapping the band, a centred welcome title, a plain admin link, and a floor
shadow under Oyen.

## Kuro replaces Oyen (Sprint 5.7)

**What.** Kuro, a black cat with round gold reading glasses and a cream flower scarf, is now the
app's only mascot. Kuro is on the welcome screen, the caregiver's empty and linked screens,
the AI friend (nav item, home tile, page top, next to each reply, beside "writing…" and
"Listening…") and the courses (top of a lesson, the quiz feedback, Lesson done, the lesson
helper). Oyen's SVGs are deleted.

**Why.** Luqmaan asked for a mascot for the AI friend and the courses, the way many Malaysian
campaigns and apps use one. Two cats would make it unclear who the helper is, so the team chose
one. The design comes from Luqmaan's own club mascot; the artwork was generated with Gemini
(see `design/mascot/README.md`).

| Rule | Why |
|------|-----|
| Decoration only: excluded from screen readers; the words beside Kuro always say what is happening | A pose must never be the only signal (G10, G23) |
| Never floats over content: it sits above the page title or in a row beside text | A corner overlay would cover messages and buttons at Extra large text |
| Hidden on phones under 400dp wide at Extra large text (page top and quiz) | The words get the room (G4); the welcome and caregiver pictures keep Oyen's behaviour |
| No looping animation; a 250 ms cross-fade on pose change, none with reduced motion | Constant motion distracts older users |
| Not on SOS, medicine, check-in or the scam checker | A playful face could make a warning feel less serious |
| The notice says "I'm Kuro, your AI friend. I am a computer program, not a person." The AI is told its name but never to describe a cat's life as its own | A cartoon face must not blur that the friend is a program |
| Flat "2.5D" style, not a realistic clay figurine | The first, realistic version looked uncanny |
| The avatar sits on a pale amber circle | Black fur would disappear on dark surfaces |

The scarf's blue and terracotta are not theme colours. They are kept as part of the character,
like the clay icons' own colours, and appear only in the pictures.
