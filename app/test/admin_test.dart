import 'package:babushka/core/backend/admin_models.dart';
import 'package:babushka/core/backend/ai_models.dart';
import 'package:babushka/core/backend/learning_models.dart';
import 'package:babushka/core/backend/models.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'messaging_test.dart'
    show World, go, location, open, tapOn, tapText, tenAm;

// Sprint 7: the admin console, and what a paused account sees.

const wide = Size(1280, 900);

/// Any Material button (plain or with an icon) whose label is [label].
Finder button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

/// Opens a console section from the side bar.
Future<void> section(WidgetTester tester, String name) => tapOn(
  tester,
  find.descendant(
    of: find.byKey(const Key('admin-nav')),
    matching: find.text(name),
  ),
);

Future<void> enter(WidgetTester tester, String label, String text) async {
  final field = find.widgetWithText(TextField, label).first;
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump();
}

/// Types [reason] into the reason box and presses [action].
Future<void> giveReason(
  WidgetTester tester,
  String reason,
  String action,
) async {
  await tester.enterText(find.widgetWithText(TextField, 'Reason'), reason);
  await tester.pump();
  await tester.tap(find.widgetWithText(FilledButton, action));
  await tester.pumpAndSettle();
}

AdminStats smallStats() => AdminStats(
  generatedAt: tenAm,
  seniors: 12,
  caregivers: null,
  admins: null,
  suspended: null,
  active7d: 9,
  activePrev7d: 6,
  lessons30d: 0,
  lessonsPrev30d: 0,
  openReports: 2,
  weeklyActive: [
    for (var i = 11; i >= 0; i--)
      WeekCount(
        DateTime(2026, 12, 14).subtract(Duration(days: 7 * i)),
        i == 0 ? 9 : (i == 1 ? null : 0),
      ),
  ],
  courses: const [
    CourseStat(
      id: 'c1',
      title: LocalText({'en': 'Using WhatsApp'}),
      published: true,
      started: 7,
      finished: null,
    ),
  ],
  safety: const SafetyStats(sos: null, checkins: 20, dosesTaken: 40),
  community: const CommunityStats(groupMessages: 15),
);

