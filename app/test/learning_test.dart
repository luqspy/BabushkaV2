import 'package:babushka/core/backend/learning_models.dart';
import 'package:babushka/core/backend/models.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/core/routing/router.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:babushka/features/learn/learning_logic.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';
import 'fake_speaker.dart';
import 'helpers.dart';

/// Sunday 13 December 2026, 10:00 am.
final tenAm = DateTime(2026, 12, 13, 10);

/// Mak Siti, a senior, with the two sample courses.
class Learner {
  Learner() : backend = FakeBackend(now: () => tenAm) {
    backend.addSampleCourses();
    siti = backend.addUser(
      role: UserRole.senior,
      name: 'Siti binti Abdullah',
      phone: '+60120000001',
    );
    backend.signInAs(siti);
  }

  final FakeBackend backend;
  late final FakeUser siti;
}

String location(ProviderContainer c) => c
    .read(routerProvider)
    .routerDelegate
    .currentConfiguration
    .last
    .matchedLocation;

Future<void> go(WidgetTester tester, ProviderContainer c, String path) async {
  c.read(routerProvider).go(path);
  await tester.pumpAndSettle();
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) =>
    tapOn(tester, find.text(text).last);

Future<ProviderContainer> open(
  WidgetTester tester,
  Learner l,
  String path, {
  FakeSpeaker? speaker,
  String locale = 'en',
}) async {
  final c = await pumpApp(
    tester,
    backend: l.backend,
    now: tenAm,
    speaker: speaker,
    prefs: {'settings.locale': locale},
  );
  await go(tester, c, path);
  return c;
}

