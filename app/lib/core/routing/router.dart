import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/admin_shell_screen.dart';
import '../../features/caregiver/caregiver_home_screen.dart';
import '../../features/planned/planned_feature.dart';
import '../../features/planned/planned_feature_screen.dart';
import '../../features/senior/senior_home_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/welcome/welcome_screen.dart';

/// Route table. Sprint 1 adds an auth redirect that sends signed-in users to
/// their role's home and keeps others on /.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    // The web build is the admin console; phones start at the welcome screen.
    initialLocation: kIsWeb ? '/admin' : '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/senior', builder: (_, _) => const SeniorHomeScreen()),
      GoRoute(
        path: '/caregiver',
        builder: (_, _) => const CaregiverHomeScreen(),
      ),
      GoRoute(path: '/admin', builder: (_, _) => const AdminShellScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/planned/:feature',
        redirect: (_, state) =>
            PlannedFeature.fromName(state.pathParameters['feature']) == null
            ? '/'
            : null,
        builder: (_, state) => PlannedFeatureScreen(
          feature: PlannedFeature.fromName(state.pathParameters['feature'])!,
        ),
      ),
    ],
  );
});
