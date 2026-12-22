import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../planned/planned_feature.dart';
import '../planned/planned_feature_notice.dart';
import 'moderation_queue.dart';

/// Admin console layout (Flutter Web). Desktop density is acceptable here, but
/// navigation is still labelled and keyboard reachable. Sections are filled in
/// Sprint 7; until then each explains what it will contain. The moderation
/// queue works from Sprint 6, once an admin is signed in.
class AdminShellScreen extends ConsumerStatefulWidget {
  const AdminShellScreen({super.key});

  @override
  ConsumerState<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends ConsumerState<AdminShellScreen> {
  static const _sections = [
    PlannedFeature.adminDashboard,
    PlannedFeature.adminUsers,
    PlannedFeature.adminCourses,
    PlannedFeature.adminModeration,
  ];

  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final section = _sections[_index];
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 800;
    // Labels sit beside the icons when there is room, like a sidebar.
    final extended = width >= 1100;

    final content = ListView(
      padding: const EdgeInsets.all(AppTokens.pagePadding * 1.5),
      children: [
        Semantics(
          header: true,
          child: Text(
            section.title(l10n),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: AppTokens.gap),
        // ListView stretches children to full width, so Align is needed for
        // the max width to take effect (long lines are hard to read).
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppTokens.readingWidth),
            child:
                section == PlannedFeature.adminModeration &&
                    ref.watch(backendProvider) != null
                ? const ModerationQueue()
                : PlannedFeatureNotice(feature: section),
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminConsoleTitle),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_rounded),
            label: Text(l10n.settings),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  extended: extended,
                  minExtendedWidth: 240,
                  labelType: extended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  destinations: [
                    for (final s in _sections)
                      NavigationRailDestination(
                        icon: Icon(s.icon),
                        label: Text(s.title(l10n)),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            )
          : content,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                for (final s in _sections)
                  NavigationDestination(
                    icon: Icon(s.icon),
                    label: s.title(l10n),
                  ),
              ],
            ),
    );
  }
}
