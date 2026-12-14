import 'dart:math' as math;

import '../../core/backend/location_models.dart';
import '../../core/backend/models.dart';

/// The safe-zone sizes offered first (metres): Small, Medium, Large.
const radiusPresets = [100, 300, 1000];

/// Great-circle distance in metres (same formula as `public.distance_m`).
double distanceM(GeoPoint a, GeoPoint b) {
  const r = 6371008.8;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(b.latitude - a.latitude);
  final dLng = rad(b.longitude - a.longitude);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.latitude)) *
          math.cos(rad(b.latitude)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.sqrt(h));
}

/// Corners a drawn safe place may have.
const minCorners = 3;
const maxCorners = 12;

/// Why a drawn shape can't be used (same rules as the database's
/// `boundary_problem`).
enum BoundaryProblem {
  /// Fewer than [minCorners] or more than [maxCorners].
  corners,

  /// Two sides cross, like a bow-tie.
  crossing,

  /// Thinner than about 50 m: GPS can't tell inside from outside.
  narrow,

  /// More than 5 km from its middle to a corner.
  large,
}

/// Metres east (x) and north (y) of [origin], on a flat map. Exact enough
/// for places a few kilometres across.
({double x, double y}) _flat(GeoPoint p, GeoPoint origin) => (
  x:
      (p.longitude - origin.longitude) *
      111320 *
      math.cos(origin.latitude * math.pi / 180),
  y: (p.latitude - origin.latitude) * 110540,
);

GeoPoint _middle(List<GeoPoint> corners) => GeoPoint(
  corners.map((c) => c.latitude).reduce((a, b) => a + b) / corners.length,
  corners.map((c) => c.longitude).reduce((a, b) => a + b) / corners.length,
);

BoundaryProblem? boundaryProblem(List<GeoPoint> corners) {
  final n = corners.length;
  if (n < minCorners || n > maxCorners) return BoundaryProblem.corners;
  final mid = _middle(corners);
  final p = [for (final c in corners) _flat(c, mid)];
  if (p.any((q) => math.sqrt(q.x * q.x + q.y * q.y) > 5000)) {
    return BoundaryProblem.large;
  }
  double cross(int a, int b, int c) =>
      (p[b].x - p[a].x) * (p[c].y - p[a].y) -
      (p[b].y - p[a].y) * (p[c].x - p[a].x);
  for (var i = 0; i < n; i++) {
    for (var j = i + 1; j < n; j++) {
      final a = i, b = (i + 1) % n, c = j, d = (j + 1) % n;
      if (b == c || d == a) continue;
      if (cross(a, b, c).sign * cross(a, b, d).sign < 0 &&
          cross(c, d, a).sign * cross(c, d, b).sign < 0) {
        return BoundaryProblem.crossing;
      }
    }
  }
  var area = 0.0;
  var perimeter = 0.0;
  for (var i = 0; i < n; i++) {
    final j = (i + 1) % n;
    area += p[i].x * p[j].y - p[j].x * p[i].y;
    perimeter += math.sqrt(
      math.pow(p[j].x - p[i].x, 2) + math.pow(p[j].y - p[i].y, 2),
    );
  }
  // 2 × area ÷ perimeter: 25 m for a 50 m square.
  if (area.abs() / perimeter < 25) return BoundaryProblem.narrow;
  return null;
}

/// The middle and size the database stores for a drawn shape.
({GeoPoint center, int radiusM}) boundaryShape(List<GeoPoint> corners) {
  final mid = _middle(corners);
  final far = corners.map((c) => distanceM(mid, c)).reduce(math.max);
  return (center: mid, radiusM: far.ceil().clamp(50, 5000));
}

/// Whether [at] is inside a drawn shape, and how far it is from the
/// nearest side (same as the database's `boundary_position`).
({bool inside, double edgeM}) boundaryPosition(
  List<GeoPoint> corners,
  GeoPoint at,
) {
  final p = [for (final c in corners) _flat(c, at)];
  var inside = false;
  var edge = double.infinity;
  for (var i = 0; i < p.length; i++) {
    final a = p[i], b = p[(i + 1) % p.length];
    if ((a.y > 0) != (b.y > 0) &&
        0 < (b.x - a.x) * (0 - a.y) / (b.y - a.y) + a.x) {
      inside = !inside;
    }
    final dx = b.x - a.x, dy = b.y - a.y;
    final len = dx * dx + dy * dy;
    final t = len == 0 ? 0.0 : ((-a.x * dx - a.y * dy) / len).clamp(0.0, 1.0);
    edge = math.min(
      edge,
      math.sqrt(math.pow(a.x + t * dx, 2) + math.pow(a.y + t * dy, 2)),
    );
  }
  return (inside: inside, edgeM: edge);
}

/// The zone the senior is in now (the smallest, if zones overlap).
SafeZone? zoneNow(SeniorLocation location) {
  final inside = [
    for (final z in location.zones)
      if (location.inside[z.id] ?? false) z,
  ]..sort((a, b) => a.radiusM.compareTo(b.radiusM));
  return inside.firstOrNull;
}

/// The closest zone to the last position, and how far it is.
({SafeZone zone, double metres})? nearestZone(SeniorLocation location) {
  final at = location.lastPing?.point;
  if (at == null || location.zones.isEmpty) return null;
  final ranked = [
    for (final z in location.zones) (zone: z, metres: distanceM(at, z.center)),
  ]..sort((a, b) => a.metres.compareTo(b.metres));
  return ranked.first;
}

/// The senior left a safe zone and has not arrived at one since: the
/// caregiver's alert. It stays until they arrive somewhere (not on a timer).
ZoneEvent? awayFrom(SeniorLocation location) {
  final last = location.events.firstOrNull;
  if (last == null || last.entered || location.zone(last.zoneId) == null) {
    return null;
  }
  return last;
}

/// The family members who can see the senior's location.
List<Link> sharingWith(List<Link> links) => [
  for (final l in links)
    if (l.canViewLocation) l,
];
