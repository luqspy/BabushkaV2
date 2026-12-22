import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/ai_models.dart';
import '../../core/backend/backend.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import 'ai_shared.dart';

/// "Would you like to call Aminah?" after she says she misses someone or
/// feels lonely: the AI friend leads her back to her family instead of
/// keeping her talking. At most once a day (decided by the server). Only
/// family already linked to her are suggested; with nobody linked, it offers
/// her family code instead. Besides calling, she can send a message: Family
/// chat opens with a short draft that she edits and sends herself (Sprint 6);
/// the AI never sends anything. "Not now" simply closes it.
class NudgeCard extends ConsumerWidget {
  const NudgeCard({super.key, required this.nudge, required this.onClose});

  final Nudge nudge;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final links = ref.watch(linksProvider).value ?? const [];
    final link = links
        .where((l) => l.caregiverId == nudge.caregiverId)
        .firstOrNull;
    final name = link?.otherName ?? nudge.name;
    final phone = link?.otherPhone;

    final String title;
    final String body;
    final Widget? action;
    Widget? message;
    if (nudge.caregiverId == null || name == null) {
      title = l10n.nudgeLinkTitle;
      body = l10n.nudgeLinkBody;
      action = FilledButton.icon(
        onPressed: () {
          onClose();
          context.push('/senior/family');
        },
        icon: const Icon(Icons.diversity_1_rounded),
        label: Text(l10n.nudgeShowCode),
      );
    } else {
      title = l10n.nudgeTitle(name);
      body = phone == null ? l10n.nudgeNoPhone(name) : l10n.nudgeBody;
      action = phone == null
          ? null
          : FilledButton.icon(
              onPressed: () {
                onClose();
                callNumber(phone);
              },
              icon: const Icon(Icons.call_rounded),
              label: Text(l10n.nudgeCall(name)),
            );
      final caregiverId = nudge.caregiverId!;
      message = OutlinedButton.icon(
        onPressed: () {
          onClose();
          context.push(
            Uri(
              path: '/senior/chat/$caregiverId',
              queryParameters: {'draft': l10n.nudgeDraft(name)},
            ).toString(),
          );
        },
        icon: const Icon(Icons.chat_rounded),
        label: Text(l10n.nudgeMessage(name)),
      );
    }

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppTokens.cardPadding),
        decoration: BoxDecoration(
          color: colors.panelFill(BadgeTone.sky),
          borderRadius: BorderRadius.circular(AppTokens.radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.favorite_rounded,
                  size: AppTokens.badgeIconSize,
                  color: colors.badgeIcons[BadgeTone.sky],
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: text.titleLarge)),
              ],
            ),
            const SizedBox(height: 8),
            Text(body, style: text.bodyLarge),
            const SizedBox(height: AppTokens.gap),
            ?action,
            if (action != null) const SizedBox(height: 12),
            ?message,
            if (message != null) const SizedBox(height: 12),
            OutlinedButton(onPressed: onClose, child: Text(l10n.notNow)),
          ],
        ),
      ),
    );
  }
}
