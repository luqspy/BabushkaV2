import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';

/// Caregiver home: the people you look after. Until someone is linked it
/// shows the empty state: what linking means, the three steps, and one
/// clear action (G6). Loading and errors are shown, never a blank page.
class CaregiverHomeScreen extends ConsumerWidget {
  const CaregiverHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(linksProvider);

    return switch (links) {
      AsyncData(:final value) when value.isNotEmpty => AppPage(
        title: l10n.caregiverGreeting,
        children: [
          for (final link in value) ...[
            ActionCard(
              icon: Icons.person_rounded,
              topLine: link.relationship,
              title: link.otherName,
              description: l10n.sharesWithYou(link.otherName),
              onTap: () => context.push('/caregiver/senior/${link.seniorId}'),
            ),
            const SizedBox(height: AppTokens.gap),
          ],
          const SizedBox(height: AppTokens.gap * 0.5),
          OutlinedButton.icon(
            onPressed: () => context.push('/caregiver/link'),
            icon: const Icon(Icons.link_rounded),
            label: Text(l10n.linkAnother),
          ),
        ],
      ),
      AsyncError(:final error) => AppPage(
        title: l10n.caregiverGreeting,
        children: [
          ErrorPanel(
            error is BackendException
                ? backendErrorText(l10n, error.error)
                : l10n.errUnknown,
          ),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(linksProvider),
            child: Text(l10n.tryAgain),
          ),
        ],
      ),
      AsyncData() => const _EmptyState(),
      _ => AppPage(
        title: l10n.caregiverGreeting,
        children: const [Center(child: CircularProgressIndicator())],
      ),
    };
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    return AppPage(
      title: l10n.caregiverGreeting,
      hero: const ClayIcon(Illustration.oyen, size: 132),
      children: [
        Semantics(
          header: true,
          child: Text(l10n.caregiverEmptyTitle, style: text.titleLarge),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.caregiverEmpty,
          style: text.bodyLarge?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppTokens.gap),
        InfoPanel(
          icon: Icons.smartphone_rounded,
          tone: BadgeTone.teal,
          title: l10n.caregiverStepsTitle,
          body: l10n.caregiverSteps,
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        FilledButton.icon(
          onPressed: () => context.push('/caregiver/link'),
          icon: const Icon(Icons.link_rounded),
          label: Text(l10n.addSenior),
        ),
      ],
    );
  }
}
