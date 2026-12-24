import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/admin_person_screen.dart';
import '../../features/admin/admin_shell_screen.dart';
import '../../features/admin/course_editor_screen.dart';
import '../../features/admin/lesson_editor_screen.dart';
import '../../features/auth/auth_flow_screen.dart';
import '../../features/auth/consent_screen.dart';
import '../../features/auth/needs_account_screen.dart';
import '../../features/auth/starting_screen.dart';
import '../../features/caregiver/caregiver_home_screen.dart';
import '../../features/chat/blocked_people_screen.dart';
import '../../features/chat/chat_screen.dart';
import '../../features/chat/friends_screen.dart';
import '../../features/chat/groups_screen.dart';
import '../../features/chat/messages_screen.dart';
import '../../features/checkin/checkin_screen.dart';
import '../../features/family/caregiver_link_screen.dart';
import '../../features/family/caregiver_senior_screen.dart';
import '../../features/family/link_permissions_screen.dart';
import '../../features/family/scan_code_screen.dart';
import '../../features/family/senior_family_screen.dart';
import '../../features/ai/companion_screen.dart';
import '../../features/ai/course_helper_screen.dart';
import '../../features/ai/memory_book.dart';
import '../backend/ai_models.dart';
import '../../features/ai/scam_check_screen.dart';
import '../../features/ai/shared_stories.dart';
import '../../features/learn/badges_screen.dart';
import '../../features/learn/course_screen.dart';
import '../../features/learn/learn_screen.dart';
import '../../features/learn/lesson_screen.dart';
import '../../features/learn/quiz_screen.dart';
import '../../features/location/my_location_screen.dart';
import '../../features/location/senior_map_screen.dart';
import '../../features/location/zone_form_screen.dart';
import '../../features/location/zone_list_screen.dart';
import '../../features/medicine/medicine_form_screen.dart';
import '../../features/medicine/medicine_list_screen.dart';
import '../../features/medicine/medicine_today_screen.dart';
import '../../features/reminders/reminders_screen.dart';
import '../../features/senior/senior_home_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/sos/sos_screen.dart';
import '../../features/welcome/welcome_screen.dart';
import '../backend/backend.dart';
import '../backend/models.dart';

/// Pages anyone may open while signed out.
const _publicPaths = {'/', '/sign-in', '/sign-up', '/settings'};

/// Where the app should be, given who is signed in. Null means "stay".
///
/// - Preview (no server): every screen is open, as in Sprint 0.
/// - Signed out: only the public pages.
/// - Signed in but still loading (or loading failed): /starting, which
///   shows a spinner, or the error with "Try again".
/// - Privacy notice not yet agreed: /consent.
/// - Otherwise each role stays in its own area; the shared pages
///   (/settings) is open to all.
@visibleForTesting
String? authRedirect({
  required String location,
  required bool hasBackend,
  required AsyncValue<String?> userId,
  required AsyncValue<Profile?> profile,
  required AsyncValue<TermsAnswer?> terms,
}) {
  String? stayOn(String path) => location == path ? null : path;

  if (!hasBackend) {
    const needsServer = {'/sign-in', '/sign-up', '/consent', '/starting'};
    return needsServer.contains(location) ? '/' : null;
  }

  if (!userId.hasValue) return stayOn('/starting');
  final id = userId.value;
  if (id == null) return _publicPaths.contains(location) ? null : '/';

  // Only trust answers that belong to this user (not the previous one).
  final p = profile.value;
  final t = terms.value;
  if (p == null || p.id != id || t == null || t.userId != id) {
    return stayOn('/starting');
  }
  if (!t.accepted) return stayOn('/consent');

  if (location == '/settings') return null;
  final home = p.role.homePath;
  if (location == home || location.startsWith('$home/')) return null;
  return home;
}

