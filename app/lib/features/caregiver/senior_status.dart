import 'package:flutter/material.dart';

import '../../core/backend/health_models.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../health/health_logic.dart';

/// The one most important thing about a senior today, for a caregiver:
/// an open SOS, then the check-in. Always an icon and a word (never colour
/// alone).
StatusLabel seniorTodayStatus(
  BuildContext context, {
  required Link link,
  required SeniorHealth health,
  required DateTime now,
}) {
  final l10n = AppLocalizations.of(context);
  final colors = BabushkaColors.of(context);
  final warn = colors.badgeIcons[BadgeTone.amber]!;
  final danger = Theme.of(context).colorScheme.error;
  final sos = health.openSos;
  if (sos != null) {
    return StatusLabel(
      icon: Icons.emergency_rounded,
      text: l10n.sosPressedAt(clockText(context, sos.createdAt)),
      color: danger,
    );
  }
  if (!link.canReceiveAlerts) {
    return StatusLabel(
      icon: Icons.visibility_off_rounded,
      text: l10n.checkInNotShared,
      color: colors.muted,
    );
  }
  final today = checkInToday(health, now);
  return switch (today.state) {
    CheckInState.done => StatusLabel(
      icon: Icons.check_circle_rounded,
      text: l10n.checkedInAt(clockText(context, today.checkIn!.createdAt)),
      color: colors.success,
    ),
    CheckInState.waiting => StatusLabel(
      icon: Icons.schedule_rounded,
      text: l10n.checkInWaiting(minutesText(context, health.checkInDueBy)),
      color: colors.muted,
    ),
    CheckInState.missed => StatusLabel(
      icon: Icons.warning_amber_rounded,
      text: l10n.checkInMissed(minutesText(context, health.checkInDueBy)),
      color: warn,
    ),
  };
}

/// "Very good", "Okay"… for a 1–5 mood.
String moodText(AppLocalizations l10n, int mood) => switch (mood) {
  5 => l10n.moodVeryGood,
  4 => l10n.moodGood,
  3 => l10n.moodOkay,
  2 => l10n.moodNotGood,
  _ => l10n.moodBad,
};
