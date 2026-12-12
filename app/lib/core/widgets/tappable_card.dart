import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_theme.dart';

/// The base for everything a senior taps that is bigger than a button.
///
/// - Clearly touchable: white fill and a 2px border with ≥ 3:1 contrast (G13).
/// - Bold feedback: while pressed the border turns 3px primary and the fill
///   is tinted, not just a faint ripple (G23), plus a haptic tick (G22).
/// - Less sensitive: a repeat tap within [repeatGuard] is ignored, so a
///   shaky double tap does not open a screen twice (G21).
class TappableCard extends StatefulWidget {
  const TappableCard({
    super.key,
    required this.onTap,
    required this.semanticLabel,
    required this.child,
    this.fillColor,
    this.selected,
    this.radius = AppTokens.radius,
  });

  /// Corner radius; choice chips use a rounder one.
  final double radius;

  final VoidCallback onTap;

  /// Read by screen readers instead of the visual children.
  final String semanticLabel;
  final Widget child;

  /// Solid fill for the one primary card on a screen (G6). Null = white.
  final Color? fillColor;

  /// Non-null makes this a single-choice option (announced as checked).
  final bool? selected;

  static const repeatGuard = Duration(milliseconds: 700);

  @override
  State<TappableCard> createState() => _TappableCardState();
}

class _TappableCardState extends State<TappableCard> {
  bool _pressed = false;
  Timer? _guard;

  @override
  void dispose() {
    _guard?.cancel();
    super.dispose();
  }

  void _handleTap() {
    if (_guard?.isActive ?? false) return;
    _guard = Timer(TappableCard.repeatGuard, () {});
    HapticFeedback.selectionClick();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = BabushkaColors.of(context);
    final filled = widget.fillColor;
    final active = _pressed || (widget.selected ?? false);

    final Color fill;
    final Color border;
    if (filled != null) {
      fill = _pressed
          ? Color.alphaBlend(const Color(0x33000000), filled)
          : filled;
      border = _pressed ? scheme.onSurface : filled;
    } else {
      fill = active ? colors.pressedFill : scheme.surface;
      border = active ? scheme.primary : colors.interactiveBorder;
    }

    return Semantics(
      button: widget.selected == null,
      checked: widget.selected,
      inMutuallyExclusiveGroup: widget.selected != null ? true : null,
      label: widget.semanticLabel,
      excludeSemantics: true,
      onTap: _handleTap,
      // Pressing shrinks the card a touch, a physical "it heard me" cue
      // alongside the bold border (G23). Off when the OS asks for less motion.
      child: AnimatedScale(
        scale: _pressed && !MediaQuery.disableAnimationsOf(context) ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: DecoratedBox(
          // Soft two-layer neutral shadow lifts cards off the page; the
          // border stays so they still read as tappable (G13). Pressing
          // and high contrast flatten it.
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow: _pressed || colors.highContrast
                ? null
                : AppTokens.cardShadow,
          ),
          child: Material(
            color: fill,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.radius),
              side: BorderSide(
                color: border,
                width: active
                    ? AppTokens.activeBorderWidth
                    : AppTokens.borderWidth,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _handleTap,
              onHighlightChanged: (v) => setState(() => _pressed = v),
              splashFactory: NoSplash.splashFactory,
              highlightColor: Colors.transparent,
              hoverColor: filled != null
                  ? const Color(0x1F000000)
                  : colors.pressedFill,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppTokens.minTouchTarget,
                  minWidth: double.infinity,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.cardPadding),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A concrete, familiar icon (G9, G11) in a fixed-width slot so titles in a
/// list line up. No box around it: the card's border already says
/// "tappable", and the lighter look follows the reference.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, required this.tone});

  final IconData icon;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = BabushkaColors.of(context);
    return SizedBox(
      width: AppTokens.badgeSize,
      height: AppTokens.badgeSize,
      child: Icon(
        icon,
        size: AppTokens.badgeIconSize,
        color: colors.badgeIcons[tone],
      ),
    );
  }
}

/// A feature entry: badge, title, one-line description, and the word
/// "Open" so nobody has to know that a chevron means "go" (G10, G16).
///
/// "Open" is quiet ink, not the accent: the accent is kept for the one
/// thing on a screen that matters most.
class ActionCard extends StatelessWidget {
  const ActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.tone = BadgeTone.neutral,
    this.description,
    this.status,
    this.topLine,
    this.leading,
    this.fillColor,
    this.semanticLabel,
  });

