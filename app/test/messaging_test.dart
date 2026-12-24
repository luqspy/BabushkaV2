import 'package:babushka/core/backend/ai_models.dart';
import 'package:babushka/core/backend/chat_models.dart';
import 'package:babushka/core/backend/models.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/core/routing/router.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';
import 'fake_speaker.dart';
import 'helpers.dart';

// Sprint 6: family chat, groups, report and block, the moderation queue.

/// Monday 14 December 2026, 10:00 am.
final tenAm = DateTime(2026, 12, 14, 10);

/// Mak Siti (senior) linked to Aminah; Pak Ali, another senior; the admin;
/// and two groups made by the admin.
class World {
  World() : backend = FakeBackend(now: () => tenAm) {
    siti = backend.addUser(
      role: UserRole.senior,
      name: 'Mak Siti',
      phone: '+60120000001',
    );
    aminah = backend.addUser(
      role: UserRole.caregiver,
      name: 'Aminah',
      phone: '+60120000002',
    );
    ali = backend.addUser(role: UserRole.senior, name: 'Pak Ali');
    admin = backend.addUser(role: UserRole.admin, name: 'Admin');
    cooking = backend.addChannel(
      'hobbies-recipes',
      'Hobbies & recipes',
      ms: 'Hobi & resipi',
      about: 'Gardening, cooking, crafts and more.',
    );
    health = backend.addChannel(
      'health-wellbeing',
      'Health & wellbeing',
      ms: 'Kesihatan & kesejahteraan',
      about: 'Share tips on staying active. No medical advice.',
    );
    backend
      ..linkFromElsewhere(siti, aminah)
      ..joinFromElsewhere(ali, cooking)
      ..signInAs(siti);
  }

  final FakeBackend backend;
  late final FakeUser siti;
  late final FakeUser aminah;
  late final FakeUser ali;
  late final FakeUser admin;
  late final String cooking;
  late final String health;

  /// The family chat between Siti and Aminah, as Siti.
  Future<String> familyChat() async {
    final me = backend.currentUserId;
    backend.currentUserId = siti.id;
    final id = await backend.openFamilyChat(aminah.id);
    backend.currentUserId = me;
    return id;
  }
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
  World w,
  String path, {
  String locale = 'en',
  TextSize? textSize,
  Size size = const Size(412, 915),
  bool highContrast = false,
}) async {
  final c = await pumpApp(
    tester,
    backend: w.backend,
    now: tenAm,
    speaker: FakeSpeaker(),
    textSize: textSize,
    size: size,
    prefs: {'settings.locale': locale, 'settings.highContrast': highContrast},
  );
  await go(tester, c, path);
  return c;
}

