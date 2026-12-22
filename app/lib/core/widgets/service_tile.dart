import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'illustration.dart';
import 'tappable_card.dart';

/// Mint square holding a clay icon, like Grab's service tiles.
class IllustrationTile extends StatelessWidget {
  const IllustrationTile(
    this.illustration, {
    super.key,
    this.size = 64,
    this.tone = BadgeTone.teal,
  });

  final Illustration illustration;
  final double size;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = BabushkaColors.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.highContrast
            ? AppTokens.surface
            : colors.badgeBackgrounds[tone],
        borderRadius: BorderRadius.circular(16),
        border: colors.highContrast
            ? Border.all(color: colors.interactiveBorder, width: 2)
            : null,
      ),
      padding: EdgeInsets.all(size * 0.08),
      child: ClayIcon(illustration, size: size),
    );
  }
}

/// A square service tile for a 2-column grid: clay icon on mint, title and
/// one-line description. The whole bordered card is the target (G2, G13).
class ServiceTile extends StatelessWidget {
  const ServiceTile({
    super.key,
    required this.illustration,
    required this.title,
    required this.description,
    required this.onTap,
    this.tone = BadgeTone.teal,
    this.status,
    this.statusText,
  });

  final Illustration illustration;
  final String title;
  final String description;
  final VoidCallback onTap;
  final BadgeTone tone;

  /// A line under the title, e.g. "2 new messages" (icon and words), with
  /// [statusText] for screen readers.
  final Widget? status;
  final String? statusText;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    return TappableCard(
      onTap: onTap,
      semanticLabel: [title, ?statusText, description].join('. '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IllustrationTile(illustration, size: 88, tone: tone),
          const SizedBox(height: 12),
          Text(title, style: text.titleLarge),
          if (status != null) ...[const SizedBox(height: 4), status!],
          const SizedBox(height: 4),
          Text(
            description,
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
        ],
      ),
    );
  }
}
