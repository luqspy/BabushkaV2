# Flutter implementation patterns

## Project building blocks (use these first)

| Widget | File | Use |
|--------|------|-----|
| `AppPage` | `core/widgets/app_page.dart` | Every senior and caregiver screen. Labelled Back and Settings buttons, a header that wraps, optional pinned `bottom` |
| `TappableCard` | `core/widgets/tappable_card.dart` | Base for anything bigger than a button: 2px border, bold pressed state, haptic, 700 ms repeat-tap guard |
| `ActionCard` | `core/widgets/tappable_card.dart` | Feature entry: badge, title, one-line description, the word "Open". `fillColor` for the one primary card |
| `ChoiceCard` | `core/widgets/tappable_card.dart` | Single-choice option with check box and the word "Selected" (use instead of radios/switches) |
| `IconBadge` | `core/widgets/tappable_card.dart` | Tinted icon square, only inside interactive cards |
| `InfoPanel` | `core/widgets/info_panel.dart` | Read-only information: tinted, borderless, never looks tappable |
| `SosButton` | `core/widgets/sos_button.dart` | 2-second hold with fill progress |
| `PlannedFeature` + `PlannedFeatureScreen` | `features/planned/` | A feature from a later sprint. Route to `feature.path`; never a button that does nothing or a SnackBar. Remove the entry when the sprint ships |
| `StatusColors.of(context)` | `core/theme/app_theme.dart` | Success colour (no Material slot for it) |

## Text that scales without breaking

```dart
// Measure available width in "text units" to choose columns.
final scale = MediaQuery.textScalerOf(context).scale(1);
final effectiveWidth = constraints.maxWidth / scale;
final columns = effectiveWidth >= 720 ? 3 : effectiveWidth >= 340 ? 2 : 1;
```

- Prefer `Wrap`, `Column`, and `IntrinsicHeight` + `Row(crossAxisAlignment: stretch)`
  over fixed `height:`, `SizedBox(height:)` around text, or `GridView` with a
  `childAspectRatio`. A fixed box plus large text means overflow.
- Never use `maxLines: 1` + `TextOverflow.ellipsis` on labels the senior needs to
  read. Allow wrapping.
- Put long content in a scroll view (`ListView`, `SingleChildScrollView`), even if
  it "fits" at normal size.
- Never override `textScaler` locally to shrink text to fit. The global scaler lives
  in `app.dart`'s `builder`.
- Row with icon and text: the text must be `Expanded` or `Flexible`.

## Touch targets

```dart
FilledButton(...)                           // theme already sets 64dp min height
IconButton(iconSize: 32, tooltip: l10n.x)   // 48dp default target; tooltip doubles as semantics
InkWell inside ConstrainedBox(minHeight: AppTokens.minTouchTarget)
```

Keep `materialTapTargetSize: MaterialTapTargetSize.padded`; the theme sets it.

## Semantics

```dart
Semantics(
  button: true,
  label: label,            // what TalkBack reads
  excludeSemantics: true,  // don't read icon + text separately
  onLongPress: onTrigger,  // expose hold actions to screen readers
  child: ...,
)
```

- Decorative icons: `ExcludeSemantics` or `Icon(semanticLabel: null)` inside a labelled parent.
- Live updates (SOS countdown, "dose recorded"): `SemanticsService.sendAnnouncement(...)`.
  Avoid `liveRegion` on fast-ticking counters.
- Images: `Image(semanticLabel: ...)`. Lesson screenshots describe what to look for.
- Check with `flutter test` using `tester.ensureSemantics()` and
  `expect(tester, meetsGuideline(androidTapTargetGuideline))`,
  `meetsGuideline(textContrastGuideline)` and `meetsGuideline(labeledTapTargetGuideline)`.

## Motion and Reduce Motion

```dart
final reduce = MediaQuery.disableAnimationsOf(context);
AnimatedSwitcher(
  duration: reduce ? Duration.zero : const Duration(milliseconds: 250),
  transitionBuilder: (child, a) => FadeTransition(opacity: a, child: child),
  child: ...,
);
```

- Prefer fades. Avoid scale, zoom, parallax, and 3D flips.
- No `Hero` flights for seniors unless they help orientation.

## Feedback

```dart
HapticFeedback.mediumImpact();      // confirmations
HapticFeedback.heavyImpact();       // SOS
```

- Don't use `SnackBar` for anything important. It disappears after about 4s.
  - If you must use one, set `duration: const Duration(days: 1)` with a Close action.
  - Better: show inline status on the screen, or a `MaterialBanner`.
- Dialogs: `AlertDialog` with named action buttons. Cancel is first and gets autofocus.

## Long-press with visible progress (SOS)

Use a `GestureDetector` with `onLongPressStart` / `onLongPressEnd`, driving an
`AnimationController(duration: 2s)` that fills the button. Trigger on
`AnimationStatus.completed`. Reset on `onLongPressEnd` if not complete.
`onTap` shows the "Keep holding" hint inline.

## Localisation

- Never write user-visible strings inline. Add them to `app_en.arb` and
  `app_ms.arb`, then use `AppLocalizations.of(context).key`.
- Use placeholders for numbers and names (`"comingSoon": "Coming in Sprint {sprint}"`).
  Don't concatenate strings, because word order differs.
- Dates and times: `DateFormat.jm(locale)` → "10:42 AM" / "10:42 PG".
- Localised DB content is jsonb `{en, ms}`. Read `title[locale] ?? title['en']`.

## Testing every screen

Add each new route to the overflow matrix in `app/test/widget_test.dart`
(2 phone sizes × 3 text sizes × 2 languages). If you add colour pairs, add them
to `theme_contrast_test.dart`.