void main() {
  group('Dashboard', () {
    testWidgets('small numbers show as fewer than 5, with a table', (
      tester,
    ) async {
      final w = World();
      w.backend
        ..statsOverride = smallStats()
        ..signInAs(w.admin);
      await open(tester, w, '/admin', size: wide);

      expect(find.text('12 seniors'), findsOneWidget);
      expect(find.text('fewer than 5 family members'), findsOneWidget);
      expect(find.textContaining('fewer than 5'), findsWidgets);
      expect(find.text('3 more than the 7 days before'), findsOneWidget);
      expect(find.text('Same as the 30 days before'), findsOneWidget);
      expect(find.text('Average quiz score: needs 5 results'), findsOneWidget);
      // Admins see totals only.
      expect(find.textContaining('Totals only'), findsWidgets);

      await tapText(tester, 'Show the numbers');
      // The hidden week is in the table too, as words.
      expect(find.text('Dec 7'), findsOneWidget);
      expect(find.text('Dec 14'), findsOneWidget);
      expect(find.text('9'), findsWidgets);
    });
  });

  group('Users', () {
    testWidgets('finds a person, pauses with a reason, and lifts it', (
      tester,
    ) async {
      final w = World();
      w.backend.signInAs(w.admin);
      final c = await open(tester, w, '/admin', size: wide);
      await section(tester, 'Users');
      await tester.enterText(
        find.widgetWithText(TextField, 'Name, email or phone'),
        'ali',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('1 person found'), findsOneWidget);
      await tapText(tester, 'Pak Ali');
      expect(location(c), '/admin/users/${w.ali.id}');
      // Health, places and chats are never shown.
      expect(find.textContaining('Health, places and chats'), findsOneWidget);

      await tapText(tester, 'Pause account');
      // Too short a reason is refused.
      await giveReason(tester, 'no', 'Pause account');
      expect(find.text('Write a reason of 5 to 300 characters.'), findsOne);
      await giveReason(tester, 'Sent scam links twice', 'Pause account');
      expect(w.ali.suspended, isTrue);
      expect(find.text('Paused'), findsWidgets);
      expect(w.backend.audit.last.action, 'user.suspended');
      expect(w.backend.audit.last.reason, 'Sent scam links twice');

      await tapText(tester, 'Lift the pause');
      await giveReason(tester, 'Spoke to his family', 'Lift the pause');
      expect(w.ali.suspended, isFalse);
      expect(w.backend.audit.last.action, 'user.unsuspended');
    });

    testWidgets('an admin cannot change their own account', (tester) async {
      final w = World();
      w.backend.signInAs(w.admin);
      await open(tester, w, '/admin/users/${w.admin.id}', size: wide);
      expect(find.textContaining('This is your own account'), findsOneWidget);
      final pause = find.widgetWithText(OutlinedButton, 'Pause account');
      expect(tester.widget<OutlinedButton>(pause).onPressed, isNull);
    });

    testWidgets('a linked senior cannot be switched to family member', (
      tester,
    ) async {
      final w = World();
      w.backend.signInAs(w.admin);
      await open(tester, w, '/admin/users/${w.siti.id}', size: wide);
      expect(find.text('Aminah'), findsOneWidget);
      expect(find.text('Change to family member'), findsNothing);
      expect(find.textContaining('can only be swapped before'), findsOne);
    });

    testWidgets('the last admin cannot be removed', (tester) async {
      final w = World();
      final other = w.backend.addUser(role: UserRole.admin, name: 'Other');
      w.backend.signInAs(other);
      final c = await open(tester, w, '/admin/users/${w.admin.id}', size: wide);
      await tapText(tester, 'Remove admin');
      await giveReason(tester, 'Left the team', 'Remove admin');
      expect(w.admin.role, UserRole.caregiver);
      expect(w.backend.audit.last.action, 'user.role_changed');

      // Now "Other" is the only admin; another admin can't remove them, and
      // they can't remove themselves.
      await go(tester, c, '/admin/users/${other.id}');
      final remove = find.widgetWithText(OutlinedButton, 'Remove admin');
      expect(tester.widget<OutlinedButton>(remove).onPressed, isNull);
    });
  });

  group('Courses', () {
    testWidgets('write a course, add a lesson, Malay needed to publish', (
      tester,
    ) async {
      final w = World();
      w.backend.signInAs(w.admin);
      final c = await open(tester, w, '/admin', size: wide);
      await section(tester, 'Courses');
      await tapText(tester, 'New course');
      expect(location(c), '/admin/courses/new');

      await enter(tester, 'Title (English)', 'Paying with DuitNow QR');
      await enter(tester, 'Summary (English)', 'Scan, check the name, pay.');
      await tapText(tester, 'Create draft');
      final id = w.backend.editorCourses.keys.single;
      expect(location(c), '/admin/courses/$id');
      expect(w.backend.courses.where((x) => x.id == id), isEmpty);
      expect(w.backend.audit.last.action, 'course.created');

      // Publishing needs a lesson first.
      expect(find.text('Add at least one lesson before publishing.'), findsOne);
      await tapText(tester, 'Add lesson');
      expect(location(c), '/admin/courses/$id/lessons/new');
      await enter(tester, 'Title (English)', 'Scan the code');
      await enter(
        tester,
        'Lesson text (English)',
        'Open your bank app.\n\n- Tap **Scan**\n- Check the name',
      );
      // The preview uses the lesson screen's own blocks.
      expect(find.text('Check the name'), findsWidgets);
      await tapText(tester, 'Add question');
      await enter(tester, 'Question (English)', 'What do you check first?');
      await enter(tester, 'Answer 1 (right answer) (English)', 'The name');
      await enter(tester, 'Answer 2 (English)', 'The colour');
      await tapText(tester, 'Save lesson');
      expect(location(c), '/admin/courses/$id');
      expect(find.text('Lesson 1: Scan the code'), findsOneWidget);

      // English only: every Malay text is listed.
      expect(find.text('Still needs Malay'), findsOneWidget);
      expect(find.textContaining('• Lesson 1: question 1'), findsOneWidget);
      expect(find.textContaining('• Course summary'), findsOneWidget);
      expect(
        tester.widget<ButtonStyleButton>(button('Publish')).enabled,
        isFalse,
      );
    });

    testWidgets('a full course publishes and seniors see it', (tester) async {
      final w = World();
      w.backend.signInAs(w.admin);
      final id = await w.backend.saveCourse(
        const CourseDraft(
          title: LocalText({'en': 'Video calls', 'ms': 'Panggilan video'}),
          summary: LocalText({'en': 'See family.', 'ms': 'Lihat keluarga.'}),
          category: CourseCategory.communication,
          difficulty: 1,
          minutes: 10,
          icon: 'chat',
        ),
      );
      await w.backend.saveLesson(
        LessonDraft(
          courseId: id,
          title: const LocalText({'en': 'Start', 'ms': 'Mula'}),
          body: const LocalText({'en': 'Tap call.', 'ms': 'Ketik panggil.'}),
          questions: const [],
        ),
      );
      await open(tester, w, '/admin/courses/$id', size: wide);
      expect(find.text('Still needs Malay'), findsNothing);
      await tapText(tester, 'Publish');
      await tester.tap(find.widgetWithText(FilledButton, 'Publish').last);
      await tester.pumpAndSettle();
      expect(find.text('Seniors can see this course.'), findsOneWidget);
      expect(w.backend.courses.where((x) => x.id == id), hasLength(1));
      expect(w.backend.audit.last.action, 'course.published');
    });

    testWidgets('lessons move, and a started course cannot be deleted', (
      tester,
    ) async {
      final w = World();
      w.backend.signInAs(w.admin);
      final id = await w.backend.saveCourse(
        const CourseDraft(
          title: LocalText({'en': 'Banking'}),
          summary: LocalText({'en': 'Safely.'}),
          category: CourseCategory.finance,
          difficulty: 1,
          minutes: 10,
          icon: 'shield',
        ),
      );
      for (final t in ['First', 'Second']) {
        await w.backend.saveLesson(
          LessonDraft(
            courseId: id,
            title: LocalText({'en': t}),
            body: const LocalText({'en': 'Text.'}),
            questions: const [],
          ),
        );
      }
      await open(tester, w, '/admin/courses/$id', size: wide);
      expect(find.text('Lesson 1: First'), findsOneWidget);
      await tapOn(tester, find.widgetWithText(OutlinedButton, 'Move up').last);
      expect(find.text('Lesson 1: Second'), findsOneWidget);
      expect(find.text('Lesson 2: First'), findsOneWidget);
      expect(w.backend.audit.last.action, 'lesson.moved');

      w.backend.courseStarts[id] = 3;
      await tapOn(tester, button('Delete course'));
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(find.textContaining('can\'t be deleted'), findsOneWidget);
      expect(w.backend.editorCourses, contains(id));
    });
  });

  group('Moderation and audit', () {
    testWidgets('lift a group ban, then see it in the audit log', (
      tester,
    ) async {
      final w = World();
      w.backend.channelBans.add(w.ali.id);
      w.backend.signInAs(w.admin);
      await open(tester, w, '/admin', size: wide);
      await section(tester, 'Moderation');
      expect(find.text('Stopped from writing in groups'), findsOneWidget);
      expect(find.text('Pak Ali'), findsOneWidget);
      await tapText(tester, 'Let them write in groups');
      await giveReason(
        tester,
        'Apologised in person',
        'Let them write in groups',
      );
      expect(w.backend.channelBans, isEmpty);
      expect(find.text('Nobody is stopped from writing in groups.'), findsOne);

      await section(tester, 'Audit log');
      expect(find.text('Let Pak Ali write in groups again'), findsOneWidget);
      expect(find.text('Reason: Apologised in person'), findsOneWidget);
      expect(find.textContaining('Admin (Admin)'), findsOneWidget);
    });
  });

  group('A paused account', () {
    World pausedWorld() {
      final w = World();
      w.siti.suspended = true;
      return w;
    }

    testWidgets('home says what still works', (tester) async {
      final w = pausedWorld();
      await open(tester, w, '/senior');
      expect(find.text('Your account is paused'), findsOneWidget);
      expect(find.textContaining('SOS, check-in and medicines'), findsOne);
    });

    testWidgets('family chat still works', (tester) async {
      final w = pausedWorld();
      await open(tester, w, '/senior/chat/${w.aminah.id}');
      expect(find.textContaining('account is paused'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('groups say she cannot write for now', (tester) async {
      final w = pausedWorld();
      w.backend.joinFromElsewhere(w.siti, w.cooking);
      await open(tester, w, '/senior/groups/${w.cooking}');
      expect(
        find.textContaining("you can't write here for now"),
        findsOneWidget,
      );
    });

    testWidgets('the AI friend says it is closed for now', (tester) async {
      final w = pausedWorld();
      w.backend.consents.add((w.siti.id, ConsentType.aiChat, true));
      await open(tester, w, '/senior/companion');
      expect(find.text('Your account is paused'), findsOneWidget);
      await expectLater(
        w.backend.sendToCompanion('Hello', language: 'en'),
        throwsA(
          isA<AiException>().having(
            (e) => e.problem,
            'problem',
            AiProblem.paused,
          ),
        ),
      );
    });

    testWidgets('friend requests are refused', (tester) async {
      final w = pausedWorld();
      await expectLater(
        w.backend.requestFriend(w.ali.id),
        throwsA(
          isA<BackendException>().having(
            (e) => e.error,
            'error',
            BackendError.paused,
          ),
        ),
      );
    });
  });

  // The console at desktop sizes, with figures, in Malay at Large text.
  for (final width in [800.0, 1280.0]) {
    testWidgets(
      'admin sections do not overflow at ${width.toInt()}w in Malay',
      (tester) async {
        final w = World();
        w.backend
          ..statsOverride = smallStats()
          ..channelBans.add(w.ali.id)
          ..signInAs(w.admin);
        final c = await open(
          tester,
          w,
          '/admin',
          size: Size(width, 800),
          locale: 'ms',
          textSize: TextSize.large,
        );
        for (final s in ['Pengguna', 'Kursus', 'Moderasi', 'Log audit']) {
          await section(tester, s);
          expect(tester.takeException(), isNull, reason: s);
        }
        for (final path in [
          '/admin/users/${w.siti.id}',
          '/admin/courses/new',
        ]) {
          await go(tester, c, path);
          expect(tester.takeException(), isNull, reason: path);
        }
      },
    );
  }

  testWidgets('admin console meets tap-target, label and contrast guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final w = World();
    w.backend
      ..statsOverride = smallStats()
      ..signInAs(w.admin);
    final c = await open(tester, w, '/admin', size: wide);
    for (final path in ['/admin', '/admin/users/${w.ali.id}']) {
      await go(tester, c, path);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    handle.dispose();
  });
}
