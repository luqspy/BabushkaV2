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
import 'initial_avatar.dart';
import 'unread_status.dart';

/// Messages (senior): every one-to-one chat, family first, then friends,
/// each newest first with the last message and how many are new, like
/// WhatsApp's chat list. It updates by itself. Friends & requests is one
/// tap away, and says when someone is asking.
class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final links = ref.watch(linksProvider);
    final chats = ref.watch(conversationsProvider);
    final friends = ref.watch(friendsProvider);
    final now = ref.watch(clockProvider)();
    final byPerson = {
      for (final c in chats.value ?? const <ConversationSummary>[])
        if (c.kind == ConversationKind.direct && c.otherId != null)
          c.otherId!: c,
    };
    final incoming = (friends.value ?? const <Friend>[])
        .where((f) => f.state == FriendState.incoming)
        .length;

    // Newest first; people with no messages yet go last, by name.
    List<_Row> sorted(Iterable<_Row> rows) => rows.toList()
      ..sort((a, b) {
        final x = a.chat?.lastAt;
        final y = b.chat?.lastAt;
        if (x != null && y != null) return y.compareTo(x);
        if (x != null) return -1;
        if (y != null) return 1;
        return a.name.compareTo(b.name);
      });

    final family = sorted([
      for (final link in links.value ?? const [])
        _Row(link.caregiverId, link.otherName, byPerson[link.caregiverId]),
    ]);
    final friendRows = sorted([
      for (final f in friends.value ?? const <Friend>[])
        if (f.state == FriendState.friend) _Row(f.id, f.name, byPerson[f.id]),
    ]);

    Widget header(String words) =>
        Semantics(header: true, child: Text(words, style: text.titleLarge));

    return AppPage(
      title: l10n.tileChat,
      children: [
        InfoPanel(icon: Icons.lock_outline_rounded, body: l10n.inboxIntro),
        const SizedBox(height: AppTokens.gap * 1.5),
        ActionCard(
          icon: Icons.people_alt_rounded,
          tone: BadgeTone.sky,
          title: l10n.friendsTitle,
          description: l10n.friendsCardHint,
          status: incoming > 0 ? UnreadStatus.requests(incoming) : null,
          semanticLabel: [
            l10n.friendsTitle,
            if (incoming > 0) l10n.friendsAsking(incoming),
            l10n.friendsCardHint,
          ].join('. '),
          onTap: () => context.push('/senior/friends'),
        ),
        if (chats.hasError && !chats.hasValue) ...[
          const SizedBox(height: AppTokens.gap),
          ErrorPanel(errorText(l10n, chats.error)),
        ],
        const SizedBox(height: AppTokens.gap * 2),
        header(l10n.inboxFamily),
        const SizedBox(height: 12),
        if (links.hasError && !links.hasValue)
          ErrorPanel(errorText(l10n, links.error))
        else if (!links.hasValue)
          const Center(child: CircularProgressIndicator())
        else if (family.isEmpty) ...[
          Text(l10n.chatNoFamily, style: text.bodyLarge),
          const SizedBox(height: AppTokens.gap),
          FilledButton.icon(
            onPressed: () => context.push('/senior/family'),
            icon: const Icon(Icons.diversity_1_rounded),
            label: Text(l10n.nudgeShowCode),
          ),
        ] else
          for (final r in family) ...[
            _PersonRow(
              row: r,
              now: now,
              onTap: () => context.push('/senior/chat/${r.id}'),
            ),
            const SizedBox(height: AppTokens.gap),
          ],
        const SizedBox(height: AppTokens.gap * 2),
        header(l10n.inboxFriends),
        const SizedBox(height: 12),
        if (friends.hasError && !friends.hasValue) ...[
          ErrorPanel(errorText(l10n, friends.error)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(friendsProvider),
            child: Text(l10n.tryAgain),
          ),
        ] else if (!friends.hasValue)
          const Center(child: CircularProgressIndicator())
        else if (friendRows.isEmpty)
          Text(l10n.inboxNoFriends, style: text.bodyLarge)
        else
          for (final r in friendRows) ...[
            _PersonRow(
              row: r,
              now: now,
              friend: true,
              onTap: () => context.push('/senior/chat/${r.id}'),
            ),
            const SizedBox(height: AppTokens.gap),
          ],
      ],
    );
  }
}

class _Row {
  const _Row(this.id, this.name, this.chat);

  final String id;
  final String name;
  final ConversationSummary? chat;
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.row,
    required this.now,
    required this.onTap,
    this.friend = false,
  });

  final _Row row;
  final DateTime now;
  final VoidCallback onTap;
  final bool friend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = row.chat;
    final preview = c == null ? l10n.chatNoMessages : chatPreview(l10n, c);
    final when = c?.lastAt == null
        ? null
        : chatTimeText(context, c!.lastAt!, now);
    final unread = c?.unread ?? 0;
    return ActionCard(
      icon: Icons.chat_rounded,
      tone: BadgeTone.teal,
      leading: friend ? InitialAvatar(row.name) : null,
      topLine: when,
      title: row.name,
      description: preview,
      status: unread > 0 ? UnreadStatus(unread) : null,
      semanticLabel: [
        row.name,
        if (unread > 0) l10n.chatUnread(unread),
        ?when,
        preview,
      ].join('. '),
      onTap: onTap,
    );
  }
}
