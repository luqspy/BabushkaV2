import 'dart:async';

import 'package:babushka/core/backend/ai_models.dart';
import 'package:babushka/core/backend/models.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/core/routing/router.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:babushka/features/ai/ai_shared.dart';
import 'package:babushka/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';
import 'fake_speaker.dart';
import 'helpers.dart';

/// Monday 14 December 2026, 10:00 am.
final tenAm = DateTime(2026, 12, 14, 10);

/// Mak Siti (senior) linked to Aminah, who receives alerts.
class Family {
  Family({bool agreed = true}) : backend = FakeBackend(now: () => tenAm) {
    backend.addSampleCourses();
    siti = backend.addUser(
      role: UserRole.senior,
      name: 'Siti binti Abdullah',
      phone: '+60120000001',
    );
    aminah = backend.addUser(
      role: UserRole.caregiver,
      name: 'Aminah',
      phone: '+60120000002',
    );
    backend
      ..linkFromElsewhere(siti, aminah)
      ..signInAs(siti);
    if (agreed) backend.consents.add((siti.id, ConsentType.aiChat, true));
  }

  final FakeBackend backend;
  late final FakeUser siti;
  late final FakeUser aminah;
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

Future<void> type(WidgetTester tester, String text) async {
  final field = find.byType(TextField).last;
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump();
}

Future<ProviderContainer> open(
  WidgetTester tester,
  Family f,
  String path, {
  String locale = 'en',
}) async {
  final c = await pumpApp(
    tester,
    backend: f.backend,
    now: tenAm,
    speaker: FakeSpeaker(),
    prefs: {'settings.locale': locale},
  );
  await go(tester, c, path);
  return c;
}

void main() {
  group('agreeing to the AI notice', () {
    testWidgets('is asked once, before anything is sent', (tester) async {
      final f = Family(agreed: false);
      await open(tester, f, '/senior');
      await tapText(tester, 'AI friend');
      expect(find.text('Before you use the AI'), findsOneWidget);
      expect(find.textContaining("Google's Gemini AI"), findsOneWidget);
      expect(find.textContaining('not what you wrote'), findsOneWidget);
      expect(find.text('Your message'), findsNothing);

      // "Not now" goes back without agreeing.
      await tapText(tester, 'Not now');
      expect(find.text('Before you use the AI'), findsNothing);
      expect(
        f.backend.consents.where((c) => c.$2 == ConsentType.aiChat),
        isEmpty,
      );

      await tapText(tester, 'AI friend');
      await tapText(tester, 'I agree');
      expect(f.backend.consents.last, (f.siti.id, ConsentType.aiChat, true));
      expect(find.text('Your message'), findsOneWidget);
      expect(find.textContaining('not a person'), findsOneWidget);
    });

    testWidgets('the same notice guards the scam checker and the helper', (
      tester,
    ) async {
      final f = Family(agreed: false);
      final c = await open(tester, f, '/senior/scam-check');
      expect(find.text('Before you use the AI'), findsOneWidget);
      await go(tester, c, '/senior/learn/scams/scams-1/ask');
      expect(find.text('Before you use the AI'), findsOneWidget);
    });

    testWidgets('turning it off asks first, then asks again next time', (
      tester,
    ) async {
      final f = Family();
      final c = await open(tester, f, '/senior/companion');
      await tapText(tester, 'Turn off the AI features');
      expect(find.text('Turn off the AI features?'), findsOneWidget);
      await tapText(tester, 'Turn off');
      expect(location(c), '/senior');
      expect(f.backend.consents.last, (f.siti.id, ConsentType.aiChat, false));
      await go(tester, c, '/senior/companion');
      expect(find.text('Before you use the AI'), findsOneWidget);
    });
  });

  group('AI friend', () {
    testWidgets('a starter, a typed message, the reply read aloud', (
      tester,
    ) async {
      final f = Family();
      await open(tester, f, '/senior/companion');
      expect(find.text('Not sure what to say? Tap one:'), findsOneWidget);

      await tapText(tester, 'I feel lonely today');
      expect(f.backend.aiRequests, ['companion|en|I feel lonely today']);
      expect(find.text('Reply to: I feel lonely today'), findsOneWidget);
      expect(find.text('Not sure what to say? Tap one:'), findsNothing);
      expect(find.text('Read it to me'), findsOneWidget);

      // An empty message is not sent.
      await tapText(tester, 'Send');
      expect(find.text('Please write a message first.'), findsOneWidget);
      expect(f.backend.aiRequests, hasLength(1));

      await type(tester, '  I baked a cake  ');
      await tapText(tester, 'Send');
      expect(f.backend.aiRequests.last, 'companion|en|I baked a cake');
      expect(find.text('Reply to: I baked a cake'), findsOneWidget);
      // Only the newest reply has the button.
      expect(find.text('Read it to me'), findsOneWidget);
      expect(find.text('Please write a message first.'), findsNothing);
    });

    testWidgets('shows the message at once while the reply is written', (
      tester,
    ) async {
      final f = Family()..backend.aiHold = Completer();
      await open(tester, f, '/senior/companion');
      await type(tester, 'Hello');
      await tester.tap(find.text('Send').last);
      await tester.pump();
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Your AI friend is writing…'), findsWidgets);
      f.backend.aiHold!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Reply to: Hello'), findsOneWidget);
      expect(find.text('Your AI friend is writing…'), findsNothing);
    });

    testWidgets('crisis words: Befrienders, 999, and who was told', (
      tester,
    ) async {
      final f = Family();
      await open(tester, f, '/senior/companion');
      await type(tester, 'Some days I want to die');
      await tapText(tester, 'Send');
      expect(find.text('You are not alone'), findsOneWidget);
      expect(find.text('Call Befrienders 03-7627 2929'), findsOneWidget);
      expect(find.text('Call 999 (emergency)'), findsOneWidget);
      expect(find.textContaining('We let Aminah know'), findsOneWidget);
      expect(f.backend.supportAlerts.single.seniorId, f.siti.id);
    });

    testWidgets('a failed reply keeps the words and says why', (tester) async {
      final f = Family();
      await open(tester, f, '/senior/companion');
      f.backend.aiConfigured = false;
      await type(tester, 'Hello there');
      await tapText(tester, 'Send');
      expect(find.textContaining('not switched on yet'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Hello there'), findsOneWidget);

      f.backend.failAiNext = const AiException(
        AiProblem.rateLimited,
        retryAfter: Duration(seconds: 30),
      );
      await tapText(tester, 'Send');
      expect(find.textContaining('Please wait 1 minute'), findsOneWidget);

      f.backend.aiConfigured = true;
      await tapText(tester, 'Send');
      expect(find.text('Reply to: Hello there'), findsOneWidget);
      expect(find.textContaining('Please wait'), findsNothing);
    });

    testWidgets('the chat is kept, and deleting it asks first', (tester) async {
      final f = Family();
      f.backend.chats[f.siti.id] = [
        ChatMessage(id: 1, fromSenior: true, text: 'Good morning', at: tenAm),
        ChatMessage(
          id: 2,
          fromSenior: false,
          text: 'Morning, Siti!',
          at: tenAm,
        ),
      ];
      await open(tester, f, '/senior/companion');
      expect(find.text('Morning, Siti!'), findsOneWidget);
      expect(
        // On another day the date comes first ("Dec 14, 10:00").
        find.bySemanticsLabel(
          RegExp(r'^AI friend, (Dec 14, )?10:00.*Morning, Siti!'),
        ),
        findsOneWidget,
      );
      await tapText(tester, 'Delete this chat');
      expect(find.textContaining('cannot be undone'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(f.backend.chats[f.siti.id], hasLength(2));
      await tapText(tester, 'Delete this chat');
      await tapText(tester, 'Delete');
      expect(f.backend.chats[f.siti.id], isNull);
      expect(find.text('Morning, Siti!'), findsNothing);
      expect(find.text('Not sure what to say? Tap one:'), findsOneWidget);
    });

    testWidgets('writes in Malay when the app is in Malay', (tester) async {
      final f = Family();
      await open(tester, f, '/senior/companion', locale: 'ms');
      await tapText(tester, 'Saya rasa sunyi hari ini');
      expect(f.backend.aiRequests.single, startsWith('companion|ms|'));
      expect(find.text('Kawan AI'), findsWidgets);
    });
  });

  group('Is this a scam?', () {
    testWidgets('paste, check, verdict with reasons, then another', (
      tester,
    ) async {
      final f = Family();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => call.method == 'Clipboard.getData'
            ? {'text': 'PDRM: your account is frozen'}
            : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await open(tester, f, '/senior/scam-check');
      await tapText(tester, 'Check this message');
      expect(find.text('Please write a message first.'), findsOneWidget);
      expect(f.backend.aiRequests, isEmpty);

      await tapText(tester, 'Paste');
      expect(
        find.widgetWithText(TextField, 'PDRM: your account is frozen'),
        findsOneWidget,
      );
      await tapText(tester, 'Check this message');
      expect(
        f.backend.aiRequests.single,
        'scam_check|en|PDRM: your account is frozen',
      );
      expect(find.text('Likely a scam'), findsOneWidget);
      expect(find.text('Why'), findsOneWidget);
      expect(find.textContaining('"safe account"'), findsOneWidget);
      expect(find.text('What to do'), findsOneWidget);
      expect(find.textContaining('997 (8 am to 8 pm'), findsOneWidget);
      expect(find.text('Call 997'), findsOneWidget);

      await tapText(tester, 'Check another message');
      expect(find.text('Likely a scam'), findsNothing);
      expect(find.widgetWithText(TextField, 'PDRM'), findsNothing);
    });

    testWidgets('no warning signs is never called safe', (tester) async {
      final f = Family();
      f.backend.scamResult = const ScamResult(
        verdict: ScamVerdict.noClearSigns,
        reasons: [],
        advice: 'Check with your son using his usual number.',
        masked: true,
      );
      await open(tester, f, '/senior/scam-check');
      await type(tester, 'Hi Mak, it is me');
      await tapText(tester, 'Check this message');
      expect(find.text('No clear warning signs'), findsOneWidget);
      expect(find.textContaining('does not prove it is safe'), findsOneWidget);
      expect(find.textContaining('IC or card number'), findsOneWidget);
    });

    testWidgets('an empty clipboard says what to do', (tester) async {
      final f = Family();
      // A phone with nothing copied answers with no text.
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await open(tester, f, '/senior/scam-check');
      await tapText(tester, 'Paste');
      expect(find.textContaining('Nothing has been copied'), findsOneWidget);
    });
  });

  group('lesson helper', () {
    testWidgets('asked from the lesson, answers follow the thread', (
      tester,
    ) async {
      final f = Family();
      final c = await open(tester, f, '/senior/learn/scams/scams-1');
      await tapText(tester, 'Ask a question about this lesson');
      expect(location(c), '/senior/learn/scams/scams-1/ask');
      expect(
        find.textContaining('"How scammers trick people"'),
        findsOneWidget,
      );

      await type(tester, 'How do I block a number?');
      await tapText(tester, 'Ask');
      expect(find.text('Open Settings, then tap Display.'), findsOneWidget);
      expect(find.text('You asked'), findsOneWidget);
      await type(tester, 'And on WhatsApp?');
      await tapText(tester, 'Ask');
      expect(f.backend.helperRequests, [
        'scams-1|How do I block a number?|0',
        'scams-1|And on WhatsApp?|1',
      ]);
      expect(find.text('Read it to me'), findsOneWidget);

      await tapText(tester, 'Back to the lesson');
      expect(location(c), '/senior/learn/scams/scams-1');
    });
  });

  group('caregiver', () {
    Future<ProviderContainer> asAminah(WidgetTester tester, Family f) async {
      f.backend.signInAs(f.aminah);
      return open(tester, f, '/caregiver');
    }

    testWidgets('sees "may need support" without the words, and clears it', (
      tester,
    ) async {
      final f = Family();
      f.backend.supportAlerts.add(
        SupportAlert(id: 'a1', seniorId: f.siti.id, createdAt: tenAm),
      );
      final c = await asAminah(tester, f);
      expect(find.text('Siti binti Abdullah may need support'), findsWidgets);
      await tapText(tester, 'Siti binti Abdullah may need support');
      expect(location(c), '/caregiver/senior/${f.siti.id}');
      expect(
        find.textContaining('You are not shown what Siti binti Abdullah wrote'),
        findsOneWidget,
      );
      await tapText(tester, 'I have checked on Siti binti Abdullah');
      expect(
        find.text('Have you spoken to Siti binti Abdullah?'),
        findsOneWidget,
      );
      await tapText(tester, 'Yes, remove the alert');
      expect(f.backend.resolvedSupport, {'a1'});
      expect(find.text('Siti binti Abdullah may need support'), findsNothing);
    });

    testWidgets('not shown to caregivers without alerts', (tester) async {
      final f = Family();
      f.backend.links[0] = f.backend.links[0].copyWith(canReceiveAlerts: false);
      f.backend.supportAlerts.add(
        SupportAlert(id: 'a1', seniorId: f.siti.id, createdAt: tenAm),
      );
      final c = await asAminah(tester, f);
      expect(find.textContaining('may need support'), findsNothing);
      await go(tester, c, '/caregiver/senior/${f.siti.id}');
      expect(find.textContaining('may need support'), findsNothing);
    });
  });

  test('waiting is said in minutes, or "tomorrow" after the daily limit', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    String wait(int seconds) => aiErrorText(
      l10n,
      AiException(
        AiProblem.rateLimited,
        retryAfter: Duration(seconds: seconds),
      ),
    );
    expect(wait(20), contains('wait 1 minute '));
    expect(wait(150), contains('wait 3 minutes'));
    expect(wait(5 * 3600), contains('try again tomorrow'));
    expect(
      aiErrorText(l10n, const AiException(AiProblem.tooLong, maxLength: 1000)),
      contains('shorter than 1000 letters'),
    );
  });

  // ------------------------------------------------- layout and accessibility

  Future<void> visitAll(
    WidgetTester tester, {
    required Future<void> Function(String) check,
    TextSize? textSize,
    String locale = 'en',
    bool highContrast = false,
    Size size = const Size(412, 915),
  }) async {
    final f = Family(agreed: false);
    f.backend.supportAlerts.add(
      SupportAlert(id: 'a1', seniorId: f.siti.id, createdAt: tenAm),
    );
    final c = await pumpApp(
      tester,
      backend: f.backend,
      now: tenAm,
      size: size,
      textSize: textSize,
      speaker: FakeSpeaker(),
      prefs: {'settings.locale': locale, 'settings.highContrast': highContrast},
    );
    await go(tester, c, '/senior/companion');
    await check('consent');
    await tapOn(tester, find.byType(OutlinedButton).first);
    await check('companion: empty');
    await tapOn(tester, find.byType(OutlinedButton).first);
    await check('companion: reply');
    await type(tester, 'I want to die');
    await tapOn(tester, find.byIcon(Icons.send_rounded));
    await check('companion: support');

    await go(tester, c, '/senior/scam-check');
    await check('scam: input');
    await type(tester, 'Your parcel is held. Pay RM2 at http://pos-my.co');
    await tapOn(tester, find.byIcon(Icons.search_rounded));
    await check('scam: likely');
    for (final verdict in [ScamVerdict.suspicious, ScamVerdict.noClearSigns]) {
      f.backend.scamResult = ScamResult(
        verdict: verdict,
        reasons: const ['It has a link you did not ask for.'],
        advice: 'Do not tap the link.',
        masked: true,
      );
      await tapOn(tester, find.byIcon(Icons.refresh_rounded));
      await type(tester, 'Another message');
      await tapOn(tester, find.byIcon(Icons.search_rounded));
      await check('scam: $verdict');
    }

    await go(tester, c, '/senior/learn/scams/scams-1');
    await check('lesson with Ask');
    await go(tester, c, '/senior/learn/scams/scams-1/ask');
    await type(tester, 'How do I block a number?');
    await tapOn(tester, find.byIcon(Icons.help_outline_rounded).last);
    await check('helper: answer');

    f.backend.signInAs(f.aminah);
    await go(tester, c, '/caregiver');
    await check('caregiver: banner');
    await go(tester, c, '/caregiver/senior/${f.siti.id}');
    await check('caregiver: support card');
  }

  for (final locale in ['en', 'ms']) {
    testWidgets(
      'Sprint 5 screens do not overflow: 360w, extra large, $locale',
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
    testWidgets('Sprint 5 screens meet tap-target, label and contrast '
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
