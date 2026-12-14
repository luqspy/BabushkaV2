import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/location_models.dart';
import '../../core/backend/models.dart';
import '../../core/clock.dart';
import '../../core/location/location_service.dart';
import '../health/health_logic.dart';

/// The last position, safe zones and the last 7 days of zone events for one
/// senior. Reloads by itself on any change (a new position, a zone added on
/// another phone, an arrival), so the caregiver's map moves on its own.
final seniorLocationProvider = FutureProvider.family<SeniorLocation, String>((
  ref,
  seniorId,
) async {
  final backend = ref.watch(backendProvider);
  if (backend == null) {
    throw const BackendException(BackendError.unknown, 'No server');
  }
  final changes = backend
      .locationChanges(seniorId)
      .listen((_) => ref.invalidateSelf());
  ref.onDispose(changes.cancel);
  final today = dateOnly(ref.read(clockProvider)());
  return backend.fetchSeniorLocation(
    seniorId,
    since: today.subtract(const Duration(days: 7)),
  );
});

/// Whether this phone lets Babushka read its location. Invalidate after
/// asking, or when the app comes back from the phone's settings.
final locationAccessProvider = FutureProvider<LocationAccess>(
  (ref) => ref.watch(locationServiceProvider).access(),
);

/// Whether a Google map can be drawn (a Maps key was built in and, on the
/// web, Google's script loaded). `main()` sets it; tests leave it false.
final mapsAvailableProvider = Provider<bool>((ref) => false);
