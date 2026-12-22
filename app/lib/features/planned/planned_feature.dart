import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';

/// Features that appear in the navigation but are delivered in a later sprint
/// (see docs/IMPLEMENTATION_PLAN.md). Opening one shows what it will do and
/// when, instead of a button that silently does nothing.
///
/// Remove an entry once its sprint ships and route to the real screen.
enum PlannedFeature {
  adminDashboard(sprint: 7, icon: Icons.insights_rounded),
  adminUsers(sprint: 7, icon: Icons.people_rounded),
  adminCourses(sprint: 7, icon: Icons.library_books_rounded),
  adminModeration(sprint: 7, icon: Icons.flag_rounded);

  const PlannedFeature({required this.sprint, required this.icon});

  final int sprint;
  final IconData icon;

  String get path => '/planned/$name';

  static PlannedFeature? fromName(String? name) {
    for (final f in values) {
      if (f.name == name) return f;
    }
    return null;
  }

  String title(AppLocalizations l10n) => switch (this) {
    adminDashboard => l10n.adminDashboard,
    adminUsers => l10n.adminUsers,
    adminCourses => l10n.adminCourses,
    adminModeration => l10n.adminModeration,
  };

  String description(AppLocalizations l10n) => switch (this) {
    adminDashboard => l10n.plannedAdminDashboard,
    adminUsers => l10n.plannedAdminUsers,
    adminCourses => l10n.plannedAdminCourses,
    adminModeration => l10n.plannedAdminModeration,
  };
}
