import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/models/user_role.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/illustration.dart';
import '../../l10n/gen/app_localizations.dart';

/// Entry screen, laid out like an onboarding page: Oyen the mascot, a large
/// title, one line, then two full-width buttons.
///
/// With a server: "Create an account" and "I already have an account"
/// (admins sign in the same way). Preview builds without a server keep the
/// Sprint 0 role buttons, clearly labelled as a preview.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (ref.watch(backendProvider) != null) {
      return AppPage(
        lead: l10n.welcomeLead,
        title: l10n.appTitle,
        semanticTitle: l10n.welcomeTitle,
        subtitle: l10n.welcomeSubtitle,
        hero: const ClayIcon(Illustration.oyen, size: 168),
        children: [
          FilledButton(
            onPressed: () => context.push('/sign-up'),
            child: Text(l10n.createAccount),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => context.push('/sign-in'),
            child: Text(l10n.haveAccount),
          ),
        ],
      );
    }
    return AppPage(
      lead: l10n.welcomeLead,
      title: l10n.appTitle,
      semanticTitle: l10n.welcomeTitle,
      subtitle: l10n.welcomeSubtitle,
      hero: const ClayIcon(Illustration.oyen, size: 168),
      children: [
        // One filled and one outlined full-width button, as in Grab's
        // onboarding; the senior path is the primary one.
        FilledButton.icon(
          icon: const Icon(Icons.elderly_rounded),
          label: Text(l10n.continueAsSenior),
          onPressed: () => context.go(UserRole.senior.homePath),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.family_restroom_rounded),
          label: Text(l10n.continueAsCaregiver),
          onPressed: () => context.go(UserRole.caregiver.homePath),
        ),
        const SizedBox(height: AppTokens.gap),
        // Admins use the web console; kept low-key on a phone screen.
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.admin_panel_settings_rounded),
            label: Text(l10n.continueAsAdmin),
            onPressed: () => context.go(UserRole.admin.homePath),
          ),
        ),
        const SizedBox(height: AppTokens.gap),
        InfoPanel(
          icon: Icons.info_outline_rounded,
          title: l10n.previewTitle,
          body: l10n.previewNotice,
        ),
        const SizedBox(height: AppTokens.gap),
        InfoPanel(
          icon: Icons.cloud_off_rounded,
          tone: BadgeTone.amber,
          body: l10n.offlineNotice,
        ),
      ],
    );
  }
}
