import 'dart:async';
import 'dart:ui';

import 'package:babushka/core/backend/location_models.dart';
import 'package:babushka/core/location/location_service.dart';

/// [LocationService] for widget tests: the test decides what the phone
/// allows, where it is, and when it moves.
class FakeLocation implements LocationService {
  FakeLocation({
    this.accessNow = LocationAccess.notAllowed,
    this.answer = LocationAccess.allowed,
    this.here,
    this.canSearchAddress = true,
    this.sharesInBackground = true,
  });

  LocationAccess accessNow;

  /// What the permission prompt answers.
  LocationAccess answer;

  /// The current position (null: no fix).
  LocationFix? here;
  int battery = 64;
  final addresses = <String, List<AddressMatch>>{};
  final moves = StreamController<LocationFix>.broadcast();
  int prompts = 0;
  int watching = 0;
  final settingsOpened = <LocationAccess>[];

  @override
  final bool canSearchAddress;

  @override
  final bool sharesInBackground;

  /// Moves the phone (as the GPS would report).
  void moveTo(GeoPoint point, {double accuracyM = 10}) {
    here = LocationFix(point, accuracyM: accuracyM);
    moves.add(here!);
  }

  @override
  Future<LocationAccess> access() async => accessNow;

  @override
  Future<LocationAccess> requestAccess() async {
    prompts++;
    return accessNow = answer;
  }

  @override
  Future<LocationFix?> current({Duration? timeLimit}) async => here;

  @override
  Stream<LocationFix> watch(SharingNotice notice) {
    watching++;
    return moves.stream;
  }

  @override
  Future<int?> batteryPercent() async => battery;

  @override
  Future<List<AddressMatch>> searchAddress(String text, Locale locale) async =>
      addresses[text] ?? const [];

  @override
  Future<void> openSettings(LocationAccess access) async =>
      settingsOpened.add(access);
}
