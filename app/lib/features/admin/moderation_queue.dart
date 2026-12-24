import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/backend/admin_models.dart';
import '../../core/backend/backend.dart';
import '../../core/backend/chat_models.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import '../chat/report_sheet.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';

/// Reports, open ones first (`moderation_queue()`, admin only).
final moderationQueueProvider = FutureProvider<List<ModerationItem>>((
  ref,
) async {
  await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (backend == null) {
    throw const BackendException(BackendError.unknown, 'No server');
  }
  final changes = backend.chatChanges().listen((_) => ref.invalidateSelf());
  ref.onDispose(changes.cancel);
  return backend.fetchModerationQueue();
});

/// The admin's moderation queue (Sprint 6). Each report shows what was
/// reported and why, who sent it and where, and three decisions: remove
/// the message, remove it and stop the sender writing in groups, or
/// dismiss. Every decision is in the audit log. Sprint 7 adds filters, a
/// link to the person's page and the list of group bans.
class ModerationQueue extends ConsumerStatefulWidget {
  const ModerationQueue({super.key});

  @override
  ConsumerState<ModerationQueue> createState() => _ModerationQueueState();
}

enum _Show { open, decided, all }

class _ModerationQueueState extends ConsumerState<ModerationQueue> {
  String? _busy;
  Object? _error;
  var _show = _Show.open;

  Future<void> _decide(ModerationItem item, ModerationAction action) async {
    setState(() {
      _busy = item.id;
      _error = null;
    });
    try {
      await ref.read(backendProvider)!.moderate(item.id, action);
      ref.invalidate(moderationQueueProvider);
    } catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final queue = ref.watch(moderationQueueProvider);
    if (queue.hasError && !queue.hasValue) {
      return ErrorPanel(errorText(l10n, queue.error));
    }
    if (!queue.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }
    final all = queue.value!;
    final open = all.where((i) => i.open).length;
    final items = [
      for (final i in all)
        if (_show == _Show.all || (i.open == (_show == _Show.open))) i,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.modOpenCount(open), style: text.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (show, label) in [
              (_Show.open, l10n.modShowOpen),
              (_Show.decided, l10n.modShowDecided),
              (_Show.all, l10n.modShowAll),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _show == show,
                onSelected: (_) => setState(() => _show = show),
              ),
          ],
        ),
        const SizedBox(height: AppTokens.gap),
        if (_error case final error?) ...[
          ErrorPanel(errorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
        ],
        if (items.isEmpty)
          Text(
            _show == _Show.open && all.isNotEmpty
                ? l10n.modNoneOpen
                : l10n.modEmpty,
            style: text.bodyLarge,
          ),
        for (final item in items) ...[
          _ReportCard(
            item: item,
            busy: _busy == item.id,
            onDecide: _busy == null ? (a) => _decide(item, a) : null,
          ),
          const SizedBox(height: AppTokens.gap),
        ],
        const SizedBox(height: AppTokens.gap),
        const _GroupBans(),
      ],
    );
  }
}

/// People stopped from writing in groups, each with Lift ban.
class _GroupBans extends ConsumerStatefulWidget {
  const _GroupBans();

  @override
  ConsumerState<_GroupBans> createState() => _GroupBansState();
}

class _GroupBansState extends ConsumerState<_GroupBans> {
  bool _busy = false;

  Future<void> _lift(ChannelBan ban) async {
    final l10n = AppLocalizations.of(context);
    final reason = await askReason(
      context,
      title: l10n.adminLiftBanTitle(ban.name),
      body: l10n.adminLiftBanBody,
      action: l10n.adminLiftBan,
    );
    if (reason == null) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(backendProvider)!
          .liftChannelBan(ban.userId, reason: reason);
      invalidatePeople(ref);
    } catch (e) {
      // Not awaited, so the busy spinner stops while the message shows.
      if (mounted) showAdminError(context, e).ignore();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final bans = ref.watch(channelBansProvider);
    return AdminCard(
      title: l10n.modBansTitle,
      child: AdminAsync(
        value: bans,
        onRetry: () => ref.invalidate(channelBansProvider),
        builder: (list) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (list.isEmpty) Text(l10n.modNoBans, style: text.bodyLarge),
            for (final b in list)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 360,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.name, style: text.titleMedium),
                          Text(
                            [
                              l10n.adminBannedSince(adminDate(context, b.at)),
                              if (b.bannedBy != null) l10n.modBy(b.bannedBy!),
                              if (b.reason != null) b.reason!,
                            ].join(' · '),
                            style: text.bodyMedium?.copyWith(
                              color: colors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => context.push('/admin/users/${b.userId}'),
                      child: Text(l10n.modOpenPerson),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : () => _lift(b),
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: Text(l10n.adminLiftBan),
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

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.item,
    required this.busy,
    required this.onDecide,
  });

  final ModerationItem item;
  final bool busy;
  final void Function(ModerationAction)? onDecide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final when = DateFormat.yMMMd(
      locale.toLanguageTag(),
    ).add_jm().format(item.createdAt);
    final where = item.channelTitle == null
        ? l10n.modInFamily
        : l10n.modInGroup(item.channelTitle!.of(locale.languageCode));
    final status = switch (item.action) {
      'removed' => l10n.modHandledRemoved,
      'banned' => l10n.modHandledBanned,
      'dismissed' => l10n.modHandledDismissed,
      _ => l10n.modWaiting,
    };

    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius),
        border: Border.all(
          color: item.open ? scheme.primary : colors.divider,
          width: item.open
              ? AppTokens.activeBorderWidth
              : AppTokens.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                item.open ? Icons.flag_rounded : Icons.check_circle_rounded,
                color: item.open ? scheme.primary : colors.success,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(status, style: text.titleMedium)),
            ],
          ),
          const SizedBox(height: 8),
          Text(reportCategoryText(l10n, item.category), style: text.titleLarge),
          const SizedBox(height: 4),
          Text(
            [
              where,
              if (item.reportedName != null) l10n.modAbout(item.reportedName!),
              if (item.reporterName != null)
                l10n.modReportedBy(item.reporterName!),
              when,
            ].join(' · '),
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
          if (item.messageBody case final body?) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.panelFill(BadgeTone.neutral),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(body, style: text.bodyLarge),
            ),
          ],
          if (item.reportedId case final id?) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => context.push('/admin/users/$id'),
                icon: const Icon(Icons.person_search_rounded),
                label: Text(l10n.modOpenPerson),
              ),
            ),
          ],
          if (item.reason != item.category.name) ...[
            const SizedBox(height: 8),
            Text(l10n.modTheirWords(item.reason), style: text.bodyLarge),
          ],
          if (item.open) ...[
            const SizedBox(height: AppTokens.gap),
            if (item.messageRemoved) ...[
              Text(l10n.modAlreadyRemoved, style: text.bodyMedium),
              const SizedBox(height: 8),
            ],
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                if (!item.messageRemoved && item.messageBody != null)
                  FilledButton(
                    onPressed: onDecide == null
                        ? null
                        : () => onDecide!(ModerationAction.remove),
                    child: Text(l10n.modRemove),
                  ),
                OutlinedButton(
                  onPressed: onDecide == null
                      ? null
                      : () => onDecide!(ModerationAction.ban),
                  child: Text(l10n.modBan),
                ),
                TextButton(
                  onPressed: onDecide == null
                      ? null
                      : () => onDecide!(ModerationAction.dismiss),
                  child: Text(l10n.modDismiss),
                ),
              ],
            ),
            if (busy) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
          ],
        ],
      ),
    );
  }
}
