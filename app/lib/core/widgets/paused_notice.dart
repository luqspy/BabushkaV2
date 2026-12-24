import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gen/app_localizations.dart';
import '../backend/backend.dart';
import '../theme/app_theme.dart';
import 'info_panel.dart';

/// Shown while an admin has paused her account (Sprint 7): what still works
/// first, so she isn't frightened, then what is closed. Nothing shows for
/// everyone else.
class PausedNotice extends ConsumerWidget {
  const PausedNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paused = ref.watch(profileProvider).value?.isSuspended ?? false;
    if (!paused) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.gap),
      child: InfoPanel(
        icon: Icons.pause_circle_rounded,
        tone: BadgeTone.amber,
        title: l10n.pausedTitle,
        body: l10n.pausedBody,
      ),
    );
  }
}
