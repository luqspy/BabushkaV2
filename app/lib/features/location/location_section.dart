import 'package:flutter/material.dart';

import '../../core/backend/location_models.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import 'location_format.dart';
import 'location_logic.dart';

/// Where the senior is, in words, as one status line: left a safe place
/// (the alert), at a safe place, how far from the nearest one, or nothing
/// yet. Always an icon and a word (never colour alone).
StatusLabel whereStatus(
  BuildContext context, {
  required Link link,
  required SeniorLocation location,
  required DateTime now,
}) {
  final l10n = AppLocalizations.of(context);
  final colors = BabushkaColors.of(context);
  final away = awayFrom(location);
  if (away != null) {
    return StatusLabel(
      icon: Icons.directions_walk_rounded,
      text: zoneEventText(
        context,
        name: link.otherName,
        zone: location.zone(away.zoneId)!.name,
        event: away,
        now: now,
      ),
      color: colors.badgeIcons[BadgeTone.amber]!,
    );
  }
  final inZone = zoneNow(location);
  return StatusLabel(
    icon: inZone != null ? Icons.home_rounded : Icons.place_rounded,
    text: whereNowText(l10n, location),
    color: inZone != null ? colors.success : colors.muted,
  );
}
