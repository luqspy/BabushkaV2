import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import 'planned_feature.dart';

/// Explains a not-yet-built feature: what it will do and when it arrives.
/// Used full-screen on phones and inside the admin console sections.
class PlannedFeatureNotice extends StatelessWidget {
  const PlannedFeatureNotice({super.key, required this.feature});

  final PlannedFeature feature;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status first, in words and with an icon (not colour alone).
        InfoPanel(
          icon: Icons.construction_rounded,
          tone: BadgeTone.amber,
          title: l10n.notReadyTitle,
          body: l10n.notReadyBody(feature.sprint),
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        Semantics(
          header: true,
          child: Text(l10n.whatItWillDo, style: text.titleLarge),
        ),
        const SizedBox(height: 4),
        Text(feature.description(l10n), style: text.bodyLarge),
      ],
    );
  }
}
