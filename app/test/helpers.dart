import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:babushka/app.dart';
import 'package:babushka/core/backend/backend.dart';
import 'package:babushka/core/clock.dart';
import 'package:babushka/core/location/location_service.dart';
import 'package:babushka/core/reminders/reminders.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:babushka/core/speech/listener.dart';
import 'package:babushka/core/speech/speaker.dart';

import 'fake_listener.dart';
import 'fake_location.dart';
import 'fake_reminders.dart';
import 'fake_speaker.dart';

/// Pumps the full app with in-memory preferences on a phone-sized screen.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  Size size = const Size(412, 915),
  DateTime? now,
  Backend? backend,
  TextSize? textSize,
  Reminders? reminders,
  LocationService? location,
  Speaker? speaker,
  SpeechListener? listener,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    ...prefs,
    if (textSize != null) 'settings.textSize': textSize.name,
  });
  final instance = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(instance),
      if (now != null) clockProvider.overrideWithValue(() => now),
      if (backend != null) backendProvider.overrideWithValue(backend),
      // Never the real plugin: tests have no phone to ring.
      remindersProvider.overrideWithValue(reminders ?? FakeReminders()),
      // Nor the real GPS.
      locationServiceProvider.overrideWithValue(location ?? FakeLocation()),
      // Nor the phone's voice.
      speakerProvider.overrideWithValue(speaker ?? FakeSpeaker()),
      // Nor the microphone.
      speechListenerProvider.overrideWithValue(listener ?? FakeListener()),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const BabushkaApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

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

/// Fails unless [finder] is inside the visible part of the screen.
void expectOnScreen(WidgetTester tester, Finder finder) {
  final view = tester.view;
  final screen = Offset.zero & (view.physicalSize / view.devicePixelRatio);
  final rect = tester.getRect(finder.first);
  expect(
    screen.contains(rect.topLeft) && screen.contains(rect.bottomLeft),
    isTrue,
    reason: '$rect is not inside $screen',
  );
}

/// Whether the text field found by [finder] has the cursor.
bool hasFocus(WidgetTester tester, Finder finder) => tester
    .widget<EditableText>(
      find.descendant(of: finder.first, matching: find.byType(EditableText)),
    )
    .focusNode
    .hasFocus;
