import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/backend/location_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../health/health_logic.dart';
import 'location_logic.dart';

/// "Just now", "5 minutes ago", "today at 9:10 AM", "yesterday at…",
/// "3 Dec at…": how long ago, in words (never a raw timestamp).
String agoText(BuildContext context, DateTime time, DateTime now) {
  final l10n = AppLocalizations.of(context);
  final minutes = now.difference(time).inMinutes;
  if (minutes < 1) return l10n.justNow;
  if (minutes < 60) return l10n.minutesAgo(minutes);
  return whenText(context, time, now);
}

/// "9:10 AM" today, "yesterday at 9:10 AM", or "3 Dec at 9:10 AM".
String whenText(BuildContext context, DateTime time, DateTime now) {
  final l10n = AppLocalizations.of(context);
  final clock = clockText(context, time);
  final days = dateOnly(now).difference(dateOnly(time)).inDays;
  if (days <= 0) return l10n.todayAt(clock);
  if (days == 1) return l10n.yesterdayAt(clock);
  final locale = Localizations.localeOf(context).toLanguageTag();
  return l10n.dayAt(DateFormat.MMMd(locale).format(time), clock);
}

/// "80 m", "1.2 km".
String distanceText(AppLocalizations l10n, double metres) {
  if (metres < 1000) {
    final rounded = metres < 100 ? metres.round() : (metres / 10).round() * 10;
    return l10n.metres(rounded);
  }
  // "1 km", "1.2 km", "12 km" (no "1.0").
  final tenths = (metres / 100).round();
  final km = tenths >= 100 || tenths % 10 == 0
      ? (tenths / 10).round().toString()
      : (tenths / 10).toStringAsFixed(1);
  return l10n.kilometres(km);
}

/// "Small (100 m)", "Medium (300 m)", "Large (1 km)", or just "200 m".
/// A safe place's size in words: "Medium (300 m)", or "Own shape".
String zoneSizeText(AppLocalizations l10n, SafeZone zone) =>
    zone.isDrawn ? l10n.zoneOwnShape : radiusText(l10n, zone.radiusM);

String radiusText(AppLocalizations l10n, int radius) {
  final size = distanceText(l10n, radius.toDouble());
  return switch (radiusPresets.indexOf(radius)) {
    0 => l10n.zoneSmall(size),
    1 => l10n.zoneMedium(size),
    2 => l10n.zoneLarge(size),
    _ => size,
  };
}

/// "Mak Siti left Home at 3:10 PM" / "… arrived at Home …".
String zoneEventText(
  BuildContext context, {
  required String name,
  required String zone,
  required ZoneEvent event,
  required DateTime now,
}) {
  final l10n = AppLocalizations.of(context);
  final when = whenText(context, event.occurredAt, now);
  return event.entered
      ? l10n.zoneArrived(name, zone, when)
      : l10n.zoneLeft(name, zone, when);
}

/// Where the senior is, in words: "At Home", "1.2 km from Home", …
String whereNowText(AppLocalizations l10n, SeniorLocation location) {
  if (location.lastPing == null) return l10n.noLocationYet;
  final zone = zoneNow(location);
  if (zone != null) return l10n.atZone(zone.name);
  final nearest = nearestZone(location);
  if (nearest != null) {
    return l10n.distanceFromZone(
      distanceText(l10n, nearest.metres),
      nearest.zone.name,
    );
  }
  return l10n.locationReceived;
}

/// "Last seen 5 minutes ago. Battery 64%."
String lastSeenText(BuildContext context, LocationPing ping, DateTime now) {
  final l10n = AppLocalizations.of(context);
  final seen = l10n.lastSeen(agoText(context, ping.recordedAt, now));
  final battery = ping.batteryPct;
  return battery == null ? seen : '$seen ${l10n.batteryLevel(battery)}';
}
