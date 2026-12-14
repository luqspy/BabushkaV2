import 'package:flutter/foundation.dart';

/// A place on Earth, in degrees.
@immutable
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}

/// A reading from the phone's GPS: where, and how sure (in metres).
@immutable
class LocationFix {
  const LocationFix(this.point, {this.accuracyM});

  final GeoPoint point;
  final double? accuracyM;
}

/// One position the senior's phone sent (`public.location_pings`).
@immutable
class LocationPing {
  const LocationPing({
    required this.point,
    required this.recordedAt,
    this.accuracyM,
    this.batteryPct,
  });

  final GeoPoint point;
  final DateTime recordedAt;
  final double? accuracyM;
  final int? batteryPct;
}

/// A safe zone (`public.geofences`): a named circle on the map.
@immutable
class SafeZone {
  const SafeZone({
    required this.id,
    required this.seniorId,
    required this.name,
    required this.center,
    required this.radiusM,
    this.boundary,
  });

  final String id;
  final String seniorId;
  final String name;

  /// For a drawn shape: the middle of its corners (set by the database).
  final GeoPoint center;

  /// For a drawn shape: the distance to its farthest corner.
  final int radiusM;

  /// The corners of a shape drawn on the map, in order around it; null for
  /// a circle.
  final List<GeoPoint>? boundary;

  bool get isDrawn => boundary != null;
}

/// What the zone form saves. [id] is null for a new zone.
@immutable
class ZoneDraft {
  const ZoneDraft({
    this.id,
    required this.seniorId,
    required this.name,
    required this.center,
    required this.radiusM,
    this.boundary,
  });

  final String? id;
  final String seniorId;
  final String name;
  final GeoPoint center;
  final int radiusM;

  /// Corners of a drawn shape, or null for a circle. The database then
  /// works out [center] and [radiusM] itself.
  final List<GeoPoint>? boundary;
}

/// The senior arrived at or left a safe zone. Written by the database from
/// the positions (`detect_geofence_events`), never by the phone.
@immutable
class ZoneEvent {
  const ZoneEvent({
    required this.id,
    required this.zoneId,
    required this.entered,
    required this.occurredAt,
  });

  final int id;
  final String zoneId;
  final bool entered;
  final DateTime occurredAt;
}

/// Everything the location screens show for one senior, loaded together.
/// Without location access a caregiver gets nothing here (row-level
/// security), and the screens say the senior does not share it.
@immutable
class SeniorLocation {
  const SeniorLocation({
    this.lastPing,
    this.zones = const [],
    this.inside = const {},
    this.events = const [],
  });

  final LocationPing? lastPing;
  final List<SafeZone> zones;

  /// Zone id → whether the senior is in it now (unknown zones are missing).
  final Map<String, bool> inside;

  /// The last 7 days, newest first.
  final List<ZoneEvent> events;

  SafeZone? zone(String id) => zones.where((z) => z.id == id).firstOrNull;
}
