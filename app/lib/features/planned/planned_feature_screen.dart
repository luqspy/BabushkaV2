import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/app_page.dart';
import '../../l10n/gen/app_localizations.dart';
import 'planned_feature.dart';
import 'planned_feature_notice.dart';

class PlannedFeatureScreen extends StatelessWidget {
  const PlannedFeatureScreen({super.key, required this.feature});

  final PlannedFeature feature;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: feature.title(l10n),
      // A large, labelled way back so nobody feels stuck here.
      bottom: FilledButton.icon(
        onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        icon: const Icon(Icons.arrow_back_rounded),
        label: Text(l10n.back),
      ),
      children: [PlannedFeatureNotice(feature: feature)],
    );
  }
}
