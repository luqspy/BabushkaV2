import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_theme.dart';

/// Babushka's signature detail: a leaf from the tear-off day calendar that
/// hangs in many Malaysian kitchens. A dark band with the month, the day
/// number below, and the edge of the next leaf peeking out behind.
///
/// Used only where the app is about a day or a time (the daily check-in;
/// from Sprint 2, medicine times). Decorative for screen readers: the card
/// that holds it reads the full date in words.
class CalendarLeaf extends StatelessWidget {
  const CalendarLeaf({super.key, required this.date});

  final DateTime date;

  static const _peek = 4.0;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final ink = Theme.of(context).colorScheme.onSurface;
    final border = colors.highContrast
        ? Border.all(color: ink, width: 2)
        : null;
    final radius = BorderRadius.circular(10);

    final leaf = Container(
      constraints: const BoxConstraints(minWidth: 64),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        border: border,
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: ink,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Text(
                  DateFormat.MMM(locale).format(date),
                  textAlign: TextAlign.center,
                  style: text.labelSmall
                      ?.weighted(FontWeight.w600)
                      .copyWith(color: Colors.white),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
              child: Text(
                '${date.day}',
                textAlign: TextAlign.center,
                style: text.headlineMedium?.copyWith(
                  color: ink,
                  height: 1.15,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return ExcludeSemantics(
      child: Stack(
        children: [
          // The next leaf underneath, slightly offset.
          Positioned.fill(
            left: _peek,
            top: _peek,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.6),
                borderRadius: radius,
                border: border,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: _peek, bottom: _peek),
            child: leaf,
          ),
        ],
      ),
    );
  }
}
