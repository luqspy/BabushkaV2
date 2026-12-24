import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/chat_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/paused_notice.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import 'chat_providers.dart';
import 'unread_status.dart';

/// Groups (the proposal's "communication channels for the elderly to
/// socialise with each other"): the interest groups the admin made. Each
/// says what it is for and how many are in it. A group she joined opens;
/// one she has not shows "Join this group". Never more than one tap away
/// from leaving again (inside the group).
class GroupsScreen extends ConsumerStatefulWidget {
  const GroupsScreen({super.key});

  @override
  ConsumerState<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends ConsumerState<GroupsScreen> {
  String? _joining;
  Object? _error;

  Future<void> _join(Channel c) async {
    setState(() {
      _joining = c.id;
      _error = null;
    });
    try {
      await ref.read(backendProvider)!.joinChannel(c.id);
      ref.invalidate(channelsProvider);
      ref.invalidate(conversationsProvider);
      await ref.read(channelsProvider.future);
      if (mounted) context.push('/senior/groups/${c.id}');
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _joining = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;
    final channels = ref.watch(channelsProvider);
    final unread = {
      for (final c in ref.watch(conversationsProvider).value ?? const [])
        c.id: c.unread,
    };

    return AppPage(
      title: l10n.groupsTitle,
      children: [
        const PausedNotice(),
        InfoPanel(icon: Icons.groups_rounded, body: l10n.groupsIntro),
        const SizedBox(height: 12),
        InfoPanel(
          icon: Icons.shield_outlined,
          tone: BadgeTone.amber,
          body: l10n.groupsSafety,
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        if (_error case final error?) ...[
          ErrorPanel(errorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
        ],
        if (channels.hasError && !channels.hasValue) ...[
          ErrorPanel(errorText(l10n, channels.error)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(channelsProvider),
            child: Text(l10n.tryAgain),
          ),
        ] else if (!channels.hasValue)
          const Center(child: CircularProgressIndicator())
        else if (channels.value!.isEmpty)
          Text(l10n.groupsNone, style: text.bodyLarge)
        else
          for (final c in channels.value!) ...[
            if (c.joined)
              ActionCard(
                icon: Icons.forum_rounded,
                tone: BadgeTone.teal,
                topLine: l10n.groupJoined,
                title: c.title.of(language),
                description: c.description.of(language),
                status: (unread[c.id] ?? 0) > 0
                    ? UnreadStatus(unread[c.id]!)
                    : null,
                semanticLabel: [
                  c.title.of(language),
                  l10n.groupJoined,
                  if ((unread[c.id] ?? 0) > 0) l10n.chatUnread(unread[c.id]!),
                  c.description.of(language),
                ].join('. '),
                onTap: () => context.push('/senior/groups/${c.id}'),
              )
            else
              _JoinCard(
                title: c.title.of(language),
                description: c.description.of(language),
                members: l10n.groupMembers(c.members),
                busy: _joining == c.id,
                onJoin: _joining == null ? () => _join(c) : null,
              ),
            const SizedBox(height: AppTokens.gap),
          ],
        const SizedBox(height: AppTokens.gap),
        ActionCard(
          icon: Icons.block_rounded,
          title: l10n.blockedPeople,
          description: l10n.blockedPeopleHint,
          onTap: () => context.push('/senior/blocked'),
        ),
      ],
    );
  }
}

/// A group she has not joined: what it is about, and a big Join button.
class _JoinCard extends StatelessWidget {
  const _JoinCard({
    required this.title,
    required this.description,
    required this.members,
    required this.busy,
    required this.onJoin,
  });

  final String title;
  final String description;
  final String members;
  final bool busy;
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius),
        border: Border.all(color: colors.divider, width: AppTokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const IconBadge(icon: Icons.groups_rounded, tone: BadgeTone.sky),
              const SizedBox(width: AppTokens.gap),
              Expanded(child: Text(title, style: text.titleLarge)),
            ],
          ),
          const SizedBox(height: 8),
          Text(description, style: text.bodyLarge),
          const SizedBox(height: 4),
          Text(members, style: text.bodyMedium?.copyWith(color: colors.muted)),
          const SizedBox(height: AppTokens.gap),
          FilledButton.icon(
            onPressed: onJoin == null ? null : (busy ? () {} : onJoin),
            icon: busy
                ? SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  )
                : const Icon(Icons.group_add_rounded),
            label: Text(l10n.groupJoin),
          ),
        ],
      ),
    );
  }
}
