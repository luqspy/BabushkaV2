import 'package:babushka/core/backend/chat_models.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';
import 'messaging_test.dart'
    show World, go, location, open, tapOn, tapText, tenAm, type;

// Sprint 6.1: friends between older people, typing, Sent / Delivered /
// Seen, and the Messages inbox.

extension on World {
  /// Mak Siti joins the recipes group, where Pak Ali already is.
  void shareGroup() => backend.joinFromElsewhere(siti, cooking);

  /// Pak Ali and Mak Siti become friends (he asks, she accepts).
  void makeFriends() {
    shareGroup();
    backend
      ..requestFromElsewhere(ali, siti)
      ..answerFromElsewhere(siti, ali, accept: true);
  }

  /// Their one-to-one chat, as Siti.
  Future<String> chatWith(FakeUser other) async {
    final me = backend.currentUserId;
    backend.currentUserId = siti.id;
    final id = await backend.openFamilyChat(other.id);
    backend.currentUserId = me;
    return id;
  }
}

/// The typing dots never settle, so screens with them are pumped in steps.
Future<void> settleTyping(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('Friend requests', () {
    testWidgets('Pak Ali asks from their group; she accepts, and they chat', (
      tester,
    ) async {
      final w = World()..shareGroup();
      expect(
        w.backend.requestFromElsewhere(w.ali, w.siti),
        FriendRequestResult.sent,
      );
      final c = await open(tester, w, '/senior/chat');
      expect(find.text('1 person is asking to be your friend'), findsOne);

      await tapText(tester, 'Friends & requests');
      expect(location(c), '/senior/friends');
      expect(find.text('Asking to be your friend (1)'), findsOneWidget);
      expect(find.text('Pak Ali'), findsOneWidget);
      expect(find.text('You are both in Hobbies & recipes'), findsOneWidget);
      expect(find.text('Your friends (0)'), findsOneWidget);

      await tapText(tester, 'Accept');
      expect(find.text('No requests right now.'), findsOneWidget);
      expect(find.text('Your friends (1)'), findsOneWidget);

      await tapText(tester, 'Message');
      expect(location(c), '/senior/chat/${w.ali.id}');
      expect(find.text('Pak Ali'), findsWidgets);
      await type(tester, 'Salam Pak Ali');
      await tapText(tester, 'Send');
      expect(w.backend.messages.single.body, 'Salam Pak Ali');

      await go(tester, c, '/senior/chat');
      expect(find.text('Friends'), findsOneWidget);
      expect(find.text('You: Salam Pak Ali'), findsOneWidget);
    });

    testWidgets('Decline asks first, and Pak Ali is not told', (tester) async {
      final w = World()..shareGroup();
      w.backend.requestFromElsewhere(w.ali, w.siti);
      await open(tester, w, '/senior/friends');
      await tapText(tester, 'Decline');
      expect(find.text("Decline Pak Ali's request?"), findsOneWidget);
      expect(find.text("Pak Ali won't be told."), findsOneWidget);
      await tapOn(tester, find.widgetWithText(FilledButton, 'Decline'));
      expect(find.text('No requests right now.'), findsOneWidget);

      // He sees nothing, and can't ask again for 30 days.
      w.backend.signInAs(w.ali);
      expect(await w.backend.fetchFriends(), isEmpty);
      w.backend.signInAs(w.siti);
      expect(
        w.backend.requestFromElsewhere(w.ali, w.siti),
        FriendRequestResult.refused,
      );
    });

    testWidgets('she asks someone from a group message, then cancels', (
      tester,
    ) async {
      final w = World()..shareGroup();
      w.backend.postFromElsewhere(w.ali, w.cooking, 'Rendang needs patience.');
      final c = await open(tester, w, '/senior/groups/${w.cooking}');
      await tapText(tester, 'Rendang needs patience.');
      await tapText(tester, 'Add Pak Ali as a friend');
      expect(
        find.text('Request sent to Pak Ali. You can chat once they accept.'),
        findsOneWidget,
      );
      await tapText(tester, 'Done');

      await tapText(tester, 'Rendang needs patience.');
      expect(find.text('Add Pak Ali as a friend'), findsNothing);
      await tapText(tester, 'Cancel');

      await go(tester, c, '/senior/friends');
      expect(find.text('Waiting for an answer (1)'), findsOneWidget);
      await tapText(tester, 'Cancel request');
      expect(find.text('You are not waiting for any answers.'), findsOne);
      expect(w.backend.friendships, isEmpty);
    });

    testWidgets('by phone number: a closed or unknown number gets the same '
        'answer', (tester) async {
      final w = World();
      w.backend
        ..addUser(
          role: UserRole.senior,
          name: 'Uncle Lim',
          phone: '+60120000007',
        )
        ..noRequestsByPhone.add(
          w.backend
              .addUser(
                role: UserRole.senior,
                name: 'Puan Rose',
                phone: '+60120000008',
              )
              .id,
        );
      await open(tester, w, '/senior/friends');

      await tapText(tester, 'Send request');
      expect(find.text('Type a phone number first.'), findsOneWidget);

      for (final number in ['012-000 0009', '+60120000008']) {
        await type(tester, number);
        await tapText(tester, 'Send request');
        expect(
          find.text("We couldn't send a request to this number."),
          findsOneWidget,
          reason: number,
        );
        await tapText(tester, 'Done');
      }

      await type(tester, '012-000 0007');
      await tapText(tester, 'Send request');
      expect(
        find.text('Request sent. You can chat once they accept.'),
        findsOneWidget,
      );
      await tapText(tester, 'Done');
      expect(find.text('Uncle Lim'), findsOneWidget);
      expect(find.text('Waiting for an answer (1)'), findsOneWidget);
    });

    testWidgets('she chooses who can send her requests', (tester) async {
      final w = World();
      await open(tester, w, '/senior/friends');
      await tapText(tester, 'Only people in my groups');
      expect(w.backend.noRequestsByPhone, contains(w.siti.id));
      await tapText(tester, 'People in my groups and people with my number');
      expect(w.backend.noRequestsByPhone, isEmpty);
    });

    testWidgets('the 11th request in a day is refused with a reason', (
      tester,
    ) async {
      final w = World();
      await open(tester, w, '/senior/friends');
      for (var i = 0; i < 10; i++) {
        await w.backend.requestFriendByPhone('0129999999');
      }
      await type(tester, '0129999999');
      await tapText(tester, 'Send request');
      expect(
        find.text(
          'You have sent 10 friend requests today. Please try again tomorrow.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('without a friendship there is no private chat', (
      tester,
    ) async {
      final w = World()..shareGroup();
      await open(tester, w, '/senior/chat/${w.ali.id}');
      expect(
        find.text(
          'You can only send messages to family you are linked with, '
          'and to friends.',
        ),
        findsOneWidget,
      );
      expect(find.text('Send'), findsNothing);
    });

    testWidgets('removing a friend closes the chat but keeps it readable', (
      tester,
    ) async {
      final w = World()..makeFriends();
      final chat = await w.chatWith(w.ali);
      w.backend.postFromElsewhere(w.ali, chat, 'Jumpa esok');
      final c = await open(tester, w, '/senior/friends');
      await tapText(tester, 'More');
      await tapText(tester, 'Remove friend');
      expect(find.text('Remove Pak Ali as a friend?'), findsOneWidget);
      await tapOn(tester, find.widgetWithText(FilledButton, 'Remove friend'));
      expect(find.text('Your friends (0)'), findsOneWidget);

      await go(tester, c, '/senior/chat/${w.ali.id}');
      expect(find.text('Jumpa esok'), findsOneWidget);
      expect(
        find.text(
          "You are no longer friends, so you can't send messages here. "
          'You can still read them.',
        ),
        findsOneWidget,
      );
      expect(find.text('Send'), findsNothing);
    });

    testWidgets('blocking a friend ends the friendship', (tester) async {
      final w = World()..makeFriends();
      await open(tester, w, '/senior/friends');
      await tapText(tester, 'More');
      await tapText(tester, 'Block Pak Ali');
      await tapOn(tester, find.widgetWithText(FilledButton, 'Block'));
      expect(find.text('Your friends (0)'), findsOneWidget);
      expect(w.backend.friendships, isEmpty);
      expect(w.backend.blocks.keys, contains((w.siti.id, w.ali.id)));
    });

    testWidgets('a friend chat offers Report and Block; family does not', (
      tester,
    ) async {
      final w = World()..makeFriends();
      final friend = await w.chatWith(w.ali);
      final family = await w.familyChat();
      w.backend
        ..postFromElsewhere(w.ali, friend, 'Hello friend')
        ..postFromElsewhere(w.aminah, family, 'Hello Mak');
      final c = await open(tester, w, '/senior/chat/${w.ali.id}');
      await tapText(tester, 'Hello friend');
      expect(find.text('Report this message'), findsOneWidget);
      expect(find.text('Block Pak Ali'), findsOneWidget);
      await tapText(tester, 'Cancel');

      await go(tester, c, '/senior/chat/${w.aminah.id}');
      await tapText(tester, 'Hello Mak');
      expect(find.text('Report this message'), findsNothing);
      expect(find.text('Block Aminah'), findsNothing);
    });
  });

  group('Live chat details', () {
    testWidgets('Sent, then Delivered, then Seen, under her latest message '
        'only', (tester) async {
      final w = World();
      final chat = await w.familyChat();
      await open(tester, w, '/senior/chat/${w.aminah.id}');
      await type(tester, 'Hello');
      await tapText(tester, 'Send');
      expect(find.text('Sent'), findsOneWidget);
      expect(find.byIcon(Icons.done_rounded), findsOneWidget);

      await type(tester, 'Are you free today?');
      await tapText(tester, 'Send');
      expect(find.text('Sent'), findsOneWidget, reason: 'latest only');

      w.backend.marksFromElsewhere(w.aminah, chat);
      await tester.pumpAndSettle();
      expect(find.text('Delivered'), findsOneWidget);
      expect(find.byIcon(Icons.done_all_rounded), findsOneWidget);

      w.backend.marksFromElsewhere(w.aminah, chat, read: true);
      await tester.pumpAndSettle();
      expect(find.textContaining(RegExp(r'^Seen 10:00')), findsOneWidget);
      expect(find.text('Delivered'), findsNothing);
    });

    testWidgets('her app tells the server it received messages', (
      tester,
    ) async {
      final w = World();
      final chat = await w.familyChat();
      w.backend.postFromElsewhere(w.aminah, chat, 'Mak, dah makan?');
      await open(tester, w, '/senior');
      final mine = w.backend.members[chat]![w.siti.id]!;
      expect(mine.deliveredAt, tenAm);
      expect(mine.readAt, DateTime(2000), reason: 'not opened yet');
    });

    testWidgets('"is typing…" shows in words, and goes after 5 seconds or '
        'when the message arrives', (tester) async {
      final w = World();
      final chat = await w.familyChat();
      await open(tester, w, '/senior/chat/${w.aminah.id}');

      w.backend.signalFromElsewhere(w.aminah, chat, ChatSignal.typing);
      await settleTyping(tester);
      expect(find.text('Aminah is typing…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await settleTyping(tester);
      expect(find.text('Aminah is typing…'), findsNothing);

      w.backend.signalFromElsewhere(w.aminah, chat, ChatSignal.typing);
      await settleTyping(tester);
      expect(find.text('Aminah is typing…'), findsOneWidget);
      w.backend.postFromElsewhere(w.aminah, chat, 'Sudah, Mak');
      await settleTyping(tester);
      expect(find.text('Aminah is typing…'), findsNothing);
      expect(find.text('Sudah, Mak'), findsOneWidget);

      w.backend.signalFromElsewhere(w.aminah, chat, ChatSignal.typing);
      await settleTyping(tester);
      w.backend.signalFromElsewhere(w.aminah, chat, ChatSignal.left);
      await settleTyping(tester);
      expect(find.text('Aminah is typing…'), findsNothing);
    });

    testWidgets('typing sends a signal at most every 2 seconds', (
      tester,
    ) async {
      final w = World();
      final chat = await w.familyChat();
      await open(tester, w, '/senior/chat/${w.aminah.id}');
      await type(tester, 'H');
      await type(tester, 'He');
      await type(tester, 'Hel');
      expect(w.backend.typingSent, [chat]);
    });

    testWidgets('an ex-friend gets no typing signals through', (tester) async {
      final w = World()..makeFriends();
      final chat = await w.chatWith(w.ali);
      await open(tester, w, '/senior/chat/${w.ali.id}');
      w.backend.friendships.clear();
      w.backend.signalFromElsewhere(w.ali, chat, ChatSignal.typing);
      await settleTyping(tester);
      expect(find.text('Pak Ali is typing…'), findsNothing);
    });

    testWidgets('the dots stay still with reduced motion; the words show', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final w = World();
      final chat = await w.familyChat();
      await open(tester, w, '/senior/chat/${w.aminah.id}');
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      w.backend.signalFromElsewhere(w.aminah, chat, ChatSignal.typing);
      await tester.pump();
      await tester.pump();
      expect(find.text('Aminah is typing…'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Aminah is typing…'),
        findsOneWidget,
        reason: 'read aloud as it appears',
      );
      // Nothing animates, so the screen settles.
      await tester.pumpAndSettle();
      handle.dispose();
    });
  });

  /// Every Sprint 6.1 screen with something on it.
  Future<void> visitAll(
    WidgetTester tester, {
    required Future<void> Function(String) check,
    String locale = 'en',
    TextSize? textSize,
    Size size = const Size(412, 915),
    bool highContrast = false,
  }) async {
    final w = World()..makeFriends();
    final mei = w.backend.addUser(role: UserRole.senior, name: 'Auntie Mei');
    final lim = w.backend.addUser(role: UserRole.senior, name: 'Uncle Lim');
    w.backend
      ..joinFromElsewhere(mei, w.cooking)
      ..joinFromElsewhere(lim, w.cooking)
      ..requestFromElsewhere(mei, w.siti)
      ..signInAs(w.siti);
    await w.backend.requestFriend(lim.id);
    final chat = await w.chatWith(w.ali);
    w.backend.postFromElsewhere(
      w.ali,
      chat,
      'Kita jumpa di taman esok pagi, lepas sarapan. Bawa topi sebab panas.',
    );
    await w.backend.sendMessage(chat, 'Baik, Pak Ali. Jumpa esok!');
    w.backend.marksFromElsewhere(w.ali, chat, read: true);

    final c = await open(
      tester,
      w,
      '/senior/chat',
      locale: locale,
      textSize: textSize,
      size: size,
      highContrast: highContrast,
    );
    await check('messages');
    await go(tester, c, '/senior/friends');
    await check('friends');
    await go(tester, c, '/senior/chat/${w.ali.id}');
    await check('friend chat');
    w.backend.signalFromElsewhere(w.ali, chat, ChatSignal.typing);
    await settleTyping(tester);
    await check('friend chat, typing');
    await tester.pump(const Duration(seconds: 6));
  }

  for (final locale in ['en', 'ms']) {
    testWidgets(
      'Sprint 6.1 screens do not overflow: 360w, extra large, $locale',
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
    testWidgets('Sprint 6.1 screens meet tap-target, label and contrast '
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
