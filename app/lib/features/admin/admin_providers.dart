import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/admin_models.dart';
import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/models/user_role.dart';

/// The admin console's data (Sprint 7). None of these retry by themselves:
/// a refusal (not an admin) should show at once, and the admin has a
/// Refresh or Try again button.
Backend _backend(Ref ref) {
  final backend = ref.watch(backendProvider);
  if (backend == null) {
    throw const BackendException(BackendError.unknown, 'No server');
  }
  return backend;
}

final adminStatsProvider = FutureProvider<AdminStats>(retry: (_, _) => null, (
  ref,
) async {
  await ref.watch(authUserIdProvider.future);
  return _backend(ref).fetchAdminStats();
});

/// What the Users search asks for.
typedef UserSearch = ({String query, UserRole? role, bool? suspended});

final userSearchProvider = FutureProvider.family<List<AdminUser>, UserSearch>(
  retry: (_, _) => null,
  (ref, search) async {
    await ref.watch(authUserIdProvider.future);
    return _backend(ref).findUsers(
      query: search.query,
      role: search.role,
      suspended: search.suspended,
    );
  },
);

final userDetailsProvider = FutureProvider.family<AdminUserDetails, String>(
  retry: (_, _) => null,
  (ref, id) async {
    await ref.watch(authUserIdProvider.future);
    return _backend(ref).fetchUserDetails(id);
  },
);

final channelBansProvider = FutureProvider<List<ChannelBan>>(
  retry: (_, _) => null,
  (ref) async {
    await ref.watch(authUserIdProvider.future);
    return _backend(ref).fetchChannelBans();
  },
);

final auditFiltersProvider = FutureProvider<AuditFilters>(
  retry: (_, _) => null,
  (ref) async {
    await ref.watch(authUserIdProvider.future);
    return _backend(ref).fetchAuditFilters();
  },
);

final auditPageProvider = FutureProvider.family<AuditPage, AuditQuery>(
  retry: (_, _) => null,
  (ref, query) async {
    await ref.watch(authUserIdProvider.future);
    return _backend(ref).fetchAuditLog(query);
  },
);

final adminCoursesProvider = FutureProvider<List<AdminCourse>>(
  retry: (_, _) => null,
  (ref) async {
    await ref.watch(authUserIdProvider.future);
    return _backend(ref).fetchAdminCourses();
  },
);

final editableCourseProvider = FutureProvider.family<EditableCourse, String>(
  retry: (_, _) => null,
  (ref, id) async {
    await ref.watch(authUserIdProvider.future);
    return _backend(ref).fetchCourseForEditing(id);
  },
);

/// After any change to people: lists, pages, bans and the log refresh.
void invalidatePeople(WidgetRef ref) => ref
  ..invalidate(userSearchProvider)
  ..invalidate(userDetailsProvider)
  ..invalidate(channelBansProvider)
  ..invalidate(auditPageProvider)
  ..invalidate(auditFiltersProvider)
  ..invalidate(adminStatsProvider);

/// After any change to courses.
void invalidateCourses(WidgetRef ref) => ref
  ..invalidate(adminCoursesProvider)
  ..invalidate(editableCourseProvider)
  ..invalidate(auditPageProvider)
  ..invalidate(auditFiltersProvider)
  ..invalidate(adminStatsProvider);
