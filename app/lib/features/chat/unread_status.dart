import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';

/// "● 2 new messages": a filled dot, the number and the words, in bold, so
/// it never depends on colour alone (G23).
class UnreadStatus extends StatelessWidget {
  const UnreadStatus(this.count, {super.key, this.onFill}) : _requests = false;

  /// "2 people are asking to be your friend" (Sprint 6.1).
  const UnreadStatus.requests(this.count, {super.key, this.onFill})
    : _requests = true;

  final int count;
  final bool _requests;

  /// Text colour on a filled card.
  final Color? onFill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = onFill ?? scheme.primary;
    return Row(
      children: [
        Icon(
          _requests
              ? Icons.person_add_alt_1_rounded
              : Icons.mark_chat_unread_rounded,
          size: 24,
          color: color,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            _requests ? l10n.friendsAsking(count) : l10n.chatUnread(count),
            style: Theme.of(context).textTheme.bodyLarge
                ?.weighted(FontWeight.w700)
                .copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
