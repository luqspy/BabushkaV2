import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/chat_models.dart';
import '../../core/clock.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import 'chat_providers.dart';
import 'unread_status.dart';

/// Family chat (senior): one row per linked family member, with the last
/// message and how many are new, like WhatsApp's chat list. Tapping a row
/// opens the chat. With nobody linked, it leads to her family code.
class FamilyChatScreen extends ConsumerWidget {
  const FamilyChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(linksProvider);
    final chats = ref.watch(conversationsProvider);
    final now = ref.watch(clockProvider)();
    final byPerson = {
      for (final c in chats.value ?? const <ConversationSummary>[])
        if (c.kind == ConversationKind.direct && c.otherId != null)
          c.otherId!: c,
    };

    return AppPage(
      title: l10n.tileChat,
      children: [
        InfoPanel(icon: Icons.lock_outline_rounded, body: l10n.chatFamilyIntro),
        const SizedBox(height: AppTokens.gap * 1.5),
        if (links.hasError && !links.hasValue)
          ErrorPanel(errorText(l10n, links.error))
        else if (!links.hasValue)
          const Center(child: CircularProgressIndicator())
        else if (links.value!.isEmpty) ...[
          Text(l10n.chatNoFamily, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: AppTokens.gap),
          FilledButton.icon(
            onPressed: () => context.push('/senior/family'),
            icon: const Icon(Icons.diversity_1_rounded),
            label: Text(l10n.nudgeShowCode),
          ),
        ] else ...[
          if (chats.hasError && !chats.hasValue) ...[
            ErrorPanel(errorText(l10n, chats.error)),
            const SizedBox(height: AppTokens.gap),
          ],
          for (final link in links.value!) ...[
            _PersonRow(
              name: link.otherName,
              chat: byPerson[link.caregiverId],
              now: now,
              onTap: () => context.push('/senior/chat/${link.caregiverId}'),
            ),
            const SizedBox(height: AppTokens.gap),
          ],
        ],
      ],
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.name,
    required this.chat,
    required this.now,
    required this.onTap,
  });

  final String name;
  final ConversationSummary? chat;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = chat;
    final preview = c == null ? l10n.chatNoMessages : chatPreview(l10n, c);
    final when = c?.lastAt == null
        ? null
        : chatTimeText(context, c!.lastAt!, now);
    final unread = c?.unread ?? 0;
    return ActionCard(
      icon: Icons.chat_rounded,
      tone: BadgeTone.teal,
      topLine: when,
      title: name,
      description: preview,
      status: unread > 0 ? UnreadStatus(unread) : null,
      semanticLabel: [
        name,
        if (unread > 0) l10n.chatUnread(unread),
        ?when,
        preview,
      ].join('. '),
      onTap: onTap,
    );
  }
}
