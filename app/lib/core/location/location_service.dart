import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';

import '../backend/location_models.dart';

/// Whether Babushka may read this phone's location.
enum LocationAccess {
  /// Allowed (at least while the app is in use).
  allowed,

  /// Not allowed yet: the phone can still ask.
  notAllowed,

  /// Refused for good: only the phone's settings can change it.
  blocked,

  /// The phone's location (GPS) is switched off.
  serviceOff,
}

/// Words for the notification Android shows while location is being shared
/// in the background. It cannot be hidden, which is the point: the senior can
/// always see that sharing is on.
@immutable
class SharingNotice {
  const SharingNotice({required this.title, required this.body});

  final String title;
  final String body;
}

/// A place found by typing an address.
@immutable
class AddressMatch {
  const AddressMatch(this.point, this.label);

  final GeoPoint point;
  final String label;
}

/// The phone's GPS, behind an interface so widget tests can use a fake.
abstract interface class LocationService {
  /// Typing an address works through the phone's own (free) geocoder; the
  /// web build has none.
  bool get canSearchAddress;

  /// Whether sharing continues when the app is in the background (a phone
  /// with a visible notification); in a browser only while the page is open.
  bool get sharesInBackground;

  Future<LocationAccess> access();

  /// Shows the phone's permission prompt (when it still can).
  Future<LocationAccess> requestAccess();

  /// One reading, or null if none arrives within [timeLimit].
  Future<LocationFix?> current({Duration timeLimit});

  /// Readings as the phone moves (about every 50 m).
  Stream<LocationFix> watch(SharingNotice notice);

  Future<int?> batteryPercent();

  /// Up to three places for [text], with a readable label each.
  Future<List<AddressMatch>> searchAddress(String text, Locale locale);

  /// Opens the phone's settings for this app (or for location, when the
  /// phone's location is off).
  Future<void> openSettings(LocationAccess access);
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => GeolocatorLocationService(),
);

/// [LocationService] using geolocator, geocoding and battery_plus.
class GeolocatorLocationService implements LocationService {
  final _battery = Battery();

  @override
  bool get canSearchAddress => !kIsWeb;

  @override
  bool get sharesInBackground => !kIsWeb;

  @override
  Future<LocationAccess> access() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationAccess.serviceOff;
      }
      return _from(await Geolocator.checkPermission());
    } on Object catch (e) {
      // Some browsers cannot say; asking (requestAccess) still works there.
      debugPrint('Location access check failed: $e');
      return LocationAccess.notAllowed;
    }
  }

  @override
  Future<LocationAccess> requestAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceOff;
    }
    return _from(await Geolocator.requestPermission());
  }

  static LocationAccess _from(LocationPermission p) => switch (p) {
    LocationPermission.always ||
    LocationPermission.whileInUse => LocationAccess.allowed,
    LocationPermission.deniedForever => LocationAccess.blocked,
    _ => LocationAccess.notAllowed,
  };

  static LocationFix _fix(Position p) => LocationFix(
    GeoPoint(p.latitude, p.longitude),
    accuracyM: p.accuracy > 0 ? p.accuracy : null,
  );

  @override
  Future<LocationFix?> current({
    Duration timeLimit = const Duration(seconds: 8),
  }) async {
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(timeLimit: timeLimit),
      );
      return _fix(p);
    } on Object {
      final last = kIsWeb ? null : await Geolocator.getLastKnownPosition();
      return last == null ? null : _fix(last);
    }
  }

  @override
  Stream<LocationFix> watch(SharingNotice notice) {
    const distance = 50;
    final LocationSettings settings = switch (defaultTargetPlatform) {
      _ when kIsWeb => const LocationSettings(distanceFilter: distance),
      TargetPlatform.android => AndroidSettings(
        distanceFilter: distance,
        intervalDuration: const Duration(minutes: 1),
        foregroundNotificationConfig: ForegroundNotificationConfig(
          notificationTitle: notice.title,
          notificationText: notice.body,
          notificationChannelName: notice.title,
          setOngoing: true,
        ),
      ),
      TargetPlatform.iOS => AppleSettings(
        distanceFilter: distance,
        activityType: ActivityType.otherNavigation,
        showBackgroundLocationIndicator: true,
      ),
      _ => const LocationSettings(distanceFilter: distance),
    };
    return Geolocator.getPositionStream(locationSettings: settings).map(_fix);
  }

  @override
  Future<int?> batteryPercent() async {
    try {
      return await _battery.batteryLevel;
    } on Object {
      return null;
    }
  }

  @override
  Future<List<AddressMatch>> searchAddress(String text, Locale locale) async {
    if (!canSearchAddress) return const [];
    final geocoder = geo.Geocoding(locale: locale);
    final found = await geocoder.locationFromAddress(text);
    return [
      for (final l in found.take(3))
        AddressMatch(
          GeoPoint(l.latitude, l.longitude),
          await _label(geocoder, l.latitude, l.longitude) ?? text,
        ),
    ];
  }

  static Future<String?> _label(
    geo.Geocoding geocoder,
    double lat,
    double lng,
  ) async {
    try {
      final p = (await geocoder.placemarkFromCoordinates(lat, lng)).firstOrNull;
      if (p == null) return null;
      final parts = [
        p.name,
        p.street,
        p.locality,
        p.administrativeArea,
      ].whereType<String>().where((s) => s.trim().isNotEmpty).toSet();
      return parts.isEmpty ? null : parts.join(', ');
    } on Object {
      return null;
    }
  }

  @override
  Future<void> openSettings(LocationAccess access) async {
    if (access == LocationAccess.serviceOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
