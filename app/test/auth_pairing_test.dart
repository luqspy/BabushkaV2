import 'package:babushka/core/backend/backend.dart';
import 'package:babushka/core/backend/models.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/core/phone.dart';
import 'package:babushka/core/routing/router.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:babushka/core/widgets/code_input.dart';
import 'package:babushka/features/family/pairing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'fake_backend.dart';
import 'helpers.dart';

/// Types into the text field inside a [CodeInput] (or any field) by label.
Future<void> typeCode(WidgetTester tester, String code) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(CodeInput),
      matching: find.byType(TextField),
    ),
    code,
  );
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await reveal(tester, find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

String location(ProviderContainer c) =>
    c.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

void main() {
  group('Malaysian mobile numbers', () {
    test('accepts the ways people type them', () {
      for (final input in [
        '012-345 6789',
        '0123456789',
        '+60123456789',
        '60 12 345 6789',
      ]) {
        expect(normaliseMalaysianMobile(input), '+60123456789', reason: input);
      }
      expect(normaliseMalaysianMobile('011-1234 5678'), '+601112345678');
    });

    test('rejects landlines, short numbers and other countries', () {
      for (final input in ['03-1234 5678', '012345', '+44 7700 900123', '']) {
        expect(normaliseMalaysianMobile(input), isNull, reason: input);
      }
    });

    test('formats back the way it is said aloud', () {
      expect(formatMalaysianMobile('+60120000001'), '012-000 0001');
      expect(formatMalaysianMobile('+601112345678'), '011-1234 5678');
    });
  });

  group('pairing QR code', () {
    test('round-trips and ignores other QR codes', () {
      expect(codeFromQr(pairingQrData('482913')), '482913');
      expect(codeFromQr('482913'), isNull);
      expect(codeFromQr('https://example.com'), isNull);
      expect(codeFromQr('babushka:pair:12345'), isNull);
    });
  });

  group('router', () {
    const profileSenior = Profile(
      id: 'u1',
      role: UserRole.senior,
      fullName: 'Siti',
    );

    String? go(
      String location, {
      String? userId = 'u1',
      Profile? profile = profileSenior,
      TermsAnswer? terms = (userId: 'u1', accepted: true),
    }) => authRedirect(
      location: location,
      hasBackend: true,
      userId: AsyncData(userId),
      profile: AsyncData(profile),
      terms: AsyncData(terms),
    );

    test('signed out: only public pages', () {
      expect(go('/senior', userId: null), '/');
      expect(go('/sign-in', userId: null), isNull);
      expect(go('/settings', userId: null), isNull);
    });

    test('privacy notice comes before anything else', () {
      expect(go('/senior', terms: (userId: 'u1', accepted: false)), '/consent');
    });

    test('each role stays in its own area', () {
      expect(go('/caregiver'), '/senior');
      expect(go('/admin'), '/senior');
      expect(go('/senior/family'), isNull);
      expect(go('/settings'), isNull);
      expect(go('/'), '/senior');
    });

    test("never acts on the previous user's answers", () {
      expect(go('/senior', userId: 'u2'), '/starting');
    });
  });

  group('sign-up by phone', () {
    testWidgets('senior signs up, agrees to the notice and lands home', (
      tester,
    ) async {
      final backend = FakeBackend();
      final c = await pumpApp(tester, backend: backend);

      await tapText(tester, 'Create an account');
      expect(find.text('Step 1 of 4'), findsOneWidget);
      await tapText(tester, 'For me');

      await tester.enterText(find.byType(TextField), 'Siti');
      await tapText(tester, 'Next');

      expect(find.text('Demo: SMS is not connected'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '012-000 0003');
      await tapText(tester, 'Send me a code');

      expect(find.textContaining('012-000 0003'), findsOneWidget);
      expect(find.textContaining('Never share this code'), findsOneWidget);
      await typeCode(tester, FakeBackend.smsCode);

      // Agree and Not now carry the same style (skill §6).
      expect(location(c), '/consent');
      expect(
        tester.widget(find.widgetWithText(OutlinedButton, 'I agree')),
        isA<OutlinedButton>(),
      );
      expect(
        tester.widget(find.widgetWithText(OutlinedButton, 'Not now')),
        isA<OutlinedButton>(),
      );
      await tapText(tester, 'I agree');

      expect(location(c), '/senior');
      expect(backend.me.name, 'Siti');
      expect(backend.me.role, UserRole.senior);
      expect(backend.consents.last.$3, isTrue);
    });

    testWidgets('a number that is not Malaysian mobile is explained', (
      tester,
    ) async {
      await pumpApp(tester, backend: FakeBackend());
      await tapText(tester, 'I already have an account');
      await tester.enterText(find.byType(TextField), '03-1234 5678');
      await tapText(tester, 'Send me a code');
      expect(find.textContaining('should start with 01'), findsOneWidget);
    });

    testWidgets('signing in with an unknown number says what to do', (
      tester,
    ) async {
      await pumpApp(tester, backend: FakeBackend());
      await tapText(tester, 'I already have an account');
      await tester.enterText(find.byType(TextField), '012-000 0004');
      await tapText(tester, 'Send me a code');
      expect(find.textContaining("couldn't find an account"), findsOneWidget);
    });

    testWidgets('a wrong SMS code shows an error and allows a resend', (
      tester,
    ) async {
      final backend = FakeBackend()
        ..addUser(role: UserRole.senior, name: 'Siti', phone: '+60120000001');
      await pumpApp(tester, backend: backend);
      await tapText(tester, 'I already have an account');
      await tester.enterText(find.byType(TextField), '0120000001');
      await tapText(tester, 'Send me a code');
      await typeCode(tester, '000000');
      expect(find.textContaining('That code is not right'), findsOneWidget);

      await tapText(tester, 'Send a new code');
      expect(find.text('A new code is on its way.'), findsOneWidget);
    });

    testWidgets('a real number in the demo says SMS is not connected', (
      tester,
    ) async {
      await pumpApp(tester, backend: FakeBackend());
      await tapText(tester, 'Create an account');
      await tapText(tester, 'I look after someone');
      await tester.enterText(find.byType(TextField), 'Aminah');
      await tapText(tester, 'Next');
      await tester.enterText(find.byType(TextField), '019-876 5432');
      await tapText(tester, 'Send me a code');
      expect(
        find.textContaining('this demo has no SMS service'),
        findsOneWidget,
      );
    });

    testWidgets('"Back" goes to the previous step, not out of the form', (
      tester,
    ) async {
      await pumpApp(tester, backend: FakeBackend());
      await tapText(tester, 'Create an account');
      await tapText(tester, 'For me');
      expect(find.text('Step 2 of 4'), findsOneWidget);
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 4'), findsOneWidget);
    });
  });

  group('sign-in by email', () {
    testWidgets('wrong password is explained; right one goes home', (
      tester,
    ) async {
      final backend = FakeBackend()
        ..addUser(
          role: UserRole.caregiver,
          name: 'Aminah',
          email: 'aminah@example.test',
          password: 'correct-horse',
        );
      final c = await pumpApp(tester, backend: backend);
      await tapText(tester, 'I already have an account');
      await tapText(tester, 'Use email instead');
      await tester.enterText(find.byType(TextField), 'aminah@example.test');
      await tapText(tester, 'Next');

      await tester.enterText(find.byType(TextField), 'wrong');
      await tapText(tester, 'Sign in');
      expect(find.textContaining('email or password is not right'), findsOne);

      await tester.enterText(find.byType(TextField), 'correct-horse');
      await tapText(tester, 'Sign in');
      expect(location(c), '/caregiver');
    });

    testWidgets('sign-up asks for at least 8 characters', (tester) async {
      await pumpApp(tester, backend: FakeBackend());
      await tapText(tester, 'Create an account');
      await tapText(tester, 'For me');
      await tester.enterText(find.byType(TextField), 'Siti');
      await tapText(tester, 'Next');
      await tapText(tester, 'Use email instead');
      await tester.enterText(find.byType(TextField), 'siti@example.test');
      await tapText(tester, 'Next');
      await tester.enterText(find.byType(TextField), 'short');
      await tapText(tester, 'Create an account');
      expect(find.text('Please use at least 8 characters'), findsOneWidget);
    });
  });

  group('privacy notice', () {
    testWidgets('"Not now" is recorded and signs out', (tester) async {
      final backend = FakeBackend();
      final user = backend.addUser(
        role: UserRole.senior,
        name: 'Siti',
        phone: '+60120000001',
        acceptedTerms: false,
      );
      backend.signInAs(user);
      final c = await pumpApp(tester, backend: backend);
      expect(location(c), '/consent');

      await tapText(tester, 'Read the full notice');
      expect(find.textContaining('Personal Data Protection Act'), findsOne);

      await tapText(tester, 'Not now');
      expect(location(c), '/');
      expect(backend.currentUserId, isNull);
      expect(backend.consents.last, (user.id, ConsentType.terms, false));
    });

    testWidgets('a failed save says so and keeps the person on the notice', (
      tester,
    ) async {
      final backend = FakeBackend();
      backend.signInAs(
        backend.addUser(
          role: UserRole.senior,
          name: 'Siti',
          acceptedTerms: false,
        ),
      );
      final c = await pumpApp(tester, backend: backend);
      backend.failNext = BackendError.offline;
      await tapText(tester, 'I agree');
      expect(find.textContaining('No internet connection'), findsOneWidget);
      expect(location(c), '/consent');
    });
  });

  group('linking a family member', () {
    late FakeBackend backend;
    late FakeUser siti;
    late FakeUser aminah;
    final now = DateTime(2026, 12, 10, 9);

    setUp(() {
      backend = FakeBackend(now: () => now);
      siti = backend.addUser(
        role: UserRole.senior,
        name: 'Siti',
        phone: '+60120000001',
      );
      aminah = backend.addUser(
        role: UserRole.caregiver,
        name: 'Aminah',
        phone: '+60120000002',
      );
    });

    testWidgets('senior sees a grouped code, time left and a QR code', (
      tester,
    ) async {
      backend.signInAs(siti);
      await pumpApp(tester, backend: backend, now: now);
      await tapText(tester, 'My family');

      expect(find.text('482 913'), findsOneWidget);
      expect(find.text('Valid for 15 more minutes'), findsOneWidget);
      expect(
        tester.widget<QrImageView>(find.byType(QrImageView)).semanticsLabel,
        'QR code for 482 913',
      );
      expect(find.text('Share by WhatsApp'), findsOneWidget);
      expect(find.text('No one is linked yet.'), findsOneWidget);

      // Aminah types the code on her phone: the list updates by itself
      // and the used code is cleared.
      backend.linkFromElsewhere(siti, aminah);
      await tester.pumpAndSettle();
      await reveal(tester, find.text('Aminah'));
      expect(find.text('Aminah'), findsOneWidget);
      expect(find.text('482 913'), findsNothing);
      expect(find.text('Get a new code'), findsOneWidget);
    });

    testWidgets('caregiver types the code and is linked', (tester) async {
      backend.signInAs(siti);
      final code = (await backend.createPairingCode()).code;
      backend.signInAs(aminah);

      final c = await pumpApp(tester, backend: backend, now: now);
      expect(find.text('No one linked yet'), findsOneWidget);
      await tapText(tester, 'Link a family member');

      await typeCode(tester, code);
      await tester.enterText(
        find.widgetWithText(TextField, 'How are you related? (optional)'),
        'Daughter',
      );
      await tapText(tester, 'Link');
      expect(find.text('You are now linked to Siti'), findsOneWidget);
      expect(backend.links.single.relationship, 'Daughter');

      await tapText(tester, 'Done');
      expect(location(c), '/caregiver');
      expect(find.text('Siti'), findsOneWidget);
      expect(find.text('Daughter'), findsOneWidget);
    });

    testWidgets('a wrong or used code says to ask for a new one', (
      tester,
    ) async {
      backend.signInAs(aminah);
      await pumpApp(tester, backend: backend, now: now);
      await tapText(tester, 'Link a family member');
      await typeCode(tester, '111111');
      await tapText(tester, 'Link');
      expect(
        find.textContaining('Ask your family member for a new one'),
        findsOne,
      );
    });

    testWidgets('senior turns location on; the caregiver sees it', (
      tester,
    ) async {
      backend
        ..linkFromElsewhere(siti, aminah)
        ..signInAs(siti);
      await pumpApp(tester, backend: backend, now: now);
      await tapText(tester, 'My family');
      await tapText(tester, 'Aminah');

      expect(find.text('What Aminah can see'), findsOneWidget);
      // Location starts off; the state is written in words too.
      final location = find.widgetWithText(SwitchListTile, 'Location');
      expect(tester.widget<SwitchListTile>(location).value, isFalse);
      await tester.tap(location);
      await tester.pumpAndSettle();
      expect(backend.links.single.canViewLocation, isTrue);
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets('removing a link asks first', (tester) async {
      backend
        ..linkFromElsewhere(siti, aminah)
        ..signInAs(aminah);
      final c = await pumpApp(tester, backend: backend, now: now);
      await tapText(tester, 'Siti');
      expect(find.text('Call Siti'), findsOneWidget);
      // Unlinking sits with what Siti shares.
      await tapText(tester, 'What Siti shares with you');

      await tapText(tester, 'Remove link with Siti');
      expect(find.text('Remove the link with Siti?'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(backend.links, hasLength(1));

      await tapText(tester, 'Remove link with Siti');
      await tapText(tester, 'Remove');
      expect(backend.links, isEmpty);
      expect(location(c), '/caregiver');
      expect(find.text('No one linked yet'), findsOneWidget);
    });
  });

  testWidgets('signing out from Settings returns to the welcome screen', (
    tester,
  ) async {
    final backend = FakeBackend();
    backend.signInAs(
      backend.addUser(
        role: UserRole.senior,
        name: 'Siti',
        phone: '+60120000001',
      ),
    );
    final c = await pumpApp(tester, backend: backend);
    c.read(routerProvider).push('/settings');
    await tester.pumpAndSettle();
    expect(find.text('Signed in as Siti'), findsOneWidget);
    expect(find.text('012-000 0001'), findsOneWidget);
    await tapText(tester, 'Sign out');
    expect(location(c), '/');
    expect(find.text('Create an account'), findsOneWidget);
  });

  // New screens at the smallest phone size and the largest text, in both
  // languages (G4, G12).
  for (final locale in ['en', 'ms']) {
    testWidgets(
      'Sprint 1 screens do not overflow: 360w, extra large, $locale',
      (tester) async {
        final backend = FakeBackend(now: () => DateTime(2026, 12, 10, 9));
        final siti = backend.addUser(
          role: UserRole.senior,
          name: 'Siti binti Abdullah',
          phone: '+60120000001',
        );
        final aminah = backend.addUser(
          role: UserRole.caregiver,
          name: 'Aminah binti Ahmad',
          phone: '+60120000002',
        );
        backend.linkFromElsewhere(siti, aminah);

        Future<ProviderContainer> pump() => pumpApp(
          tester,
          backend: backend,
          size: const Size(360, 780),
          textSize: TextSize.extraLarge,
          prefs: {'settings.locale': locale},
          now: DateTime(2026, 12, 10, 9),
        );

        Future<void> visit(ProviderContainer c, List<String> paths) async {
          for (final path in paths) {
            c.read(routerProvider).go(path);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: path);
          }
        }

        final c = await pump();
        await visit(c, ['/sign-up', '/sign-in', '/']);

        backend.signInAs(siti);
        await tester.pumpAndSettle();
        await visit(c, [
          '/senior',
          '/senior/family',
          '/senior/family/${aminah.id}',
        ]);

        backend.signInAs(aminah);
        await tester.pumpAndSettle();
        await visit(c, [
          '/caregiver',
          '/caregiver/link',
          '/caregiver/senior/${siti.id}',
        ]);

        await backend.signOut();
        backend.signInAs(
          backend.addUser(
            role: UserRole.senior,
            name: 'New',
            acceptedTerms: false,
          ),
        );
        await tester.pumpAndSettle();
        await visit(c, ['/consent']);
      },
    );
  }

  // Flutter's accessibility checks on every Sprint 1 screen.
  for (final highContrast in [false, true]) {
    testWidgets('Sprint 1 screens meet tap-target, label and contrast '
        'guidelines${highContrast ? ' (high contrast)' : ''}', (tester) async {
      final handle = tester.ensureSemantics();
      final backend = FakeBackend(now: () => DateTime(2026, 12, 10, 9));
      final siti = backend.addUser(
        role: UserRole.senior,
        name: 'Siti',
        phone: '+60120000001',
      );
      final aminah = backend.addUser(
        role: UserRole.caregiver,
        name: 'Aminah',
        phone: '+60120000002',
      );
      backend.linkFromElsewhere(siti, aminah);
      final c = await pumpApp(
        tester,
        backend: backend,
        prefs: {'settings.highContrast': highContrast},
        now: DateTime(2026, 12, 10, 9),
      );

      Future<void> check(List<String> paths) async {
        for (final path in paths) {
          c.read(routerProvider).go(path);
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
      }

      await check(['/', '/sign-up', '/sign-in']);
      backend.signInAs(siti);
      await tester.pumpAndSettle();
      await check(['/senior/family', '/senior/family/${aminah.id}']);
      backend.signInAs(aminah);
      await tester.pumpAndSettle();
      await check([
        '/caregiver',
        '/caregiver/link',
        '/caregiver/senior/${siti.id}',
      ]);
      handle.dispose();
    });
  }
}
