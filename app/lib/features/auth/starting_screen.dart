import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../l10n/gen/app_localizations.dart';

/// Shown while the account loads after sign-in. If loading fails it says so
/// and offers "Try again" and "Sign out" instead of spinning forever.
class StartingScreen extends ConsumerWidget {
  const StartingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final terms = ref.watch(termsAcceptedProvider);
    final failed = profile.hasError || terms.hasError;

    if (!failed) {
      return Scaffold(
        body: Center(
          child: Semantics(
            liveRegion: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppTokens.gap),
                Text(
                  l10n.starting,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AppPage(
      title: l10n.startingError,
      showSettings: false,
      children: [
        ErrorPanel(switch (profile.error ?? terms.error) {
          final BackendException e => backendErrorText(l10n, e.error),
          _ => l10n.errUnknown,
        }),
        const SizedBox(height: AppTokens.gap * 1.5),
        FilledButton(
          onPressed: () {
            ref.invalidate(profileProvider);
            ref.invalidate(termsAcceptedProvider);
          },
          child: Text(l10n.tryAgain),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => ref.read(backendProvider)?.signOut(),
          child: Text(l10n.signOut),
        ),
      ],
    );
  }
}
