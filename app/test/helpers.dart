import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:babushka/app.dart';
import 'package:babushka/core/backend/backend.dart';
import 'package:babushka/core/clock.dart';
import 'package:babushka/core/settings/settings_controller.dart';

/// Pumps the full app with in-memory preferences on a phone-sized screen.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  Size size = const Size(412, 915),
  DateTime? now,
  Backend? backend,
  TextSize? textSize,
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