void main() {
  group('Messages', () {
    testWidgets('she writes to Aminah from the home screen', (tester) async {
      final w = World();
      final c = await open(tester, w, '/senior');
      await tapText(tester, 'Messages');
      expect(location(c), '/senior/chat');
      expect(find.text('Aminah'), findsOneWidget);
      expect(find.text('No messages yet'), findsOneWidget);

      await tapText(tester, 'Aminah');
      expect(location(c), '/senior/chat/${w.aminah.id}');
      expect(find.textContaining("can't send notifications yet"), findsOne);
      await tapText(tester, 'Send');
      expect(find.text('Please write a message first.'), findsOneWidget);
      expect(w.backend.messages, isEmpty);

      await type(tester, '  Selamat pagi, Aminah  ');
      await tapText(tester, 'Send');
      expect(w.backend.messages.single.body, 'Selamat pagi, Aminah');
      expect(find.text('Selamat pagi, Aminah'), findsOneWidget);
      expect(find.textContaining('You · 10:00'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(r'^You, 10:00.*Selamat pagi, Aminah$')),
        findsOneWidget,
      );
    });

    testWidgets('new messages show as a count until she reads them, and '
        'arrive while the chat is open', (tester) async {
      final w = World();
      final chat = await w.familyChat();
      w.backend.postFromElsewhere(w.aminah, chat, 'Mak, dah makan?');
      final c = await open(tester, w, '/senior');
      expect(find.text('1 new message'), findsOneWidget);

      await tapText(tester, 'Messages');
      expect(find.text('1 new message'), findsOneWidget);
      expect(find.text('Mak, dah makan?'), findsOneWidget);

      await tapText(tester, 'Aminah');
      expect(find.textContaining('Aminah · 10:00'), findsOneWidget);
      // Realtime: Aminah writes again while the chat is open.
      w.backend.postFromElsewhere(w.aminah, chat, 'Jumpa petang nanti');
      await tester.pumpAndSettle();
      expect(find.text('Jumpa petang nanti'), findsOneWidget);

      await go(tester, c, '/senior');
      expect(find.text('1 new message'), findsNothing);
      expect(find.textContaining('new message'), findsNothing);
    });

    testWidgets('a message that fails keeps its words and can be sent again', (
      tester,
    ) async {
      final w = World();
      await open(tester, w, '/senior/chat/${w.aminah.id}');
      w.backend.failNext = BackendError.offline;
      await type(tester, 'Are you coming on Sunday?');
      await tapText(tester, 'Send');
      expect(find.text('You · Not sent. Tap to try again.'), findsOneWidget);
      expect(find.textContaining('No internet connection'), findsWidgets);
      expect(w.backend.messages, isEmpty);

      await tapText(tester, 'Are you coming on Sunday?');
      expect(w.backend.messages.single.body, 'Are you coming on Sunday?');
      expect(find.textContaining('Not sent'), findsNothing);
    });

    testWidgets('her own message can be removed, after asking', (tester) async {
      final w = World();
      await w.familyChat();
      await open(tester, w, '/senior/chat/${w.aminah.id}');
      await type(tester, 'Wrong chat, sorry');
      await tapText(tester, 'Send');
      await tapText(tester, 'Wrong chat, sorry');
      expect(find.text('Copy the words'), findsOneWidget);
      // Family chats have no Report or Block: those are for groups.
      expect(find.text('Report this message'), findsNothing);
      await tapText(tester, 'Remove my message');
      expect(find.text('Remove this message?'), findsOneWidget);
      await tapText(tester, 'Remove');
      expect(find.text('Message removed'), findsOneWidget);
      expect(find.text('Wrong chat, sorry'), findsNothing);
    });

    testWidgets('Aminah chats from Mak Siti\'s page', (tester) async {
      final w = World();
      final chat = await w.familyChat();
      w.backend.postFromElsewhere(w.siti, chat, 'Hello dear');
      w.backend.signInAs(w.aminah);
      final c = await open(tester, w, '/caregiver/senior/${w.siti.id}');
      expect(find.text('Chat with Mak Siti'), findsOneWidget);
      expect(find.text('1 new message'), findsOneWidget);
      await tapText(tester, 'Chat with Mak Siti');
      expect(location(c), '/caregiver/senior/${w.siti.id}/chat');
      expect(find.text('Hello dear'), findsOneWidget);
      await type(tester, 'Hi Mak!');
      await tapText(tester, 'Send');
      expect(w.backend.messages.last.senderId, w.aminah.id);
      expect(find.text('Hi Mak!'), findsOneWidget);
    });

    testWidgets('after the link is removed, the chat can be read but not '
        'written to', (tester) async {
      final w = World();
      final chat = await w.familyChat();
      w.backend.postFromElsewhere(w.aminah, chat, 'See you');
      w.backend.links.clear();
      await open(tester, w, '/senior/chat/${w.aminah.id}');
      expect(find.text('See you'), findsOneWidget);
      expect(find.textContaining('no longer linked'), findsOneWidget);
      expect(find.text('Send'), findsNothing);
    });

    testWidgets('with nobody linked it leads to her family code', (
      tester,
    ) async {
      final w = World();
      w.backend.links.clear();
      final c = await open(tester, w, '/senior/chat');
      expect(find.textContaining('Nobody in your family is linked'), findsOne);
      await tapText(tester, 'Show my family code');
      expect(location(c), '/senior/family');
    });

    testWidgets('the AI friend\'s nudge opens the chat with a draft she sends '
        'herself', (tester) async {
      final w = World();
      w.backend.consents.add((w.siti.id, ConsentType.aiChat, true));
      w.backend.nudgeNext = Nudge(caregiverId: w.aminah.id, name: 'Aminah');
      final c = await open(tester, w, '/senior/companion');
      await type(tester, 'I miss Aminah');
      await tapText(tester, 'Send');
      await tapText(tester, 'Send Aminah a message');
      expect(location(c), '/senior/chat/${w.aminah.id}');
      expect(find.text('Hello Aminah, I was thinking of you.'), findsOneWidget);
      // Nothing is sent until she taps Send.
      expect(w.backend.messages, isEmpty);
      await tapText(tester, 'Send');
      expect(
        w.backend.messages.single.body,
        'Hello Aminah, I was thinking of you.',
      );
    });

    testWidgets('family can reply to a shared story in the chat', (
      tester,
    ) async {
      final w = World();
      final id = await w.backend.saveMemoryStory(
        topic: MemoryTopic.childhood,
        title: 'The kampung school',
        body: 'We walked to school along the river.',
      );
      await w.backend.setStorySharing(id, {w.aminah.id});
      w.backend.signInAs(w.aminah);
      final c = await open(
        tester,
        w,
        '/caregiver/senior/${w.siti.id}/stories/$id',
      );
      await tapText(tester, 'Reply in Family chat');
      expect(location(c), '/caregiver/senior/${w.siti.id}/chat');
      await type(
        tester,
        'About your story “The kampung school”: I love this one.',
      );
      await tapText(tester, 'Send');
      expect(w.backend.messages.single.body, contains('kampung school'));
    });
  });

  group('Groups', () {
    testWidgets('she joins a group, writes, and leaves again', (tester) async {
      final w = World();
      final c = await open(tester, w, '/senior');
      await tapText(tester, 'Groups');
      expect(location(c), '/senior/groups');
      expect(find.textContaining('Never share codes'), findsOneWidget);
      expect(find.text('Hobbies & recipes'), findsOneWidget);
      expect(find.text('1 member'), findsOneWidget);
      expect(find.text('No members yet'), findsOneWidget);

      await tapOn(tester, find.text('Join this group').first);
      expect(location(c), '/senior/groups/${w.cooking}');
      await type(tester, 'Who has a good rendang recipe?');
      await tapText(tester, 'Send');
      expect(w.backend.messages.single.conversationId, w.cooking);

      w.backend.postFromElsewhere(w.ali, w.cooking, 'Slow cook it for hours.');
      await tester.pumpAndSettle();
      expect(find.textContaining('Pak Ali · 10:00'), findsOneWidget);

      await tapText(tester, 'Leave this group');
      expect(find.text('Leave Hobbies & recipes?'), findsOneWidget);
      await tapText(tester, 'Leave');
      expect(location(c), '/senior/groups');
      expect(find.text('Join this group'), findsNWidgets(2));
    });

    testWidgets('she reports a scam message, then blocks the sender; '
        'People you blocked can undo it', (tester) async {
      final w = World();
      w.backend.joinFromElsewhere(w.siti, w.cooking);
      w.backend.postFromElsewhere(
        w.ali,
        w.cooking,
        'Send me your bank code and I will double your money',
      );
      final c = await open(tester, w, '/senior/groups/${w.cooking}');
      await tapText(
        tester,
        'Send me your bank code and I will double your money',
      );
      expect(find.text('Report this message'), findsOneWidget);
      expect(find.text('Block Pak Ali'), findsOneWidget);
      // Her own words are never removable by her from someone else's message.
      expect(find.text('Remove my message'), findsNothing);

      await tapText(tester, 'Report this message');
      expect(find.textContaining("Pak Ali won't be told"), findsOneWidget);
      await tapText(tester, 'Send report');
      expect(find.text('Please choose what is wrong.'), findsOneWidget);
      await tapText(tester, 'Asks for money, codes or bank details');
      await tapText(tester, 'Send report');
      expect(w.backend.reports.single.category, ReportCategory.scam);
      expect(w.backend.reports.single.reporterId, w.siti.id);

      expect(find.textContaining('Your report was sent'), findsOneWidget);
      await tapText(tester, 'Block Pak Ali');
      expect(find.text('Block Pak Ali?'), findsOneWidget);
      await tapText(tester, 'Block');
      expect(w.backend.blocks.keys.single, (w.siti.id, w.ali.id));
      expect(find.textContaining('double your money'), findsNothing);

      await go(tester, c, '/senior/groups');
      await tapText(tester, 'People you blocked');
      expect(find.text('Pak Ali'), findsOneWidget);
      await tapText(tester, 'Unblock');
      expect(w.backend.blocks, isEmpty);
      expect(find.text('Pak Ali is unblocked.'), findsOneWidget);
      expect(find.text("You haven't blocked anyone."), findsOneWidget);
    });

    testWidgets('a moderator can be reported but not blocked', (tester) async {
      final w = World();
      w.backend
        ..joinFromElsewhere(w.siti, w.cooking)
        ..joinFromElsewhere(w.admin, w.cooking, moderator: true)
        ..postFromElsewhere(w.admin, w.cooking, 'Please be kind here.');
      await open(tester, w, '/senior/groups/${w.cooking}');
      await tester.tap(find.textContaining('Please be kind here.'));
      await tester.pumpAndSettle();
      expect(find.text('Report this message'), findsOneWidget);
      expect(find.text('Block Admin'), findsNothing);
    });

    testWidgets('a group she has not joined offers Join; a missing one says '
        'so', (tester) async {
      final w = World();
      final c = await open(tester, w, '/senior/groups/${w.health}');
      expect(find.text('Health & wellbeing'), findsOneWidget);
      expect(find.text('Send'), findsNothing);
      await tapText(tester, 'Join this group');
      expect(find.text('Write to the group'), findsOneWidget);
      expect(w.backend.members[w.health]!.keys, contains(w.siti.id));

      await go(tester, c, '/senior/groups/no-such-group');
      expect(find.text('This group is no longer available.'), findsOneWidget);
      await tapText(tester, 'See all groups');
      expect(location(c), '/senior/groups');
    });

    testWidgets('someone stopped by the admin can read but not write', (
      tester,
    ) async {
      final w = World();
      w.backend.joinFromElsewhere(w.siti, w.cooking);
      w.backend.channelBans.add(w.siti.id);
      await open(tester, w, '/senior/groups/${w.cooking}');
      expect(find.textContaining("can't write in groups any more"), findsOne);
      expect(find.text('Send'), findsNothing);
    });
  });

  group('Moderation queue', () {
    testWidgets('the admin removes a reported message and stops the sender '
        'writing in groups', (tester) async {
      final w = World();
      w.backend.joinFromElsewhere(w.siti, w.cooking);
      final m = w.backend.postFromElsewhere(
        w.ali,
        w.cooking,
        'Click this link to claim your prize',
      );
      await w.backend.report(
        messageId: m.id,
        userId: w.ali.id,
        conversationId: w.cooking,
        category: ReportCategory.scam,
        note: 'He wants my IC number',
      );
      w.backend.signInAs(w.admin);
      await open(tester, w, '/admin', size: const Size(1280, 900));
      await tapText(tester, 'Moderation');
      expect(find.text('1 report waiting'), findsOneWidget);
      expect(find.text('Click this link to claim your prize'), findsOneWidget);
      expect(find.textContaining('In the group Hobbies & recipes'), findsOne);
      expect(find.textContaining('Sent by Pak Ali'), findsOne);
      expect(find.textContaining('Reported by Mak Siti'), findsOne);
      expect(find.text("Reporter's note: He wants my IC number"), findsOne);

      await tapText(tester, 'Remove and stop them writing in groups');
      expect(find.text('Nothing waiting'), findsOneWidget);
      await tapText(tester, 'Dealt with');
      expect(
        find.text('Handled: removed, and stopped from writing in groups'),
        findsOneWidget,
      );
      expect(w.backend.messages.single.removed, isTrue);
      expect(w.backend.channelBans, {w.ali.id});
      // The admin still sees the words that were removed.
      expect(find.text('Click this link to claim your prize'), findsOneWidget);
    });
  });

  // Every Sprint 6 screen at the hardest settings.
  Future<void> visitAll(
    WidgetTester tester, {
    required Future<void> Function(String) check,
    TextSize? textSize,
    String locale = 'en',
    Size size = const Size(412, 915),
    bool highContrast = false,
  }) async {
    final w = World();
    final chat = await w.familyChat();
    w.backend
      ..postFromElsewhere(w.aminah, chat, 'Mak, dah makan? Jangan lupa ubat.')
      ..joinFromElsewhere(w.siti, w.cooking);
    final m = w.backend.postFromElsewhere(
      w.ali,
      w.cooking,
      'Slow cook the rendang for three hours, stirring now and then.',
    );
    final c = await open(
      tester,
      w,
      '/senior',
      locale: locale,
      textSize: textSize,
      size: size,
      highContrast: highContrast,
    );
    await check('home with unread');
    for (final path in [
      '/senior/chat',
      '/senior/chat/${w.aminah.id}',
      '/senior/groups',
      '/senior/groups/${w.cooking}',
    ]) {
      await go(tester, c, path);
      await check(path);
    }
    await tapOn(tester, find.textContaining('Slow cook').last);
    await check('message options');
    await tapOn(tester, find.byIcon(Icons.flag_outlined));
    await check('report sheet');
    await tapOn(tester, find.byIcon(Icons.flag_rounded).last);
    await check('report: pick one');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await w.backend.block(w.ali.id);
    await go(tester, c, '/senior/blocked');
    await check('blocked people');

    w.backend.signInAs(w.aminah);
    await go(tester, c, '/caregiver/senior/${w.siti.id}');
    await check('caregiver: senior page');
    await go(tester, c, '/caregiver/senior/${w.siti.id}/chat');
    await check('caregiver: chat');

    w.backend.signInAs(w.siti);
    await w.backend.report(
      messageId: m.id,
      category: ReportCategory.rude,
      conversationId: w.cooking,
    );
    w.backend.signInAs(w.admin);
    await go(tester, c, '/admin');
    await tapOn(tester, find.byIcon(Icons.flag_rounded).last);
    await check('admin: moderation');
  }

  for (final locale in ['en', 'ms']) {
    testWidgets(
      'Sprint 6 screens do not overflow: 360w, extra large, $locale',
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
    testWidgets('Sprint 6 screens meet tap-target, label and contrast '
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