/// Route table. Re-checks [authRedirect] whenever sign-in state, the profile
/// or the privacy answer changes.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  void bump(_, _) => refresh.value++;
  ref
    ..listen(authUserIdProvider, bump)
    ..listen(profileProvider, bump)
    ..listen(termsAcceptedProvider, bump)
    ..onDispose(refresh.dispose);

  final hasBackend = ref.read(backendProvider) != null;
  String myId() => ref.read(backendProvider)?.currentUserId ?? '';
  GoRoute needsAccount(
    String path,
    GoRouterWidgetBuilder builder, {
    List<RouteBase> routes = const [],
  }) => GoRoute(
    path: path,
    builder: hasBackend ? builder : (_, _) => const NeedsAccountScreen(),
    routes: routes,
  );

  final router = GoRouter(
    // The web build is the admin console; phones start at the welcome screen.
    initialLocation: kIsWeb ? '/admin' : '/',
    refreshListenable: refresh,
    redirect: (_, state) => authRedirect(
      location: state.matchedLocation,
      hasBackend: hasBackend,
      userId: ref.read(authUserIdProvider),
      profile: ref.read(profileProvider),
      terms: ref.read(termsAcceptedProvider),
    ),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: '/sign-up',
        builder: (_, _) => const AuthFlowScreen(mode: AuthMode.signUp),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (_, _) => const AuthFlowScreen(mode: AuthMode.signIn),
      ),
      GoRoute(path: '/starting', builder: (_, _) => const StartingScreen()),
      GoRoute(path: '/consent', builder: (_, _) => const ConsentScreen()),
      GoRoute(
        path: '/senior',
        builder: (_, _) => const SeniorHomeScreen(),
        routes: [
          needsAccount('family', (_, _) => const SeniorFamilyScreen()),
          needsAccount('check-in', (_, _) => const CheckInScreen()),
          needsAccount('sos', (_, _) => const SosScreen()),
          needsAccount('reminders', (_, _) => const RemindersScreen()),
          needsAccount('location', (_, _) => const MyLocationScreen()),
          // Learning: catalogue, badges, a course, a lesson, its questions.
          needsAccount(
            'learn',
            (_, _) => const LearnScreen(),
            routes: [
              needsAccount('badges', (_, _) => const BadgesScreen()),
              needsAccount(
                ':courseId',
                (_, state) =>
                    CourseScreen(courseId: state.pathParameters['courseId']!),
                routes: [
                  needsAccount(
                    ':lessonId',
                    (_, state) => LessonScreen(
                      courseId: state.pathParameters['courseId']!,
                      lessonId: state.pathParameters['lessonId']!,
                    ),
                    routes: [
                      needsAccount(
                        'quiz',
                        (_, state) => QuizScreen(
                          courseId: state.pathParameters['courseId']!,
                          lessonId: state.pathParameters['lessonId']!,
                        ),
                      ),
                      needsAccount(
                        'ask',
                        (_, state) => CourseHelperScreen(
                          courseId: state.pathParameters['courseId']!,
                          lessonId: state.pathParameters['lessonId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // AI (Sprint 5).
          needsAccount('companion', (_, _) => const CompanionScreen()),
          needsAccount('scam-check', (_, _) => const ScamCheckScreen()),
          // Memory book (Sprint 5.5).
          needsAccount(
            'memories',
            (_, _) => const MemoryBookScreen(),
            routes: [
              needsAccount('new', (_, state) {
                final q = state.uri.queryParameters;
                return NewMemoryScreen(
                  topic: MemoryTopic.values
                      .where((t) => t.name == q['topic'])
                      .firstOrNull,
                  about: q['about'],
                  storyId: q['story'],
                );
              }),
              needsAccount(
                ':storyId',
                (_, state) => StoryScreen(
                  storyId: state.pathParameters['storyId']!,
                  justSaved: state.uri.queryParameters['saved'] == '1',
                ),
              ),
            ],
          ),
          // Messaging (Sprint 6): chats, groups, people she blocked; friends
          // and the Messages inbox (Sprint 6.1).
          needsAccount(
            'chat',
            (_, _) => const MessagesScreen(),
            routes: [
              needsAccount(
                ':otherId',
                (_, state) => ChatScreen.family(
                  otherId: state.pathParameters['otherId']!,
                  draft: state.uri.queryParameters['draft'],
                ),
              ),
            ],
          ),
          needsAccount(
            'groups',
            (_, _) => const GroupsScreen(),
            routes: [
              needsAccount(
                ':channelId',
                (_, state) => ChatScreen.group(
                  channelId: state.pathParameters['channelId']!,
                ),
              ),
            ],
          ),
          needsAccount('blocked', (_, _) => const BlockedPeopleScreen()),
          needsAccount('friends', (_, _) => const FriendsScreen()),
          needsAccount('medicine', (_, _) => const MedicineTodayScreen()),
          needsAccount(
            'medicine/list',
            (_, _) => MedicineListScreen(
              seniorId: myId(),
              basePath: '/senior/medicine',
            ),
          ),
          needsAccount(
            'medicine/add',
            (_, _) => MedicineFormScreen(seniorId: myId()),
          ),
          needsAccount(
            'medicine/:medicineId',
            (_, state) => MedicineFormScreen(
              seniorId: myId(),
              medicineId: state.pathParameters['medicineId'],
            ),
          ),
          GoRoute(
            path: 'family/:caregiverId',
            builder: (_, state) => LinkPermissionsScreen(
              caregiverId: state.pathParameters['caregiverId']!,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/caregiver',
        builder: (_, _) => const CaregiverHomeScreen(),
        routes: [
          needsAccount('link', (_, _) => const CaregiverLinkScreen()),
          GoRoute(path: 'link/scan', builder: (_, _) => const ScanCodeScreen()),
          GoRoute(
            path: 'senior/:seniorId',
            builder: (_, state) => CaregiverSeniorScreen(
              seniorId: state.pathParameters['seniorId']!,
            ),
            routes: [
              GoRoute(
                path: 'chat',
                builder: (_, state) => ChatScreen.family(
                  otherId: state.pathParameters['seniorId']!,
                  draft: state.uri.queryParameters['draft'],
                ),
              ),
              GoRoute(
                path: 'checkin',
                builder: (_, state) => CaregiverCheckInScreen(
                  seniorId: state.pathParameters['seniorId']!,
                ),
              ),
              GoRoute(
                path: 'medicine',
                builder: (_, state) => CaregiverMedicineScreen(
                  seniorId: state.pathParameters['seniorId']!,
                ),
              ),
              GoRoute(
                path: 'sharing',
                builder: (_, state) => CaregiverSharingScreen(
                  seniorId: state.pathParameters['seniorId']!,
                ),
              ),
              GoRoute(
                path: 'medicines',
                builder: (_, state) => MedicineListScreen(
                  seniorId: state.pathParameters['seniorId']!,
                  basePath:
                      '/caregiver/senior/${state.pathParameters['seniorId']}'
                      '/medicines',
                  forCaregiver: true,
                ),
              ),
              GoRoute(
                path: 'medicines/add',
                builder: (_, state) => MedicineFormScreen(
                  seniorId: state.pathParameters['seniorId']!,
                ),
              ),
              GoRoute(
                path: 'medicines/:medicineId',
                builder: (_, state) => MedicineFormScreen(
                  seniorId: state.pathParameters['seniorId']!,
                  medicineId: state.pathParameters['medicineId'],
                ),
              ),
              GoRoute(
                path: 'stories',
                builder: (_, state) => SharedStoriesScreen(
                  seniorId: state.pathParameters['seniorId']!,
                ),
                routes: [
                  GoRoute(
                    path: ':storyId',
                    builder: (_, state) => SharedStoryScreen(
                      seniorId: state.pathParameters['seniorId']!,
                      storyId: state.pathParameters['storyId']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: 'map',
                builder: (_, state) => SeniorMapScreen(
                  seniorId: state.pathParameters['seniorId']!,
                ),
              ),
              GoRoute(
                path: 'zones',
                builder: (_, state) =>
                    ZoneListScreen(seniorId: state.pathParameters['seniorId']!),
              ),
              GoRoute(
                path: 'zones/add',
                builder: (_, state) =>
                    ZoneFormScreen(seniorId: state.pathParameters['seniorId']!),
              ),
              GoRoute(
                path: 'zones/:zoneId',
                builder: (_, state) => ZoneFormScreen(
                  seniorId: state.pathParameters['seniorId']!,
                  zoneId: state.pathParameters['zoneId'],
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/admin',
        builder: (_, _) => const AdminShellScreen(),
        routes: [
          needsAccount(
            'users/:id',
            (_, state) =>
                AdminPersonScreen(userId: state.pathParameters['id']!),
          ),
          needsAccount(
            'courses/:courseId',
            (_, state) =>
                CourseEditorScreen(courseId: state.pathParameters['courseId']!),
            routes: [
              needsAccount(
                'lessons/:lessonId',
                (_, state) => LessonEditorScreen(
                  courseId: state.pathParameters['courseId']!,
                  lessonId: state.pathParameters['lessonId']!,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
