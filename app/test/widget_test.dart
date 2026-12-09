import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:babushka/core/routing/router.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:babushka/core/theme/app_theme.dart';
import 'package:babushka/core/widgets/sos_button.dart';
import 'package:babushka/core/widgets/tappable_card.dart';

import 'helpers.dart';

/// Scrolls a lazily built list until [finder] is fully on screen.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> openSeniorHome(WidgetTester tester) async {
  await tester.tap(find.text('I am a senior'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('welcome screen offers senior and caregiver paths', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Welcome to'), findsOneWidget);
    expect(find.text('Babushka!'), findsOneWidget);
    expect(find.bySemanticsLabel('Welcome to Babushka!'), findsOneWidget);
    expect(find.text('I am a senior'), findsOneWidget);
    expect(find.text('I look after someone'), findsOneWidget);
  });

  group('senior home', () {
    testWidgets('shows every feature with a visible label', (tester) async {
      await pumpApp(tester);
      await openSeniorHome(tester);

      for (final label in [
        "I'm OK today",
        'Let your family know you are fine',
        'My medicine',
        'Learn',
        'Family chat',
        'Talk to a friend',
        'Is this a scam?',
        'Got a strange message or call? Check it here',
        'SOS',
      ]) {
        if (label != 'SOS') await reveal(tester, find.text(label));
        expect(find.text(label), findsOneWidget, reason: label);
        // Full-width cards say "Open" in words (G16); the 2-column
        // service tiles rely on their bordered card shape instead.
        if (label != "I'm OK today" && label != 'Is this a scam?') {
          continue;
        }
        // Every card says what tapping does, in words (G16).
        expect(
          find.descendant(
            of: find.widgetWithText(TappableCard, label),
            matching: find.text('Open'),
          ),
          findsOneWidget,
          reason: label,
        );
      }
    });

    testWidgets('bottom bar and Reminders are labelled and lead somewhere', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSeniorHome(tester);
      for (final label in ['Home', 'Medicine', 'AI friend', 'Reminders']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }

      await tester.tap(find.text('AI friend'));
      await tester.pumpAndSettle();
      expect(find.textContaining('friendly AI to chat with'), findsOneWidget);
      await tester.tap(find.text('Back').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reminders'));
      await tester.pumpAndSettle();
      expect(find.textContaining('medicine times'), findsOneWidget);
      expect(find.textContaining('planned for Sprint 2'), findsOneWidget);
    });

    testWidgets('the check-in card shows today on a calendar leaf', (
      tester,
    ) async {
      await pumpApp(tester, now: DateTime(2026, 12, 9));
      await openSeniorHome(tester);
      expect(find.text('Wednesday'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('^Wednesday, 9 December. I.m OK today')),
        findsOneWidget,
      );
      expect(find.text('Dec'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
    });

    testWidgets('the calendar leaf follows the language', (tester) async {
      await pumpApp(
        tester,
        now: DateTime(2026, 12, 9),
        prefs: {'settings.locale': 'ms'},
      );
      await tester.tap(find.text('Saya warga emas'));
      await tester.pumpAndSettle();
      expect(find.text('Rabu'), findsOneWidget);
      expect(find.text('Dis'), findsOneWidget);
    });

    testWidgets('a shaky double tap opens the feature only once', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSeniorHome(tester);

      await reveal(tester, find.text('My medicine'));
      await tester.tap(find.text('My medicine'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('My medicine'), warnIfMissed: false);
      await tester.pumpAndSettle();

      // One Back press returns home: only one screen was opened.
      await tester.tap(find.text('Back').last);
      await tester.pumpAndSettle();
      expect(find.text('Not ready yet'), findsNothing);
      expect(find.text('Reminders'), findsOneWidget);
    });

    testWidgets('a pressed card shows a bold border and sinks slightly', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSeniorHome(tester);

      Material cardMaterial() => tester.widget<Material>(
        find
            .descendant(
              of: find.widgetWithText(TappableCard, 'My medicine'),
              matching: find.byType(Material),
            )
            .first,
      );
      double borderWidth() =>
          (cardMaterial().shape! as RoundedRectangleBorder).side.width;
      double scale() => tester
          .widget<AnimatedScale>(
            find
                .descendant(
                  of: find.widgetWithText(TappableCard, 'My medicine'),
                  matching: find.byType(AnimatedScale),
                )
                .first,
          )
          .scale;

      await reveal(tester, find.text('My medicine'));
      expect(borderWidth(), AppTokens.borderWidth);
      expect(scale(), 1);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('My medicine')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(borderWidth(), AppTokens.activeBorderWidth);
      expect(scale(), lessThan(1));
      await gesture.cancel();
      await tester.pumpAndSettle();
    });

    testWidgets('an unbuilt feature explains itself and has a way back', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSeniorHome(tester);

      await reveal(tester, find.text('Learn'));
      await tester.tap(find.text('Learn'));
      await tester.pumpAndSettle();
      expect(find.text('Not ready yet'), findsOneWidget);
      expect(find.textContaining('planned for Sprint 4'), findsOneWidget);
      expect(find.textContaining('spotting scams'), findsOneWidget);

      // Big labelled Back button at the bottom.
      await tester.tap(find.text('Back').last);
      await tester.pumpAndSettle();
      // Back on home, at the same scroll position as before.
      expect(find.text('Learn'), findsOneWidget);
      expect(find.text('Not ready yet'), findsNothing);
    });
  });

  group('SOS button', () {
    testWidgets('a quick tap does not trigger; the hint stays on screen', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSeniorHome(tester);

      await tester.tap(find.byType(SosButton));
      await tester.pump();
      const hint =
          'Hold your finger on the button for 2 seconds to call for help.';
      expect(find.text(hint), findsOneWidget);

      // Not on a timer: still there later.
      await tester.pump(const Duration(seconds: 10));
      expect(find.text(hint), findsOneWidget);
      expect(find.text('Not ready yet'), findsNothing);
    });

    testWidgets('letting go after 1 second cancels', (tester) async {
      await pumpApp(tester);
      await openSeniorHome(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(SosButton)),
      );
      await tester.pump(); // first frame starts the hold timer
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Keep holding…'), findsOneWidget);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Not ready yet'), findsNothing);
      expect(find.text('SOS'), findsOneWidget);
    });

    testWidgets('holding for 2 seconds triggers it', (tester) async {
      await pumpApp(tester);
      await openSeniorHome(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(SosButton)),
      );
      await tester.pump(); // first frame starts the hold timer
      await tester.pump(const Duration(milliseconds: 2050));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.textContaining('Alerts your caregivers'), findsOneWidget);
    });
  });

  testWidgets('caregiver empty state leads to linking', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('I look after someone'));
    await tester.pumpAndSettle();
    expect(find.text('No one linked yet'), findsOneWidget);

    await reveal(tester, find.text('Link a family member'));
    await tester.tap(find.text('Link a family member'));
    await tester.pumpAndSettle();
    expect(find.textContaining('6-digit code'), findsWidgets);
    expect(find.textContaining('planned for Sprint 1'), findsOneWidget);
  });

  testWidgets('admin sections each describe their planned content', (
    tester,
  ) async {
    final container = await pumpApp(tester, size: const Size(1280, 800));
    container.read(routerProvider).go('/admin');
    await tester.pumpAndSettle();
    expect(find.text('Babushka! Admin'), findsOneWidget);
    expect(find.textContaining('calculated from real usage'), findsOneWidget);

    await tester.tap(find.text('Moderation'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Review reported messages'), findsOneWidget);
  });

  testWidgets('unknown planned feature goes back to the start', (tester) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go('/planned/nonsense');
    await tester.pumpAndSettle();
    expect(find.text('Babushka!'), findsOneWidget);
  });

  group('settings', () {
    testWidgets('labelled Settings button opens settings; Malay applies', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await reveal(tester, find.text('Bahasa Melayu'));
      await tester.tap(find.text('Bahasa Melayu'));
      await tester.pumpAndSettle();
      // The pinned Back button and the choice labels are now in Malay.
      expect(find.text('Kembali'), findsOneWidget);
      expect(find.text('Dipilih'), findsWidgets);
    });

    testWidgets('text size options preview at their own size', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      double scaleOf(String label) =>
          MediaQuery.textScalerOf(tester.element(find.text(label))).scale(1);
      expect(scaleOf('Normal'), closeTo(1.0, 0.01));
      expect(scaleOf('Large'), closeTo(1.2, 0.01));
      expect(scaleOf('Extra large'), closeTo(1.4, 0.01));
    });

    testWidgets('choices say "Selected" in words; high contrast applies', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      bool isSelected(String label) => find
          .descendant(
            of: find.widgetWithText(TappableCard, label),
            matching: find.text('Selected'),
          )
          .evaluate()
          .isNotEmpty;

      expect(isSelected('Normal'), isTrue);
      expect(isSelected('Large'), isFalse);
      await reveal(tester, find.text('High contrast'));
      expect(isSelected('Standard colours'), isTrue);
      expect(isSelected('High contrast'), isFalse);

      await tester.tap(find.text('High contrast'));
      await tester.pumpAndSettle();
      final context = tester.element(find.text('High contrast'));
      expect(Theme.of(context).colorScheme.primary, AppTokens.hcPrimary);
      expect(isSelected('High contrast'), isTrue);
      expect(isSelected('Standard colours'), isFalse);
    });

    testWidgets('saved settings are restored on start', (tester) async {
      await pumpApp(
        tester,
        prefs: {
          'settings.locale': 'ms',
          'settings.textSize': 'extraLarge',
          'settings.highContrast': true,
        },
      );
      expect(find.text('Selamat datang ke'), findsOneWidget);

      final context = tester.element(find.byType(Scaffold).first);
      expect(MediaQuery.textScalerOf(context).scale(10), closeTo(14, 0.01));
      expect(Theme.of(context).colorScheme.primary, AppTokens.hcPrimary);
    });
  });

  // Phone screens, every text size, both languages, small and large phones.
  const phoneRoutes = [
    '/',
    '/senior',
    '/caregiver',
    '/settings',
    '/planned/sos',
    '/planned/linkSenior',
    '/planned/reminders',
  ];
  for (final size in [const Size(360, 640), const Size(412, 915)]) {
    for (final textSize in TextSize.values) {
      for (final locale in ['en', 'ms']) {
        testWidgets(
          'no overflow: ${size.width.toInt()}w, ${textSize.name}, $locale',
          (tester) async {
            final container = await pumpApp(
              tester,
              size: size,
              prefs: {
                'settings.textSize': textSize.name,
                'settings.locale': locale,
              },
            );
            for (final path in phoneRoutes) {
              container.read(routerProvider).go(path);
              await tester.pumpAndSettle();
              final error = tester.takeException();
              expect(error, isNull, reason: '$path: $error');
            }
          },
        );
      }
    }
  }

  // Admin console is a desktop/tablet surface.
  for (final width in [800.0, 1280.0]) {
    testWidgets('no overflow: admin at ${width.toInt()}w in Malay', (
      tester,
    ) async {
      final container = await pumpApp(
        tester,
        size: Size(width, 800),
        prefs: {'settings.locale': 'ms', 'settings.textSize': 'large'},
      );
      container.read(routerProvider).go('/admin');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  // Flutter's built-in accessibility checks on every phone screen.
  for (final highContrast in [false, true]) {
    testWidgets('meets tap-target, label and contrast guidelines'
        '${highContrast ? ' (high contrast)' : ''}', (tester) async {
      final handle = tester.ensureSemantics();
      final container = await pumpApp(
        tester,
        prefs: {'settings.highContrast': highContrast},
      );
      for (final path in phoneRoutes) {
        container.read(routerProvider).go(path);
        await tester.pumpAndSettle();
        await expectLater(
          tester,
          meetsGuideline(androidTapTargetGuideline),
          reason: path,
        );
        await expectLater(
          tester,
          meetsGuideline(labeledTapTargetGuideline),
          reason: path,
        );
        await expectLater(
          tester,
          meetsGuideline(textContrastGuideline),
          reason: path,
        );
      }
      handle.dispose();
    });
  }
}
