import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';

/// Features that appear in the navigation but are delivered in a later sprint
/// (see docs/IMPLEMENTATION_PLAN.md). Opening one shows what it will do and
/// when, instead of a button that silently does nothing.
///
/// Remove an entry once its sprint ships and route to the real screen.
enum PlannedFeature {
  linkSenior(sprint: 1, icon: Icons.link_rounded),
  checkIn(sprint: 2, icon: Icons.check_circle_rounded),
  medicine(sprint: 2, icon: Icons.medication_rounded),
  reminders(sprint: 2, icon: Icons.notifications_rounded),
  sos(sprint: 2, icon: Icons.emergency_rounded),
  learn(sprint: 4, icon: Icons.menu_book_rounded),
  scamCheck(sprint: 5, icon: Icons.report_problem_rounded),
  companion(sprint: 5, icon: Icons.forum_rounded),
  familyChat(sprint: 6, icon: Icons.family_restroom_rounded),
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
    linkSenior => l10n.addSenior,
    checkIn => l10n.tileImOk,
    medicine => l10n.tileMedicine,
    reminders => l10n.reminders,
    sos => l10n.sosButton,
    learn => l10n.tileLearn,
    scamCheck => l10n.tileScamCheck,
    companion => l10n.tileCompanion,
    familyChat => l10n.tileChat,
    adminDashboard => l10n.adminDashboard,
    adminUsers => l10n.adminUsers,
    adminCourses => l10n.adminCourses,
    adminModeration => l10n.adminModeration,
  };

  String description(AppLocalizations l10n) => switch (this) {
    linkSenior => l10n.plannedLinkSenior,
    checkIn => l10n.plannedCheckIn,
    medicine => l10n.plannedMedicine,
    reminders => l10n.plannedReminders,
    sos => l10n.plannedSos,
    learn => l10n.plannedLearn,
    scamCheck => l10n.plannedScamCheck,
    companion => l10n.plannedCompanion,
    familyChat => l10n.plannedFamilyChat,
    adminDashboard => l10n.plannedAdminDashboard,
    adminUsers => l10n.plannedAdminUsers,
    adminCourses => l10n.plannedAdminCourses,
    adminModeration => l10n.plannedAdminModeration,
  };
}
