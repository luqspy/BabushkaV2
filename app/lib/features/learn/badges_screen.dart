import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/backend/learning_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../l10n/gen/app_localizations.dart';
import 'learning_format.dart';

/// Badges earned (with the date) and the ones still to earn, each saying
/// how to earn it, so a badge is never a mystery (G16).
class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);

    return LearningPage(
      builder: (context, learning) {
        final earned = learning.badges.where((b) => b.earned).toList()
          ..sort((a, b) => a.earnedAt!.compareTo(b.earnedAt!));
        final toEarn = learning.badges.where((b) => !b.earned).toList();
        return AppPage(
          title: l10n.myBadges,
          children: [
            Text(
              l10n.badgesIntro,
              style: text.bodyLarge?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: AppTokens.gap * 1.5),
            SectionHeading(l10n.badgesEarned),
            if (earned.isEmpty)
              Text(
                l10n.noBadgesYet,
                style: text.bodyLarge?.copyWith(color: colors.muted),
              ),
            for (final badge in earned) _BadgeRow(badge),
            if (toEarn.isNotEmpty) ...[
              const SizedBox(height: AppTokens.gap * 1.5),
              SectionHeading(l10n.badgesToEarn),
              for (final badge in toEarn) _BadgeRow(badge),
            ],
          ],
        );
      },
    );
  }
}

/// Read-only (not a button): a medal, the badge's name and either when it was
/// earned or how to earn it.
class _BadgeRow extends StatelessWidget {
  const _BadgeRow(this.badge);

  final LearningBadge badge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final lang = languageOf(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final line = badge.earned
        ? l10n.badgeEarnedOn(
            DateFormat('d MMMM y', locale).format(badge.earnedAt!),
          )
        : badge.description.of(lang);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.gap),
      child: MergeSemantics(
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: badge.earned
                    ? colors.badgeBackgrounds[BadgeTone.amber]
                    : colors.badgeBackgrounds[BadgeTone.neutral],
              ),
              child: Icon(
                learningIcon(badge.icon),
                size: AppTokens.badgeIconSize,
                color: badge.earned
                    ? colors.badgeIcons[BadgeTone.amber]
                    : colors.muted,
              ),
            ),
            const SizedBox(width: AppTokens.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(badge.title.of(lang), style: text.titleMedium),
                  Text(
                    line,
                    style: text.bodyMedium?.copyWith(
                      color: badge.earned ? null : colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
