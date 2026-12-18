import 'package:babushka/core/backend/ai_models.dart';
import 'package:babushka/core/backend/models.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/core/routing/router.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:babushka/core/speech/listener.dart';
import 'package:babushka/features/ai/ai_shared.dart';
import 'package:babushka/features/ai/memory_notes.dart';
import 'package:babushka/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';
import 'fake_listener.dart';
import 'fake_speaker.dart';
import 'helpers.dart';

// Sprint 5.5: talk or type, the memory book, and nudges toward family.

/// Monday 14 December 2026, 10:00 am.
final tenAm = DateTime(2026, 12, 14, 10);

/// Mak Siti (senior) linked to Aminah; she has agreed to the AI notice.
class Family {
  Family({bool linked = true, String? aminahPhone = '+60120000002'})
    : backend = FakeBackend(now: () => tenAm) {
    siti = backend.addUser(
      role: UserRole.senior,
      name: 'Siti binti Abdullah',
      phone: '+60120000001',
    );
    aminah = backend.addUser(
      role: UserRole.caregiver,
      name: 'Aminah',
      phone: aminahPhone,
    );
    if (linked) backend.linkFromElsewhere(siti, aminah);
    backend
      ..signInAs(siti)
      ..consents.add((siti.id, ConsentType.aiChat, true));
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

String boxText(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField).last).controller!.text;

Future<ProviderContainer> open(
  WidgetTester tester,
  Family f,
  String path, {
  String locale = 'en',
  FakeListener? listener,
  FakeSpeaker? speaker,
  Map<String, Object> prefs = const {},
}) async {
  final c = await pumpApp(
    tester,
    backend: f.backend,
    now: tenAm,
    speaker: speaker ?? FakeSpeaker(),
    listener: listener ?? FakeListener(),
    prefs: {'settings.locale': locale, ...prefs},
  );
  await go(tester, c, path);
  return c;
}

/// Saves a story for Siti directly, optionally shared with Aminah.
String addStory(Family f, {bool shared = false}) {
  const id = 'story-1';
  f.backend.stories.add(
    MemoryStory(
      id: id,
      topic: MemoryTopic.festivals,
      title: 'Hari Raya in Kelantan',
      body: 'Mak sewed new baju kurung for us.',
      createdAt: tenAm,
    ),
  );
  f.backend.storyOwners[id] = f.siti.id;
  if (shared) f.backend.storyShares[id] = {f.aminah.id};
  return id;
}

/// Sprint 5.6: Siti has said yes to memory notes, and has some.
void addNotes(Family f, {bool consent = true}) {
  if (consent) {
    f.backend.consents.add((f.siti.id, ConsentType.memoryNotes, true));
  }
  f.backend.addNotes(
    topics: [
      TopicNote(
        id: 1,
        key: 'theme:cooking',
        kind: NoteKind.theme,
        label: 'cooking',
        mentions: 5,
        score: 5,
        lastAt: tenAm,
      ),
      TopicNote(
        id: 2,
        key: 'place:muar',
        kind: NoteKind.place,
        label: 'Muar',
        mentions: 3,
        score: 3,
        lastAt: tenAm,
      ),
      // Said only once: not shown yet.
      TopicNote(
        id: 3,
        key: 'phrase:kain batik',
        kind: NoteKind.phrase,
        label: 'kain batik',
        mentions: 1,
        score: 1,
        lastAt: tenAm,
      ),
    ],
    events: [
      LifeEventNote(
        id: 1,
        type: LifeEventType.marriage,
        year: 1968,
        age: 19,
        quote: 'Saya kahwin di Muar pada tahun 1968.',
        lastAt: tenAm,
      ),
    ],
  );
}

void main() {
  group('Sprint 5.6 fixes', () {
    test('speech: keeps the phone\'s own spelling of the language', () {
      expect(PhoneSpeechListener.pickLocale('ms', ['en-US', 'ms-MY']), 'ms-MY');
      expect(PhoneSpeechListener.pickLocale('en', ['en_MY', 'en_US']), 'en_MY');
      expect(PhoneSpeechListener.pickLocale('ms', []), isNull);
    });

    test(
      'speech: listens anyway when the phone does not list the language',
      () {
        expect(PhoneSpeechListener.listenLocales('ms', null), ['ms_MY', null]);
        expect(PhoneSpeechListener.listenLocales('en', 'en-GB'), [
          'en-GB',
          null,
        ]);
      },
    );

    test('no consent on the server asks her to agree, not "not answering"', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      final text = aiErrorText(l10n, const AiException(AiProblem.noConsent));
      expect(text, contains('agree to the AI notice'));
      expect(text, isNot(contains('not answering')));
    });

    test('notes: shown after two mentions, strongest first; old ones fade', () {
      TopicNote note(int id, double score, int daysAgo) => TopicNote(
        id: id,
        key: 'theme:$id',
        kind: NoteKind.theme,
        label: '$id',
        mentions: 2,
        score: score,
        lastAt: tenAm.subtract(Duration(days: daysAgo)),
      );
      final notes = MemoryNotes(
        topics: [note(1, 4, 60), note(2, 2, 0), note(3, 3, 0)],
        events: const [],
      );
      // 4 points 60 days ago are worth 1 today.
      expect(notes.shownTopics(tenAm).map((t) => t.id), [3, 2, 1]);
      expect(notes.topics.first.scoreAt(tenAm), closeTo(1, 0.01));
    });
  });

