import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';

/// Preview builds have no server, so screens that need an account explain
/// that instead of showing controls that cannot work.
class NeedsAccountScreen extends StatelessWidget {
  const NeedsAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.needsAccountTitle,
      children: [
        InfoPanel(
          icon: Icons.cloud_off_rounded,
          tone: BadgeTone.amber,
          body: l10n.needsAccountBody,
        ),
      ],
    );
  }
}
