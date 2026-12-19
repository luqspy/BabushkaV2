import 'dart:async';
import 'dart:io';

import 'package:babushka/core/backend/models.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/core/routing/router.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:babushka/core/widgets/mascot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';
import 'fake_listener.dart';
import 'fake_speaker.dart';
import 'helpers.dart';

/// Monday 14 December 2026, 10:00 am.
final tenAm = DateTime(2026, 12, 14, 10);

/// Kuro in [pose], as actually drawn (a hidden Kuro draws nothing).
Finder kuro(MascotPose pose) => find.byWidgetPredicate(
  (w) =>
      w is Image &&
      w.image is AssetImage &&
      (w.image as AssetImage).assetName == pose.asset,
);

/// Mak Siti, a senior who has agreed to the AI notice, with sample courses.
FakeBackend siti() {
  final backend = FakeBackend(now: () => tenAm)..addSampleCourses();
  final user = backend.addUser(
    role: UserRole.senior,
    name: 'Siti binti Abdullah',
    phone: '+60120000001',
  );
  backend
    ..signInAs(user)
    ..consents.add((user.id, ConsentType.aiChat, true));
  return backend;
}

Future<ProviderContainer> open(
  WidgetTester tester,
  FakeBackend backend,
  String path, {
  Size size = const Size(412, 915),
  TextSize? textSize,
  FakeListener? listener,
}) async {
  final c = await pumpApp(
    tester,
    backend: backend,
    now: tenAm,
    size: size,
    textSize: textSize,
    speaker: FakeSpeaker(),
    listener: listener,
  );
  c.read(routerProvider).go(path);
  await tester.pumpAndSettle();
  return c;
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test('every pose has its picture in 1x, 2x and 3x', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- assets/mascot/'));
    for (final pose in MascotPose.values) {
      for (final folder in ['', '2.0x/', '3.0x/']) {
        final path = 'assets/mascot/$folder${pose.name}.webp';
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }
  });

  testWidgets('Kuro replaces Oyen on the welcome screen and the nav bar', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(kuro(MascotPose.wave), findsOneWidget);

    final c = await open(tester, siti(), '/senior');
    expect(c.read(routerProvider).state.matchedLocation, '/senior');
    // The AI friend tile and the AI friend item in the bottom bar.
    expect(kuro(MascotPose.avatar), findsNWidgets(2));
  });

  group('AI friend', () {
    testWidgets('waves, thinks while the reply is written, then sits by', (
      tester,
    ) async {
      final backend = siti()..aiHold = Completer();
      await open(tester, backend, '/senior/companion');
      expect(find.textContaining("I'm Kuro, your AI friend."), findsOneWidget);
      expect(kuro(MascotPose.wave), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, 'Hello');
      await tester.ensureVisible(find.text('Send').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send').last);
      await tester.pump();
      expect(kuro(MascotPose.thinking), findsOneWidget);

      backend.aiHold!.complete();
      await tester.pumpAndSettle();
      expect(kuro(MascotPose.thinking), findsNothing);
      expect(kuro(MascotPose.wave), findsNothing);
      expect(kuro(MascotPose.idle), findsOneWidget);
      // Kuro's head starts the AI's reply, not hers.
      expect(kuro(MascotPose.avatar), findsOneWidget);
    });

    testWidgets('listens while Speak is on', (tester) async {
      final mic = FakeListener();
      await open(tester, siti(), '/senior/companion', listener: mic);
      expect(kuro(MascotPose.listening), findsNothing);
      await tapText(tester, 'Speak');
      expect(kuro(MascotPose.listening), findsOneWidget);
      mic.finish();
      await tester.pumpAndSettle();
      expect(kuro(MascotPose.listening), findsNothing);
    });

    testWidgets('is hidden on a narrow phone at extra large text', (
      tester,
    ) async {
      await open(
        tester,
        siti(),
        '/senior/companion',
        size: const Size(360, 780),
        textSize: TextSize.extraLarge,
      );
      expect(kuro(MascotPose.wave), findsNothing);
      // The words still say who it is.
      expect(find.textContaining("I'm Kuro"), findsOneWidget);
    });

    testWidgets('is never read out by screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, siti(), '/senior/companion');
      for (final element in find.byType(Mascot).evaluate()) {
        expect(
          find.descendant(
            of: find.byWidget(element.widget),
            matching: find.byType(ExcludeSemantics),
          ),
          findsWidgets,
        );
      }
      expect(find.bySemanticsLabel(RegExp('webp|mascot')), findsNothing);
      handle.dispose();
    });
  });

  group('courses', () {
    testWidgets('teaches, encourages a wrong answer, cheers a right one', (
      tester,
    ) async {
      await open(tester, siti(), '/senior/learn/scams/scams-1');
      expect(kuro(MascotPose.teaching), findsOneWidget);

      await tapText(tester, 'Answer 2 questions');
      await tapText(tester, 'Transfer quickly');
      expect(kuro(MascotPose.encourage), findsOneWidget);
      expect(kuro(MascotPose.happy), findsNothing);

      await tapText(tester, 'Hang up and call 997');
      expect(kuro(MascotPose.happy), findsOneWidget);
      expect(kuro(MascotPose.encourage), findsNothing);

      await tapText(tester, 'Next question');
      await tapText(tester, 'Nobody');
      await tapText(tester, 'Finish the lesson');
      expect(find.text('Lesson done'), findsOneWidget);
      expect(kuro(MascotPose.happy), findsOneWidget);
    });

    testWidgets('the lesson helper sits by, then thinks', (tester) async {
      final backend = siti()..aiHold = Completer();
      await open(tester, backend, '/senior/learn/scams/scams-1/ask');
      expect(kuro(MascotPose.idle), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'How do I block?');
      await tester.ensureVisible(find.byIcon(Icons.help_outline_rounded).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.help_outline_rounded).last);
      await tester.pump();
      expect(kuro(MascotPose.thinking), findsOneWidget);
      backend.aiHold!.complete();
      await tester.pumpAndSettle();
      expect(kuro(MascotPose.thinking), findsNothing);
    });
  });

  // Where Kuro is shown at the largest text (412dp is wider than the hide
  // rule), nothing may overflow.
  for (final locale in ['en', 'ms']) {
    testWidgets('no overflow with Kuro: 412w, extra large, $locale', (
      tester,
    ) async {
      final backend = siti();
      final c = await pumpApp(
        tester,
        backend: backend,
        now: tenAm,
        textSize: TextSize.extraLarge,
        speaker: FakeSpeaker(),
        prefs: {'settings.locale': locale},
      );
      for (final path in [
        '/',
        '/senior',
        '/senior/companion',
        '/senior/learn/scams/scams-1',
        '/senior/learn/scams/scams-1/quiz',
        '/senior/learn/scams/scams-1/ask',
      ]) {
        c.read(routerProvider).go(path);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: path);
      }
      // A quiz answer shows Kuro beside the feedback.
      c.read(routerProvider).go('/senior/learn/scams/scams-1/quiz');
      await tester.pumpAndSettle();
      final first = find.text('Transfer quickly').last;
      await tester.ensureVisible(first);
      await tester.pumpAndSettle();
      await tester.tap(first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'quiz feedback');
    });
  }
}
