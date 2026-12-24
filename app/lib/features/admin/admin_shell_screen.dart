import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import 'admin_courses.dart';
import 'admin_dashboard.dart';
import 'admin_users.dart';
import 'audit_log_view.dart';
import 'moderation_queue.dart';

/// The admin console's sections (Sprint 7).
enum AdminSection {
  dashboard(Icons.insights_rounded),
  users(Icons.people_rounded),
  courses(Icons.library_books_rounded),
  moderation(Icons.flag_rounded),
  audit(Icons.history_rounded);

  const AdminSection(this.icon);

  final IconData icon;

  String title(AppLocalizations l10n) => switch (this) {
    dashboard => l10n.adminDashboard,
    users => l10n.adminUsers,
    courses => l10n.adminCourses,
    moderation => l10n.adminModeration,
    audit => l10n.adminAudit,
  };

  String intro(AppLocalizations l10n) => switch (this) {
    dashboard => l10n.adminDashboardIntro,
    users => l10n.adminUsersIntro,
    courses => l10n.adminCoursesIntro,
    moderation => l10n.adminModerationIntro,
    audit => l10n.adminAuditIntro,
  };
}

/// Admin console layout (Flutter Web). Desktop density is acceptable here, but
/// navigation is still labelled and keyboard reachable. Without a server (a
/// preview build) each section says it needs a signed-in admin.
class AdminShellScreen extends ConsumerStatefulWidget {
  const AdminShellScreen({super.key});

  @override
  ConsumerState<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends ConsumerState<AdminShellScreen> {
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final section = AdminSection.values[_index];
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final hasBackend = ref.watch(backendProvider) != null;

    final content = ListView(
      key: PageStorageKey(section),
      padding: const EdgeInsets.all(AppTokens.pagePadding * 1.5),
      children: [
        Semantics(
          header: true,
          child: Text(
            section.title(l10n),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 4),
        Text(section.intro(l10n), style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppTokens.gap),
        // ListView stretches children to full width, so Align is needed for
        // the max width to take effect.
        Align(
          alignment: AlignmentDirectional.topStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: !hasBackend
                ? InfoPanel(
                    icon: Icons.cloud_off_rounded,
                    title: l10n.needsAccountTitle,
                    body: l10n.needsAccountBody,
                  )
                : switch (section) {
                    AdminSection.dashboard => const AdminDashboard(),
                    AdminSection.users => const AdminUsers(),
                    AdminSection.courses => const AdminCourses(),
                    AdminSection.moderation => const ModerationQueue(),
                    AdminSection.audit => const AuditLogView(),
                  },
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
                _SideBar(selected: _index, onSelected: _select),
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
                for (final s in AdminSection.values)
                  NavigationDestination(
                    icon: Icon(s.icon),
                    label: s.title(l10n),
                  ),
              ],
            ),
    );
  }
}

/// The labelled side bar on wide screens: one row per section, each at least
/// 56 tall, icon and word together.
class _SideBar extends StatelessWidget {
  const _SideBar({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 248,
      child: ListView(
        key: const Key('admin-nav'),
        padding: const EdgeInsets.all(12),
        children: [
          for (final (i, s) in AdminSection.values.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Semantics(
                selected: i == selected,
                child: ListTile(
                  selected: i == selected,
                  // Same colours as the rest of the app's selected items.
                  selectedTileColor: scheme.primary,
                  selectedColor: scheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: Icon(s.icon),
                  title: Text(s.title(l10n)),
                  onTap: () => onSelected(i),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