  /// What screen readers announce, when it should say more than the
  /// visible text (e.g. the full date that a [CalendarLeaf] shows).
  final String? semanticLabel;

  final IconData icon;
  final BadgeTone tone;

  /// A short line above the title, e.g. today's date on the check-in card.
  final String? topLine;

  /// Replaces the icon badge, e.g. with a [CalendarLeaf].
  final Widget? leading;
  final String title;
  final String? description;

  /// A status line under the title (icon + words, e.g. "⚠ Missed today's
  /// check-in"), for a card that sums up a section. Give a [semanticLabel]
  /// that includes it.
  final Widget? status;
  final VoidCallback onTap;

  /// See [TappableCard.fillColor]. Text and badge switch to white.
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final onFill = fillColor == null ? null : Colors.white;

    final action = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.open,
          style: text.labelLarge
              ?.weighted(FontWeight.w600)
              .copyWith(color: onFill ?? scheme.onSurface),
        ),
        const SizedBox(width: 4),
        Icon(
          Icons.arrow_forward_rounded,
          size: AppTokens.iconSize,
          color: onFill ?? scheme.onSurface,
        ),
      ],
    );

    final badge =
        leading ??
        (fillColor == null
            ? IconBadge(icon: icon, tone: tone)
            : Container(
                width: AppTokens.badgeSize,
                height: AppTokens.badgeSize,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: AppTokens.badgeIconSize,
                  color: fillColor,
                ),
              ));

    return TappableCard(
      onTap: onTap,
      fillColor: fillColor,
      semanticLabel:
          semanticLabel ?? [?topLine, title, ?description].join('. '),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keep "Open" beside the text while there is room for it; with
          // large text it moves underneath instead of squeezing the title.
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final actionBeside = constraints.maxWidth / scale >= 400;
          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (topLine != null)
                Text(
                  topLine!,
                  style: text.labelLarge?.copyWith(
                    color: onFill ?? colors.muted,
                  ),
                ),
              Text(title, style: text.titleLarge?.copyWith(color: onFill)),
              if (status != null) ...[const SizedBox(height: 4), status!],
              if (description != null) ...[
                const SizedBox(height: 4),
                Text(
                  description!,
                  style: text.bodyMedium?.copyWith(
                    color: onFill ?? colors.muted,
                  ),
                ),
              ],
              if (!actionBeside) ...[const SizedBox(height: 8), action],
            ],
          );
          return Row(
            children: [
              badge,
              const SizedBox(width: AppTokens.gap),
              Expanded(child: copy),
              if (actionBeside) ...[const SizedBox(width: 12), action],
            ],
          );
        },
      ),
    );
  }
}

/// One option in a single-choice list, drawn as a chip like Grab's country
/// picker. The selected chip is solid green with a tick *and* the word
/// "Selected", because a colour change alone is easy to miss and a filled
/// circle is a convention many older users do not read (G16, G23).
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.description,
  });

  final String label;
  final String? description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final colors = BabushkaColors.of(context);
    final onChip = selected ? scheme.onPrimary : null;

    return TappableCard(
      onTap: onTap,
      selected: selected,
      fillColor: selected ? scheme.primary : null,
      radius: 28,
      semanticLabel: [label, ?description].join('. '),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: selected ? scheme.surface : Colors.transparent,
              shape: BoxShape.circle,
              border: selected
                  ? null
                  : Border.all(color: colors.interactiveBorder, width: 2),
            ),
            child: selected
                ? Icon(Icons.check_rounded, size: 24, color: scheme.primary)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.titleMedium?.copyWith(color: onChip)),
                if (description != null)
                  Text(
                    description!,
                    style: text.bodyMedium?.copyWith(
                      color: onChip ?? colors.muted,
                    ),
                  ),
                if (selected)
                  Text(
                    l10n.selected,
                    style: text.labelLarge
                        ?.weighted(FontWeight.w600)
                        .copyWith(color: onChip),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
