# Reviewing Babushka UI

## Step 1: Context
Before you start, state:
- the role (senior, caregiver or admin);
- the screen's one job;
- the artifact (screenshot, code or running app);
- the user's goal for the review.

## Step 2: Five lenses, in order

1. **Accessibility.** Any failure here is Critical.
   - Text sizes against `tokens.md`.
   - Contrast.
   - Target sizes and gaps.
   - Behaviour at Extra-large text and in Malay.
   - Colour used alone, icons without labels, gesture-only actions, timed dismissals.
   - Semantics labels, Reduce Motion.
2. **Senior comprehension.**
   - One job per screen?
   - Obvious next step?
   - Way back?
   - Jargon?
   - Is anything scary, or a dead end?
   - Can mistakes be undone?
   - Is it scam-safe (no tappable unknown links, OTP warnings)?
3. **Platform conventions.**
   - Android/Material behaviour: back button, system dialogs, notification actions.
   - Familiar patterns (WhatsApp, dialler).
   - Safe areas.
4. **Visual craft.**
   - Tokens used, not hard-coded.
   - Consistent alignment and spacing.
   - Hierarchy carried by size and weight.
   - Clear of the generic-template looks noted in SKILL.md.
5. **Content and copy.**
   - Plain, warm and respectful.
   - Action verbs on buttons ("Remove", not "OK").
   - Errors say how to fix the problem.
   - The BM translation is present and natural.

## Step 3: Report format

```
## Summary
<2–3 sentences> — Rating: Excellent | Good | Needs work | Critical issues

## Critical
- [Critical] <issue> — <evidence: file:line or screenshot area, measured value> → <fix with value>

## Improvements
- [High|Medium|Low] ...

## Craft notes
- ...

## What works
- ...
```

Rules:
- Every finding has a measured value or a citation, or is marked "(judgment)".
- Code findings cite `path:line`.
- Order findings by severity.
- Group similar findings.
- Stop at about 10 findings. Don't pad.

## Code-audit search patterns

Run these over `app/lib/` (use the Grep tool) and inspect each hit:

| Pattern | Why |
|---------|-----|
| `fontSize:\s*(1[0-5]\|[0-9])\b` | Text under 16sp |
| `FontWeight\.w[123]00` | Thin or light weights |
| `Color\(0x` outside `core/theme` | Hard-coded colour that bypasses tokens and contrast tests |
| `TextOverflow\.ellipsis` / `maxLines:\s*1` | Truncated labels |
| `height:\s*\d+` near a `Text` | Fixed box that will overflow when text scales |
| `childAspectRatio` | Fixed-aspect grid that will overflow when text scales |
| `textScaler:` / `textScaleFactor` | Local override that may defeat user scaling |
| `SnackBar\(` | Message that auto-dismisses |
| `onLongPress\|onDoubleTap\|Dismissible` | Possible gesture-only action |
| `Text\(['"]` | Hard-coded, untranslated string |
| `Icon\(` inside `IconButton` without `tooltip:` | Unlabelled control |
| `Image\.` without `semanticLabel` | Image with no description |
| `AnimationController\|Hero\(` | Check it honours `disableAnimationsOf` |
| `TextButton\(.*OK` / `Text\('OK'\)` | Vague confirm label |
