import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/chat_models.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import '../chat/report_sheet.dart';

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
/// dismiss. Every decision is in the audit log. The rest of the admin tools
/// come in Sprint 7.
class ModerationQueue extends ConsumerStatefulWidget {
  const ModerationQueue({super.key});

  @override
  ConsumerState<ModerationQueue> createState() => _ModerationQueueState();
}

class _ModerationQueueState extends ConsumerState<ModerationQueue> {
  String? _busy;
  Object? _error;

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
    final items = queue.value!;
    final open = items.where((i) => i.open).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.modOpenCount(open), style: text.titleMedium),
        const SizedBox(height: AppTokens.gap),
        if (_error case final error?) ...[
          ErrorPanel(errorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
        ],
        if (items.isEmpty) Text(l10n.modEmpty, style: text.bodyLarge),
        for (final item in items) ...[
          _ReportCard(
            item: item,
            busy: _busy == item.id,
            onDecide: _busy == null ? (a) => _decide(item, a) : null,
          ),
          const SizedBox(height: AppTokens.gap),
        ],
      ],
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