void main() {
  group('lesson text', () {
    test('paragraphs, bullets, numbered steps and bold', () {
      final blocks = parseLessonText(
        'The **power button** is on the side.\nIt is small.\n\n'
        'Warning signs:\n- Rush\n- Secrecy\n\n'
        '1. Hang up.\n2. Call **997**.',
      );
      expect(blocks.map((b) => b.marker), [null, null, '•', '•', '1.', '2.']);
      expect(blocks.first.runs, [
        (text: 'The ', bold: false),
        (text: 'power button', bold: true),
        (text: ' is on the side. It is small.', bold: false),
      ]);
      expect(
        blocks.first.plain,
        'The power button is on the side. It is small.',
      );
      // Steps keep their number when read aloud; bullets do not say "bullet".
      expect(blocks[2].plain, 'Rush');
      expect(blocks.last.plain, '2. Call 997.');
    });

    test('empty text has no blocks', () {
      expect(parseLessonText(''), isEmpty);
      expect(parseLessonText('\n\n'), isEmpty);
    });
  });

  group('progress', () {
    LessonDone at(int hour, [int? score]) =>
        LessonDone(completedAt: DateTime(2026, 12, 13, hour), score: score);

    Learning learning(Map<String, LessonDone> done) {
      final b = FakeBackend()..addSampleCourses();
      return Learning(
        courses: b.courses,
        done: done,
        finishedCourses: const {},
        badges: const [],
      );
    }

    test('counts lessons and finds the next one', () {
      final l = learning({'scams-1': at(9)});
      final scams = l.courses.first;
      final p = courseProgress(l, scams);
      expect((p.done, p.total, p.started, p.finished), (1, 2, true, false));
      expect(p.next?.id, 'scams-2');

      final all = learning({'scams-1': at(9), 'scams-2': at(10)});
      final done = courseProgress(all, all.courses.first);
      expect((done.finished, done.next), (true, null));
    });

    test('carry on with the unfinished course used most recently', () {
      expect(continueLearning(learning({})), isNull);
      final l = learning({'scams-1': at(9)});
      expect(continueLearning(l)?.lesson.id, 'scams-2');
      // A finished course is never offered to carry on.
      expect(
        continueLearning(
          learning({'scams-1': at(9), 'scams-2': at(10), 'phone-1': at(11)}),
        ),
        isNull,
      );
    });

    test('the lesson after the last one is null', () {
      final l = learning({});
      final scams = l.courses.first;
      expect(lessonAfter(scams, scams.lessons[0])?.id, 'scams-2');
      expect(lessonAfter(scams, scams.lessons[1]), isNull);
    });
  });

  group('catalogue', () {
    testWidgets('the Learn tile opens every course with its progress', (
      tester,
    ) async {
      final l = Learner();
      final c = await open(tester, l, '/senior');
      await tapText(tester, 'Learn');
      expect(location(c), '/senior/learn');
      expect(find.text('Staying safe from scams'), findsOne);
      expect(find.text('Getting to know your phone'), findsOne);
      expect(find.text('Not started · about 20 minutes'), findsOne);
      expect(find.text('0 of 5 earned'), findsOne);
      // Nothing started yet, so nothing to carry on with.
      expect(find.text('Carry on learning'), findsNothing);
    });

    testWidgets('shows where to carry on after a lesson', (tester) async {
      final l = Learner();
      l.backend.lessonsDone[l.siti.id] = {
        'scams-1': LessonDone(completedAt: tenAm, score: 50),
      };
      await open(tester, l, '/senior/learn');
      expect(find.text('Carry on learning'), findsOne);
      expect(find.text('Next: What to do if it happens'), findsOne);
      expect(find.text('1 of 2 lessons done'), findsOne);
    });

    testWidgets('says so when there are no courses', (tester) async {
      final l = Learner()..backend.courses.clear();
      await open(tester, l, '/senior/learn');
      expect(find.textContaining('no courses yet'), findsOne);
    });

    testWidgets('a failed load says why and tries again', (tester) async {
      final l = Learner();
      final c = await pumpApp(tester, backend: l.backend, now: tenAm);
      l.backend.failLearningLoad = BackendError.offline;
      c.read(routerProvider).go('/senior/learn');
      // Look before Riverpod's own retry (200 ms later) loads it again.
      await tester.pump();
      await tester.pump();
      expect(find.text('Try again'), findsOne);
      expect(find.textContaining('internet'), findsOne);
      expect(find.text('Staying safe from scams'), findsNothing);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Staying safe from scams'), findsOne);
    });
  });

  group('a lesson and its questions', () {
    testWidgets('read, answer (wrong, then right), finish, earn a badge', (
      tester,
    ) async {
      final l = Learner();
      final c = await open(tester, l, '/senior/learn/scams');
      expect(find.text('Start the first lesson'), findsOne);
      expect(find.text('Up next'), findsOne);
      await tapText(tester, 'Start the first lesson');
      expect(location(c), '/senior/learn/scams/scams-1');
      expect(find.text('Lesson 1 of 2'), findsOne);
      expect(find.text('How scammers trick people'), findsOne);
      expect(find.textContaining('Hang up.'), findsOne);

      await tapText(tester, 'Answer 2 questions');
      expect(location(c), '/senior/learn/scams/scams-1/quiz');
      expect(find.text('Question 1 of 2'), findsOne);

      // Wrong first: it says so in words and explains; no way on yet.
      await tapText(tester, 'Transfer quickly');
      expect(find.text('Not this one'), findsOne);
      expect(
        find.text('Not quite. Read this, then try another answer.'),
        findsOne,
      );
      expect(find.text('Because q1.'), findsOne);
      expect(find.text('Next question'), findsNothing);
      expectOnScreen(tester, find.text('Because q1.'));

      // Then right.
      await tapText(tester, 'Hang up and call 997');
      expect(find.text('Right answer'), findsOne);
      expect(find.text("That's right"), findsOne);
      await tapText(tester, 'Next question');

      expect(find.text('Question 2 of 2'), findsOne);
      expect(find.text('Not this one'), findsNothing);
      await tapText(tester, 'Nobody');
      await tapText(tester, 'Finish the lesson');

      // Only the first answers were sent: q1 wrong (0), q2 right (0).
      expect(l.backend.completions, ['scams-1:0,0']);
      expect(find.text('Lesson done'), findsOne);
      expect(find.text('You got 1 of 2 right on the first try.'), findsOne);
      expect(find.text('New badge: First step'), findsOne);
      expect(find.text('New badge: Full marks'), findsNothing);

      await tapText(tester, 'Next lesson');
      expect(location(c), '/senior/learn/scams/scams-2');
      // Back on the course, the first lesson shows its score.
      await go(tester, c, '/senior/learn/scams');
      expect(find.text('Done · 1 of 2 right first time'), findsOne);
      expect(find.text('Continue: What to do if it happens'), findsOne);
    });

    testWidgets('the last lesson finishes the course with badges', (
      tester,
    ) async {
      final l = Learner();
      l.backend.lessonsDone[l.siti.id] = {
        'scams-1': LessonDone(completedAt: tenAm, score: 50),
      };
      l.backend.badgesEarned[l.siti.id] = {'first-step': tenAm};
      final c = await open(tester, l, '/senior/learn/scams/scams-2/quiz');
      await tapText(tester, '997');
      await tapText(tester, 'Finish the lesson');

      expect(
        find.text('Every answer right on the first try. Well done.'),
        findsOne,
      );
      expect(find.text('You have finished Staying safe from scams.'), findsOne);
      expect(find.text('New badge: Scam spotter'), findsOne);
      expect(find.text('New badge: Full marks'), findsOne);
      expect(find.text('New badge: First step'), findsNothing);

      await tapText(tester, 'Back to all courses');
      expect(location(c), '/senior/learn');
      expect(find.text('Finished'), findsOne);
      expect(find.text('3 of 5 earned'), findsOne);
    });

    testWidgets('a lesson without questions is marked done with one tap', (
      tester,
    ) async {
      final l = Learner();
      await open(tester, l, '/senior/learn/phone/phone-1');
      await tapText(tester, 'I have finished this lesson');
      await tapText(tester, 'I have finished this lesson');
      expect(l.backend.completions, ['phone-1:']);
      expect(find.text('Well done. Your progress is saved.'), findsOne);
      expect(find.text('New badge: Phone explorer'), findsOne);
    });

    testWidgets('a failed save keeps the answers and tries again', (
      tester,
    ) async {
      final l = Learner();
      await open(tester, l, '/senior/learn/scams/scams-2/quiz');
      await tapText(tester, '123');
      await tapText(tester, '997');
      l.backend.failNext = BackendError.offline;
      await tapText(tester, 'Finish the lesson');
      expect(l.backend.completions, isEmpty);
      expect(find.text('Lesson done'), findsNothing);
      expect(find.text('Finish the lesson'), findsOne);

      await tapText(tester, 'Finish the lesson');
      // Still the first answer (wrong), not the last one tapped.
      expect(l.backend.completions, ['scams-2:1']);
      expect(find.text('You got 0 of 1 right on the first try.'), findsOne);
    });
  });

  group('read aloud', () {
    testWidgets('reads the title and each block, and can be stopped', (
      tester,
    ) async {
      final speaker = FakeSpeaker(hold: true);
      final l = Learner();
      await open(tester, l, '/senior/learn/scams/scams-1', speaker: speaker);
      await tapText(tester, 'Read it to me');
      expect(speaker.spoken, ['How scammers trick people']);
      expect(find.text('Stop reading'), findsOne);

      speaker.finishPart();
      await tester.pumpAndSettle();
      expect(speaker.spoken.last, 'Scammers pretend to be the police.');

      await tapText(tester, 'Stop reading');
      expect(speaker.stops, 1);
      expect(find.text('Read it to me'), findsOne);
      // The old reading does not carry on after stopping.
      speaker.finishPart();
      await tester.pumpAndSettle();
      expect(speaker.spoken, hasLength(2));
    });

    testWidgets('questions are read with their numbered answers', (
      tester,
    ) async {
      final speaker = FakeSpeaker();
      final l = Learner();
      await open(
        tester,
        l,
        '/senior/learn/scams/scams-2/quiz',
        speaker: speaker,
      );
      await tapText(tester, 'Read it to me');
      expect(speaker.spoken, ['Which number do you call?', '1. 997', '2. 123']);
    });

    testWidgets('says so when the phone has no voice for the language', (
      tester,
    ) async {
      final l = Learner();
      final c = await open(
        tester,
        l,
        '/senior/learn/scams/scams-1',
        speaker: FakeSpeaker(languages: {'en'}),
        locale: 'ms',
      );
      expect(find.text('Bacakan untuk saya'), findsNothing);
      expect(find.textContaining('Teks-ke-pertuturan'), findsOne);
      // The lesson itself is in Malay.
      expect(find.text('Cara penipu memperdaya'), findsOne);
      // The questions do not repeat it.
      await go(tester, c, '/senior/learn/scams/scams-1/quiz');
      expect(find.textContaining('Teks-ke-pertuturan'), findsNothing);
    });
  });

  testWidgets('badges: earned with the date, the rest say how to earn', (
    tester,
  ) async {
    final l = Learner();
    l.backend.badgesEarned[l.siti.id] = {'first-step': tenAm};
    await open(tester, l, '/senior/learn');
    await tapText(tester, 'My badges');
    expect(find.text('First step'), findsOne);
    expect(find.text('Earned on 13 December 2026'), findsOne);
    expect(find.text('Still to earn'), findsOne);
    expect(find.text('How to earn Scam spotter.'), findsOne);
  });

  // Every learning screen at the largest text on a small phone in both
  // languages, then Flutter's accessibility checks.
  Future<void> visitAll(
    WidgetTester tester, {
    required Future<void> Function(String path) check,
    TextSize? textSize,
    String locale = 'en',
    bool highContrast = false,
    Size size = const Size(412, 915),
  }) async {
    final l = Learner();
    l.backend.lessonsDone[l.siti.id] = {
      'scams-1': LessonDone(completedAt: tenAm, score: 50),
    };
    l.backend.badgesEarned[l.siti.id] = {'first-step': tenAm};
    final c = await pumpApp(
      tester,
      backend: l.backend,
      now: tenAm,
      size: size,
      textSize: textSize,
      prefs: {'settings.locale': locale, 'settings.highContrast': highContrast},
    );
    for (final path in [
      '/senior/learn',
      '/senior/learn/badges',
      '/senior/learn/scams',
      '/senior/learn/scams/scams-1',
      '/senior/learn/phone/phone-1/quiz',
      '/senior/learn/scams/scams-2/quiz',
    ]) {
      await go(tester, c, path);
      await check(path);
    }
    // A wrong answer with its explanation, then the right one, then the end.
    await tapOn(tester, find.text('123'));
    await check('quiz: wrong answer');
    await tapOn(tester, find.text('997').last);
    await check('quiz: right answer');
    await tapOn(tester, find.byType(FilledButton).last);
    await check('quiz: result');
  }

  for (final locale in ['en', 'ms']) {
    testWidgets(
      'Sprint 4 screens do not overflow: 360w, extra large, $locale',
      (tester) async {
        await visitAll(
          tester,
          textSize: TextSize.extraLarge,
          locale: locale,
          size: const Size(360, 780),
          check: (path) async =>
              expect(tester.takeException(), isNull, reason: path),
        );
      },
    );
  }

  for (final highContrast in [false, true]) {
    testWidgets('Sprint 4 screens meet tap-target, label and contrast '
        'guidelines${highContrast ? ' (high contrast)' : ''}', (tester) async {
      final handle = tester.ensureSemantics();
      await visitAll(
        tester,
        highContrast: highContrast,
        check: (path) async {
          for (final guideline in [
            androidTapTargetGuideline,
            labeledTapTargetGuideline,
            textContrastGuideline,
          ]) {
            await expectLater(tester, meetsGuideline(guideline), reason: path);
          }
        },
      );
      handle.dispose();
    });
  }
}
