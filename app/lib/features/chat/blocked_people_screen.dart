import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/chat_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import 'chat_providers.dart';

/// People you blocked: each with when, and an Unblock button. Blocking is
/// always undoable here (Responsibility: nothing is final by mistake).
class BlockedPeopleScreen extends ConsumerStatefulWidget {
  const BlockedPeopleScreen({super.key});

  @override
  ConsumerState<BlockedPeopleScreen> createState() =>
      _BlockedPeopleScreenState();
}

class _BlockedPeopleScreenState extends ConsumerState<BlockedPeopleScreen> {
  Object? _error;
  String? _done;

  Future<void> _unblock(BlockedPerson p) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(backendProvider)!.unblock(p.id);
      ref.invalidate(blockedProvider);
      setState(() {
        _error = null;
        _done = l10n.unblockDone(p.name);
      });
    } catch (e) {
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final blocked = ref.watch(blockedProvider);

    return AppPage(
      title: l10n.blockedPeople,
      children: [
        if (_done case final done?) ...[
          Semantics(liveRegion: true, child: Text(done, style: text.bodyLarge)),
          const SizedBox(height: AppTokens.gap),
        ],
        if (_error case final error?) ...[
          ErrorPanel(errorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
        ],
        if (blocked.hasError && !blocked.hasValue)
          ErrorPanel(errorText(l10n, blocked.error))
        else if (!blocked.hasValue)
          const Center(child: CircularProgressIndicator())
        else if (blocked.value!.isEmpty)
          Text(l10n.blockedNone, style: text.bodyLarge)
        else
          for (final p in blocked.value!) ...[
            Container(
              padding: const EdgeInsets.all(AppTokens.cardPadding),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(AppTokens.radius),
                border: Border.all(
                  color: colors.divider,
                  width: AppTokens.borderWidth,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(p.name, style: text.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    l10n.blockedSince(DateFormat.yMMMd(locale).format(p.since)),
                    style: text.bodyMedium?.copyWith(color: colors.muted),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => _unblock(p),
                    child: Text(l10n.unblock),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.gap),
          ],
      ],
    );
  }
}
