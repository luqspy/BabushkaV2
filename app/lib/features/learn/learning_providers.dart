import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/learning_models.dart';
import '../../core/backend/models.dart';

/// Courses and the signed-in senior's progress. Loaded once and refreshed
/// after each finished lesson (only this senior changes their progress, so
/// there is nothing to listen for).
final learningProvider = FutureProvider<Learning>((ref) async {
  // Reload for a different user (sign-out, then another senior signs in).
  await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (backend == null) {
    throw const BackendException(BackendError.unknown, 'No server');
  }
  return backend.fetchLearning();
});