  group('memory notes', () {
    testWidgets('off until she turns them on; then empty at first', (
      tester,
    ) async {
      final f = Family();
      await open(tester, f, '/senior/memories');
      expect(find.text('Notes of what you talk about'), findsOneWidget);
      await tapText(tester, 'Turn on memory notes');
      expect(f.backend.consents.last, (
        f.siti.id,
        ConsentType.memoryNotes,
        true,
      ));
      expect(find.textContaining('No notes yet'), findsOneWidget);
      expect(find.text('Turn off memory notes'), findsOneWidget);
    });

    testWidgets('topics said twice and life events, in her words', (
      tester,
    ) async {
      final f = Family();
      addNotes(f);
      await open(tester, f, '/senior/memories');
      expect(find.text('Things you often talk about'), findsOneWidget);
      expect(find.text('Cooking and food'), findsOneWidget);
      expect(find.text('Talked about 5 times'), findsOneWidget);
      expect(find.text('Muar'), findsOneWidget);
      expect(find.text('kain batik'), findsNothing);
      expect(find.text('Life events you mentioned'), findsOneWidget);
      expect(find.text('Getting married'), findsOneWidget);
      expect(find.text('In 1968 · At age 19'), findsOneWidget);
      expect(find.textContaining('Saya kahwin di Muar'), findsOneWidget);
      expect(find.textContaining('not by the AI'), findsOneWidget);
    });

    testWidgets('notes added while she chats appear when she comes back', (
      tester,
    ) async {
      final f = Family();
      final c = await open(tester, f, '/senior/memories');
      await tapText(tester, 'Turn on memory notes');
      expect(find.textContaining('No notes yet'), findsOneWidget);
      await go(tester, c, '/senior/companion');
      // Noted by the server while she talks, with no change event.
      f.backend.eventNotes.add(
        LifeEventNote(
          id: 9,
          type: LifeEventType.work,
          quote: 'Dulu saya kerja di kilang getah.',
          lastAt: tenAm,
        ),
      );
      await go(tester, c, '/senior/memories');
      expect(find.text('Working life'), findsOneWidget);
    });

    testWidgets('Tell this story starts on that subject, no topic list', (
      tester,
    ) async {
      final f = Family();
      addNotes(f);
      final c = await open(tester, f, '/senior/memories');
      await tapOn(tester, find.text('Tell this story').first);
      expect(location(c), '/senior/memories/new');
      expect(find.text('What would you like to remember?'), findsNothing);
      expect(f.backend.memoryRequests.last, 'food|0|');
      expect(f.backend.memoryStarts.last.about, 'Cooking and food');
      expect(find.text('What do you remember about it?'), findsOneWidget);
    });

    testWidgets('Remove asks first, then the note is gone', (tester) async {
      final f = Family();
      addNotes(f);
      await open(tester, f, '/senior/memories');
      await tapOn(tester, find.text('Remove').first);
      expect(find.text('Remove this note?'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(f.backend.topicNotes, hasLength(3));
      await tapOn(tester, find.text('Remove').first);
      await tapOn(tester, find.widgetWithText(FilledButton, 'Remove'));
      expect(f.backend.topicNotes.map((n) => n.id), isNot(contains(1)));
      expect(find.text('Cooking and food'), findsNothing);
    });

    testWidgets('turning notes off asks first and deletes them all', (
      tester,
    ) async {
      final f = Family();
      addNotes(f);
      await open(tester, f, '/senior/memories');
      await tapText(tester, 'Turn off memory notes');
      expect(
        find.textContaining('All your notes will be deleted'),
        findsOneWidget,
      );
      await tapOn(
        tester,
        find.widgetWithText(FilledButton, 'Turn off memory notes'),
      );
      expect(f.backend.topicNotes, isEmpty);
      expect(f.backend.eventNotes, isEmpty);
      expect(find.text('Turn on memory notes'), findsOneWidget);
    });
  });

  group('remembering more', () {
    testWidgets('Skip this question passes on it without a wrong answer', (
      tester,
    ) async {
      final f = Family();
      await open(tester, f, '/senior/memories/new');
      await tapOn(tester, find.byIcon(Icons.celebration_rounded));
      await tapText(tester, 'Skip this question');
      expect(
        f.backend.memoryRequests.last,
        'festivals|1|I would rather skip this question.',
      );
    });

    testWidgets('adds new details to a saved story, which is updated', (
      tester,
    ) async {
      final f = Family();
      final id = addStory(f);
      final c = await open(tester, f, '/senior/memories/$id');
      await tapText(tester, 'Remember more about this');
      expect(location(c), '/senior/memories/new');
      expect(f.backend.memoryStarts.last.story?.id, id);
      expect(find.text('Hari Raya in Kelantan'), findsWidgets);
      await type(tester, 'My sister Ani helped with the ketupat.');
      await tapText(tester, 'Send');
      await tapText(tester, 'Make this into a story');
      expect(find.textContaining('with what you remembered'), findsOneWidget);
      expect(find.text('Keep the story as it was'), findsOneWidget);
      await tapText(tester, 'Update my story');
      expect(location(c), '/senior/memories/$id');
      final story = f.backend.stories.single;
      expect(story.body, contains('Mak sewed new baju kurung'));
      expect(story.body, contains('My sister Ani helped with the ketupat.'));
    });

    testWidgets('keeping the story as it was changes nothing', (tester) async {
      final f = Family();
      final id = addStory(f);
      final c = await open(tester, f, '/senior/memories/$id');
      await tapText(tester, 'Remember more about this');
      await type(tester, 'It rained that year.');
      await tapText(tester, 'Send');
      await tapText(tester, 'Make this into a story');
      await tapText(tester, 'Keep the story as it was');
      expect(location(c), '/senior/memories/$id');
      expect(
        f.backend.stories.single.body,
        'Mak sewed new baju kurung for us.',
      );
    });
  });

  group('talk or type', () {
    testWidgets('spoken words fill the box after typed ones; nothing is sent '
        'until Send', (tester) async {
      final f = Family();
      final mic = FakeListener();
      await open(tester, f, '/senior/companion', listener: mic);

      await type(tester, 'Good morning.');
      await tapText(tester, 'Speak');
      expect(mic.listening, isTrue);
      expect(mic.languages, ['en']);
      expect(find.textContaining('Listening.'), findsOneWidget);
      expect(find.text('Stop listening'), findsOneWidget);

      mic.say('I made kuih');
      await tester.pump();
      mic.say('I made kuih today');
      await tester.pump();
      expect(boxText(tester), 'Good morning. I made kuih today');
      expect(f.backend.aiRequests, isEmpty);

      await tapText(tester, 'Stop listening');
      expect(mic.listening, isFalse);
      expect(find.text('Speak'), findsOneWidget);

      await tapText(tester, 'Send');
      expect(f.backend.aiRequests, [
        'companion|en|Good morning. I made kuih today',
      ]);
    });

    testWidgets('listens in Malay when the app is in Malay', (tester) async {
      final f = Family();
      final mic = FakeListener();
      await open(tester, f, '/senior/companion', listener: mic, locale: 'ms');
      await tapText(tester, 'Bercakap');
      expect(mic.languages, ['ms']);
    });

    for (final (problem, words) in [
      (ListenProblem.noPermission, 'cannot use the microphone'),
      (ListenProblem.unavailable, 'cannot turn speech in this language'),
      (ListenProblem.noSpeech, 'did not hear anything'),
      (ListenProblem.failed, 'did not work this time'),
    ]) {
      testWidgets('explains ${problem.name}; typing still works', (
        tester,
      ) async {
        final f = Family();
        final mic = FakeListener()..problem = problem;
        await open(tester, f, '/senior/companion', listener: mic);
        await tapText(tester, 'Speak');
        expect(find.textContaining(words), findsOneWidget);
        await type(tester, 'Typed instead');
        await tapText(tester, 'Send');
        expect(f.backend.aiRequests, ['companion|en|Typed instead']);
      });
    }

    testWidgets('replies are read aloud by themselves only when chosen in '
        'Settings', (tester) async {
      final f = Family();
      final speaker = FakeSpeaker();
      final c = await open(tester, f, '/settings', speaker: speaker);
      expect(find.text('AI friend replies'), findsOneWidget);
      await tapText(tester, 'Read it aloud too');
      expect(c.read(settingsProvider).readRepliesAloud, isTrue);

      await go(tester, c, '/senior/companion');
      await type(tester, 'Hello');
      await tapText(tester, 'Send');
      expect(speaker.spoken, ['Reply to: Hello']);
    });

    testWidgets('by default replies are only shown', (tester) async {
      final f = Family();
      final speaker = FakeSpeaker();
      await open(tester, f, '/senior/companion', speaker: speaker);
      await type(tester, 'Hello');
      await tapText(tester, 'Send');
      expect(find.text('Reply to: Hello'), findsOneWidget);
      expect(speaker.spoken, isEmpty);
    });
  });

  group('nudges toward family', () {
    testWidgets('offers to call the linked person; Not now closes it', (
      tester,
    ) async {
      final f = Family();
      f.backend.nudgeNext = Nudge(caregiverId: f.aminah.id, name: 'Aminah');
      await open(tester, f, '/senior/companion');
      await type(tester, 'I miss Aminah');
      await tapText(tester, 'Send');
      expect(find.text('Would you like to call Aminah?'), findsOneWidget);
      expect(find.text('Call Aminah'), findsOneWidget);

      await tapText(tester, 'Not now');
      expect(find.text('Would you like to call Aminah?'), findsNothing);

      // Only with the reply that brought it (the server allows one a day).
      await type(tester, 'Thank you');
      await tapText(tester, 'Send');
      expect(find.text('Would you like to call Aminah?'), findsNothing);
    });

    testWidgets('without a phone number it says so instead of a button', (
      tester,
    ) async {
      final f = Family(aminahPhone: null);
      f.backend.nudgeNext = Nudge(caregiverId: f.aminah.id, name: 'Aminah');
      await open(tester, f, '/senior/companion');
      await type(tester, 'I feel lonely');
      await tapText(tester, 'Send');
      expect(find.textContaining('has not added a phone number'), findsOne);
      expect(find.text('Call Aminah'), findsNothing);
    });

    testWidgets('with nobody linked it offers the family code', (tester) async {
      final f = Family(linked: false);
      f.backend.nudgeNext = const Nudge();
      final c = await open(tester, f, '/senior/companion');
      await type(tester, 'Nobody visits me');
      await tapText(tester, 'Send');
      expect(
        find.text('Would you like to stay in touch with your family here?'),
        findsOneWidget,
      );
      await tapText(tester, 'Show my family code');
      expect(location(c), '/senior/family');
    });
  });

  group('memory book', () {
    testWidgets('from the home screen and the AI friend; empty at first', (
      tester,
    ) async {
      final f = Family();
      final c = await open(tester, f, '/senior');
      await tapText(tester, 'My memory book');
      expect(location(c), '/senior/memories');
      expect(find.textContaining('memory book is empty'), findsOneWidget);

      await go(tester, c, '/senior/companion');
      await tapText(tester, 'My memory book');
      expect(location(c), '/senior/memories');
    });

    testWidgets('tell, write, review and save a story; share it with Aminah', (
      tester,
    ) async {
      final f = Family();
      final c = await open(tester, f, '/senior/memories');
      await tapText(tester, 'Tell a new story');
      expect(find.text('What would you like to remember?'), findsOneWidget);
      expect(find.text('Growing up'), findsOneWidget);
      expect(find.text('Something else'), findsOneWidget);

      await tapText(tester, 'Festivals and celebrations');
      expect(find.text('What do you remember about it?'), findsOneWidget);
      expect(f.backend.memoryRequests, ['festivals|0|']);
      // Nothing to make a story from yet.
      expect(find.text('Make this into a story'), findsNothing);

      await type(tester, 'Mak sewed new baju kurung for us.');
      await tapText(tester, 'Send');
      expect(find.text('Who was there with you?'), findsOneWidget);
      expect(
        f.backend.memoryRequests.last,
        'festivals|1|Mak sewed new baju kurung for us.',
      );

      await tapText(tester, 'Make this into a story');
      expect(find.textContaining('change any words'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        'Hari Raya in Kelantan',
      );
      expect(f.backend.stories, isEmpty);

      await tapText(tester, 'Save to my memory book');
      expect(
        f.backend.stories.single.body,
        'Mak sewed new baju kurung for us.',
      );
      expect(location(c), startsWith('/senior/memories/'));
      expect(find.textContaining('Tick who below'), findsOneWidget);
      expect(find.text('Who can read this story'), findsOneWidget);

      await tapText(tester, 'Aminah');
      final id = f.backend.stories.single.id;
      expect(f.backend.storyShares[id], {f.aminah.id});

      await go(tester, c, '/senior/memories');
      expect(find.text('Hari Raya in Kelantan'), findsOneWidget);
      expect(find.text('Shared with Aminah'), findsOneWidget);
    });

    testWidgets('too little told: says to tell more, keeps the conversation', (
      tester,
    ) async {
      final f = Family();
      await open(tester, f, '/senior/memories/new');
      await tapText(tester, 'School days');
      await type(tester, 'ok');
      await tapText(tester, 'Send');
      f.backend.failAiNext = const AiException(AiProblem.tooShort);
      await tapText(tester, 'Make this into a story');
      expect(find.text('Tell a little more first, then try again.'), findsOne);
      expect(find.text('Who was there with you?'), findsOneWidget);
    });

    testWidgets('a failed answer is put back in the box', (tester) async {
      final f = Family();
      await open(tester, f, '/senior/memories/new');
      await tapText(tester, 'My wedding');
      f.backend.failAiNext = const AiException(AiProblem.offline);
      await type(tester, 'We married in 1968');
      await tapText(tester, 'Send');
      expect(boxText(tester), 'We married in 1968');
      expect(find.text('We married in 1968'), findsOneWidget);
    });

    testWidgets('crisis words show the support numbers', (tester) async {
      final f = Family();
      await open(tester, f, '/senior/memories/new');
      await tapText(tester, 'Something else');
      await type(tester, 'Since he died I want to die too');
      await tapText(tester, 'Send');
      expect(find.text('Call Befrienders 03-7627 2929'), findsOneWidget);
      expect(find.textContaining('We let Aminah know'), findsOneWidget);
    });

    testWidgets('leaving mid-story asks first; throwing away saves nothing', (
      tester,
    ) async {
      final f = Family();
      final c = await open(tester, f, '/senior/memories');
      await tapText(tester, 'Tell a new story');
      await tapText(tester, 'Food and recipes');
      await type(tester, 'Mak made rendang');
      await tapText(tester, 'Send');

      await tapText(tester, 'Back');
      expect(find.text('Leave this story?'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(location(c), '/senior/memories/new');

      await tapText(tester, 'Make this into a story');
      await tapText(tester, 'Throw away');
      expect(find.text('Throw this story away?'), findsOneWidget);
      await tapText(tester, 'Throw away');
      expect(location(c), '/senior/memories');
      expect(f.backend.stories, isEmpty);
    });

    testWidgets('change the words, stop sharing, delete', (tester) async {
      final f = Family();
      final id = addStory(f, shared: true);
      f.backend.storyHearts[id] = {f.aminah.id};
      final c = await open(tester, f, '/senior/memories/$id');
      expect(find.text('Aminah sent you a heart for this story.'), findsOne);

      await tapText(tester, 'Change the words');
      await tester.enterText(find.byType(TextField).first, 'Raya at home');
      await tapText(tester, 'Save changes');
      expect(f.backend.stories.single.title, 'Raya at home');

      await tapText(tester, 'Aminah');
      expect(f.backend.storyShares[id], isEmpty);

      await tapText(tester, 'Delete this story');
      expect(find.text('Delete this story?'), findsOneWidget);
      await tapText(tester, 'Delete');
      expect(f.backend.stories, isEmpty);
      expect(location(c), '/senior/memories');
    });

    testWidgets('with nobody linked, the story stays private', (tester) async {
      final f = Family(linked: false);
      final id = addStory(f);
      await open(tester, f, '/senior/memories/$id');
      expect(find.textContaining('only you can read it'), findsOneWidget);
      expect(find.text('Show my family code'), findsOneWidget);
    });
  });

  group('family', () {
    testWidgets('a shared story: banner, read it, send a heart', (
      tester,
    ) async {
      final f = Family();
      final id = addStory(f, shared: true);
      f.backend.signInAs(f.aminah);
      final c = await open(tester, f, '/caregiver');
      expect(
        find.text('Siti binti Abdullah shared a story with you'),
        findsOneWidget,
      );
      await tapText(tester, 'Siti binti Abdullah shared a story with you');
      expect(location(c), '/caregiver/senior/${f.siti.id}/stories/$id');
      expect(find.text('Mak sewed new baju kurung for us.'), findsOneWidget);
      expect(f.backend.seenStories, {'$id|${f.aminah.id}'});

      await tapText(tester, 'Send Siti binti Abdullah a heart');
      expect(f.backend.storyHearts[id], {f.aminah.id});
      expect(
        find.textContaining('You sent Siti binti Abdullah a heart'),
        findsOne,
      );

      await go(tester, c, '/caregiver');
      expect(
        find.text('Siti binti Abdullah shared a story with you'),
        findsNothing,
      );
    });

    testWidgets('stories not shared with them are never shown', (tester) async {
      final f = Family();
      addStory(f);
      f.backend.signInAs(f.aminah);
      await open(tester, f, '/caregiver/senior/${f.siti.id}');
      expect(find.text('Stories Siti binti Abdullah shared'), findsOneWidget);
      expect(find.text('None shared yet'), findsOneWidget);
      await tapText(tester, 'Stories Siti binti Abdullah shared');
      expect(find.textContaining('has not shared any stories'), findsOneWidget);
      expect(find.text('Hari Raya in Kelantan'), findsNothing);
    });
  });

  Future<void> visitAll(
    WidgetTester tester, {
    TextSize? textSize,
    String locale = 'en',
    Size size = const Size(412, 915),
    bool highContrast = false,
    required Future<void> Function(String path) check,
  }) async {
    final f = Family();
    final id = addStory(f, shared: true);
    f.backend.storyHearts[id] = {f.aminah.id};
    f.backend.nudgeNext = Nudge(caregiverId: f.aminah.id, name: 'Aminah');
    addNotes(f);
    final mic = FakeListener();
    final c = await pumpApp(
      tester,
      backend: f.backend,
      now: tenAm,
      size: size,
      textSize: textSize,
      listener: mic,
      prefs: {
        'settings.locale': locale,
        if (highContrast) 'settings.highContrast': true,
      },
    );
    final ms = locale == 'ms';

    await go(tester, c, '/senior/companion');
    await tapText(tester, ms ? 'Bercakap' : 'Speak');
    await check('companion: listening');
    await mic.stop();
    await tester.pumpAndSettle();
    await type(tester, 'I miss Aminah');
    await tapText(tester, ms ? 'Hantar' : 'Send');
    await check('companion: nudge');

    await go(tester, c, '/senior/memories');
    await check('memory book');
    await go(tester, c, '/senior/memories/new');
    await check('topics');
    await tapOn(tester, find.byIcon(Icons.celebration_rounded));
    await type(tester, 'Mak sewed new baju kurung for us.');
    await tapText(tester, ms ? 'Hantar' : 'Send');
    await check('conversation');
    await tapText(tester, ms ? 'Jadikan kisah' : 'Make this into a story');
    await check('review');
    await go(tester, c, '/senior/memories/$id');
    await check('story');
    // Sprint 5.6: a story from a note, and remembering more.
    await go(
      tester,
      c,
      tellStoryRoute(MemoryTopic.food, 'Rendang for Hari Raya'),
    );
    await check('story from a note');
    await go(tester, c, '/senior/memories/new?story=$id');
    await check('remember more');
    await type(tester, 'My sister Ani helped with the ketupat.');
    await tapText(tester, ms ? 'Hantar' : 'Send');
    await tapText(tester, ms ? 'Jadikan kisah' : 'Make this into a story');
    await check('remember more: review');
    await go(tester, c, '/settings');
    await check('settings');

    f.backend.signInAs(f.aminah);
    await go(tester, c, '/caregiver');
    await check('caregiver: story banner');
    await go(tester, c, '/caregiver/senior/${f.siti.id}');
    await check('caregiver: senior page');
    await go(tester, c, '/caregiver/senior/${f.siti.id}/stories');
    await check('caregiver: stories');
    await go(tester, c, '/caregiver/senior/${f.siti.id}/stories/$id');
    await check('caregiver: story');
  }

  for (final locale in ['en', 'ms']) {
    testWidgets(
      'Sprint 5.5 screens do not overflow: 360w, extra large, $locale',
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
    testWidgets('Sprint 5.5 screens meet tap-target, label and contrast '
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
