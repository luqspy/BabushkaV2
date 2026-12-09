import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import '../planned/planned_feature.dart';

/// Caregiver home. Until a senior is linked it shows the empty state: what
/// linking means, the three steps, and one clear action (G6).
class CaregiverHomeScreen extends StatelessWidget {
  const CaregiverHomeScreen({super.key});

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
          onPressed: () => context.push(PlannedFeature.linkSenior.path),
          icon: const Icon(Icons.link_rounded),
          label: Text(l10n.addSenior),
        ),
      ],
    );
  }
}
