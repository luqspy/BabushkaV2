import 'package:babushka/core/backend/health_models.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/core/reminders/reminders.dart';
import 'package:babushka/core/routing/router.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:babushka/core/widgets/sos_button.dart';
import 'package:babushka/features/health/health_format.dart';
import 'package:babushka/features/health/health_logic.dart';
import 'package:babushka/features/medicine/medicine_today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';
import 'fake_reminders.dart';
import 'helpers.dart';

/// Thursday 10 December 2026, 9:00 am.
final nineAm = DateTime(2026, 12, 10, 9);

/// Mak Siti (senior) linked to Aminah (caregiver), as in the demo data.
class Family {
  Family({DateTime? now}) : backend = FakeBackend(now: () => now ?? nineAm) {
    siti = backend.addUser(
      role: UserRole.senior,
      name: 'Siti binti Abdullah',
      phone: '+60120000001',
    );
    aminah = backend.addUser(
      role: UserRole.caregiver,
      name: 'Aminah binti Ahmad',
      phone: '+60120000002',
    );
    backend.linkFromElsewhere(siti, aminah);
  }

  final FakeBackend backend;
  late final FakeUser siti;
  late final FakeUser aminah;
}

/// The screen on top, including ones opened with push.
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

Future<void> tapText(WidgetTester tester, String text) async {
  await reveal(tester, find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Scrolls [finder] into view, then taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  // A focused text field scrolls itself back into view; let it go first.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  // Scrolls the list the widget is in (not a screen underneath).
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> holdSos(WidgetTester tester) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byType(SosButton)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 2050));
  await gesture.up();
  await tester.pumpAndSettle();
}

SeniorHealth health({
  List<Medicine> medicines = const [],
  List<DoseLog> doseLogs = const [],
  List<CheckIn> checkIns = const [],
  int dueBy = SeniorHealth.defaultDueBy,
}) => SeniorHealth(
  medicines: medicines,
  doseLogs: doseLogs,
  checkIns: checkIns,
  checkInDueBy: dueBy,
);

Medicine metformin({Set<int> days = everyDay, DateTime? since}) => Medicine(
  id: 'm1',
  seniorId: 's',
  name: 'Metformin',
  dosage: '500 mg',
  times: [
    MedicineTime(
      id: 'am',
      minutes: 8 * 60,
      days: days,
      createdAt: since ?? DateTime(2026),
    ),
    MedicineTime(
      id: 'pm',
      minutes: 20 * 60,
      days: days,
      createdAt: since ?? DateTime(2026),
    ),
  ],
);

void main() {
  group('dose status', () {
    test('upcoming, not taken yet, missed and taken', () {
      final day = DateTime(2026, 12, 10);
      List<DoseState> at(DateTime now, [List<DoseLog> logs = const []]) =>
          dosesOn(
            day,
            health(medicines: [metformin()], doseLogs: logs),
            now,
          ).map((d) => d.state).toList();

      // The 8 am dose can be marked from 6 am to 10 am, no earlier or later.
      expect(at(DateTime(2026, 12, 10, 5, 59)), [
        DoseState.upcoming,
        DoseState.upcoming,
      ]);
      expect(at(DateTime(2026, 12, 10, 6)), [
        DoseState.due,
        DoseState.upcoming,
      ]);
      expect(at(DateTime(2026, 12, 10, 10)), [
        DoseState.due,
        DoseState.upcoming,
      ]);
      expect(at(DateTime(2026, 12, 10, 10, 1)), [
        DoseState.missed,
        DoseState.upcoming,
      ]);
      // 11 am: the 8 pm dose is still hours away, so it can't be marked.
      expect(at(DateTime(2026, 12, 10, 11)), [
        DoseState.missed,
        DoseState.upcoming,
      ]);
      expect(at(DateTime(2026, 12, 10, 18)), [DoseState.missed, DoseState.due]);
      expect(
        at(DateTime(2026, 12, 10, 11, 1), [
          DoseLog(
            timeId: 'am',
            scheduledFor: DateTime(2026, 12, 10, 8),
            loggedAt: DateTime(2026, 12, 10, 8, 5),
          ),
        ]),
        [DoseState.taken, DoseState.upcoming],
      );
    });

    test('two hours either side, or half the gap for close doses', () {
      Medicine med(List<int> minutes) => Medicine(
        id: 'm',
        seniorId: 's',
        name: 'M',
        times: [
          for (final (i, m) in minutes.indexed)
            MedicineTime(id: 't$i', minutes: m),
        ],
      );
      final once = med([8 * 60]);
      expect(doseWindow(once, once.times.single), const Duration(hours: 2));
      final twice = med([8 * 60, 20 * 60]);
      expect(doseWindow(twice, twice.times.first), const Duration(hours: 2));
      final close = med([8 * 60, 11 * 60]);
      expect(
        doseWindow(close, close.times.last),
        const Duration(hours: 1, minutes: 30),
      );
      // 11 pm and 1 am are two hours apart across midnight.
      final night = med([23 * 60, 60]);
      expect(doseWindow(night, night.times.first), const Duration(hours: 1));
    });

    test('only on the chosen days, and not before a time was added', () {
      final thursday = DateTime(2026, 12, 10);
      final mondaysOnly = health(
        medicines: [
          metformin(days: {1}),
        ],
      );
      expect(dosesOn(thursday, mondaysOnly, nineAm), isEmpty);

      // Added at 10 am: today's 8 am dose does not count, 8 pm does.
      final addedLate = health(
        medicines: [metformin(since: DateTime(2026, 12, 10, 10))],
      );
      expect(
        dosesOn(
          thursday,
          addedLate,
          DateTime(2026, 12, 10, 21),
        ).map((d) => d.time.id),
        ['pm'],
      );
    });

    test('a week counts taken out of taken or missed, nothing pending', () {
      final now = DateTime(2026, 12, 10, 9);
      final logs = [
        for (var i = 1; i <= 6; i++)
          DoseLog(
            timeId: 'am',
            scheduledFor: DateTime(2026, 12, 10 - i, 8),
            loggedAt: DateTime(2026, 12, 10 - i, 8),
          ),
      ];
      final week = weekAdherence(
        health(medicines: [metformin()], doseLogs: logs),
        now,
      );
      // 6 mornings taken, 6 evenings missed; today's two are still pending.
      expect(week, (taken: 6, counted: 12));
    });

    test('check-in is waiting, then missed after its time, or done', () {
      final h = health(dueBy: 10 * 60);
      expect(checkInToday(h, nineAm).state, CheckInState.waiting);
      expect(
        checkInToday(h, DateTime(2026, 12, 10, 10)).state,
        CheckInState.missed,
      );
      final done = health(
        checkIns: [CheckIn(date: DateTime(2026, 12, 10), createdAt: nineAm)],
      );
      expect(
        checkInToday(done, DateTime(2026, 12, 10, 23)).state,
        CheckInState.done,
      );
    });
  });

  group("I'm OK today", () {
    testWidgets('one tap tells the family; mood and note are optional', (
      tester,
    ) async {
      final f = Family();
      f.backend.signInAs(f.siti);
      final c = await pumpApp(tester, backend: f.backend, now: nineAm);
      expect(location(c), '/senior');

      await tapText(tester, "I'm OK today");
      expect(location(c), '/senior/check-in');
      expect(find.textContaining('to let Aminah binti Ahmad know'), findsOne);

      await tester.tap(find.widgetWithText(FilledButton, "I'm OK today"));
      await tester.pumpAndSettle();
      expect(find.text('Thank you, Siti binti Abdullah'), findsOneWidget);
      expect(
        find.textContaining('Aminah binti Ahmad can see that you are OK'),
        findsOneWidget,
      );
      expect(f.backend.checkIns[f.siti.id], hasLength(1));

      await tapText(tester, 'Good');
      await tester.enterText(find.byType(TextField), 'Went for a walk');
      await tapText(tester, 'Save');
      expect(find.text('Saved. Aminah binti Ahmad can see it.'), findsOne);
      final saved = f.backend.checkIns[f.siti.id]!.single;
      expect((saved.mood, saved.note), (4, 'Went for a walk'));

      // Home now says it is done.
      await tapText(tester, 'Back to home');
      expect(find.textContaining('Done at'), findsOneWidget);
    });

    testWidgets('the caregiver sees it, the mood and the note', (tester) async {
      final f = Family();
      f.backend.checkIns[f.siti.id] = [
        CheckIn(
          date: DateTime(2026, 12, 10),
          createdAt: DateTime(2026, 12, 10, 8, 30),
          mood: 2,
          note: 'Knee hurts',
        ),
      ];
      f.backend.signInAs(f.aminah);
      final c = await pumpApp(tester, backend: f.backend, now: nineAm);
      expect(find.textContaining('Checked in at'), findsOneWidget);

      await go(tester, c, '/caregiver/senior/${f.siti.id}');
      // The summary says it; the section opens on its own page.
      expect(find.textContaining('Checked in at'), findsOneWidget);
      await tapText(tester, 'Daily check-in');
      expect(location(c), '/caregiver/senior/${f.siti.id}/checkin');
      expect(find.text('Feeling: Not so good'), findsOneWidget);
      expect(find.text('Note: Knee hurts'), findsOneWidget);
    });

    testWidgets('after the check-in time the caregiver sees it was missed', (
      tester,
    ) async {
      final noon = DateTime(2026, 12, 10, 12);
      final f = Family(now: noon);
      f.backend.signInAs(f.aminah);
      final c = await pumpApp(tester, backend: f.backend, now: noon);
      expect(find.textContaining("Missed today's check-in"), findsOneWidget);

      await go(tester, c, '/caregiver/senior/${f.siti.id}');
      expect(find.textContaining("Missed today's check-in"), findsOneWidget);
      await go(tester, c, '/caregiver/senior/${f.siti.id}/checkin');
      expect(
        find.textContaining('worth giving Siti binti Abdullah a call'),
        findsOne,
      );
    });
  });

  group('medicines', () {
    testWidgets('I took it, then Undo for 5 seconds', (tester) async {
      final f = Family();
      f.backend.addMedicine(
        f.siti,
        'Metformin',
        dosage: '500 mg',
        colour: PillColour.white,
        instructions: 'Take with food',
        times: [8 * 60, 20 * 60],
      );
      f.backend.signInAs(f.siti);
      final c = await pumpApp(tester, backend: f.backend, now: nineAm);
      await go(tester, c, '/senior/medicine');

      expect(find.text('Metformin 500 mg'), findsNWidgets(2));
      expect(find.text('White pill. Take with food'), findsNWidgets(2));
      expect(find.text('Not taken yet'), findsOneWidget);
      expect(find.text('Not yet time'), findsOneWidget);
      // Only the 8 am dose has a button; the 8 pm one says when it opens.
      expect(find.text('I took it'), findsOneWidget);
      expect(find.text('You can mark it until 10:00 AM'), findsOneWidget);
      expect(find.text('You can mark it from 6:00 PM'), findsOneWidget);

      await tapOn(tester, find.text('I took it').first);
      expect(find.textContaining('Taken at'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      expect(f.backend.doseLogs[f.siti.id], hasLength(1));

      await tapOn(tester, find.text('Undo'));
      expect(find.text('Not taken yet'), findsOneWidget);
      expect(f.backend.doseLogs[f.siti.id], isEmpty);

      await tapOn(tester, find.text('I took it').first);
      await tester.pump(MedicineTodayScreen.undoWindow);
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      expect(find.textContaining('Taken at'), findsOneWidget);
    });

    testWidgets('a dose more than two hours late is missed, with no button', (
      tester,
    ) async {
      final f = Family(now: DateTime(2026, 12, 10, 14));
      f.backend.addMedicine(f.siti, 'Metformin', times: [8 * 60, 20 * 60]);
      f.backend.signInAs(f.siti);
      final c = await pumpApp(
        tester,
        backend: f.backend,
        now: DateTime(2026, 12, 10, 14),
      );
      await go(tester, c, '/senior/medicine');

      expect(find.text('Missed'), findsOneWidget);
      expect(
        find.text('Too late to mark it. The time ended at 10:00 AM'),
        findsOneWidget,
      );
      expect(find.text('You can mark it from 6:00 PM'), findsOneWidget);
      expect(find.text('I took it'), findsNothing);
    });

    testWidgets('a late-evening dose can still be marked after midnight', (
      tester,
    ) async {
      final f = Family(now: DateTime(2026, 12, 11, 0, 15));
      f.backend.addMedicine(f.siti, 'Amlodipine', times: [23 * 60 + 30]);
      f.backend.signInAs(f.siti);
      final c = await pumpApp(
        tester,
        backend: f.backend,
        now: DateTime(2026, 12, 11, 0, 15),
      );
      await go(tester, c, '/senior/medicine');

      // Yesterday's 11:30 pm dose (open until 1:30 am) and tonight's.
      expect(find.text('You can mark it until 1:30 AM'), findsOneWidget);
      await tapOn(tester, find.text('I took it'));
      expect(
        f.backend.doseLogs[f.siti.id]!.single.scheduledFor,
        DateTime(2026, 12, 10, 23, 30),
      );
    });

    testWidgets('adding a medicine checks the name and sets its reminder', (
      tester,
    ) async {
      final f = Family();
      final reminders = FakeReminders(permission: true);
      f.backend.signInAs(f.siti);
      final c = await pumpApp(
        tester,
        backend: f.backend,
        now: nineAm,
        reminders: reminders,
      );
      await go(tester, c, '/senior/medicine');
      expect(find.text('No medicines yet'), findsOneWidget);

      await tapText(tester, 'Add a medicine');
      expect(location(c), '/senior/medicine/add');
      // The button at the bottom of the form.
      await tapOn(tester, find.widgetWithText(FilledButton, 'Add a medicine'));
      expect(find.text("Please write the medicine's name."), findsWidgets);
      // The page scrolls back to the name and puts the cursor in it.
      final nameField = find.widgetWithText(TextField, 'Medicine name');
      expectOnScreen(tester, nameField);
      expect(hasFocus(tester, nameField), isTrue);

      await tester.enterText(
        find.widgetWithText(TextField, 'Medicine name'),
        'Amlodipine',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'How much (you can skip this)'),
        '5 mg',
      );
      // One question with picture tiles; "None of these" is chosen at first.
      expect(find.text('Which looks most like your pill?'), findsOneWidget);
      expect(find.text('None of these'), findsOneWidget);
      await tapOn(tester, find.text('Pink round pill'));
      expect(find.text('Chosen'), findsOneWidget);
      await tapOn(tester, find.widgetWithText(FilledButton, 'Add a medicine'));

      expect(location(c), '/senior/medicine');
      final added = f.backend.medicines.single;
      expect(
        (added.name, added.dosage, added.colour, added.look),
        ('Amlodipine', '5 mg', PillColour.pink, PillLook.pinkRound),
      );
      expect(added.times.single.minutes, 8 * 60);
      expect(reminders.scheduled.single.title, 'Amlodipine 5 mg');
      expect(reminders.scheduled.single.body, 'Pink round pill');
    });

    testWidgets('the pill picture is shown with its name, to both', (
      tester,
    ) async {
      final f = Family();
      f.backend.addMedicine(
        f.siti,
        'Metformin',
        look: PillLook.whiteLong,
        instructions: 'Take with food',
      );
      f.backend.signInAs(f.siti);
      var c = await pumpApp(tester, backend: f.backend, now: nineAm);
      await go(tester, c, '/senior/medicine');
      bool picture(Widget w) =>
          w is PillPicture && w.look == PillLook.whiteLong;
      expect(find.byWidgetPredicate(picture), findsOneWidget);
      expect(find.text('White long pill. Take with food'), findsOneWidget);

      f.backend.signInAs(f.aminah);
      c = await pumpApp(tester, backend: f.backend, now: nineAm);
      await go(tester, c, '/caregiver/senior/${f.siti.id}/medicine');
      await reveal(tester, find.byWidgetPredicate(picture));
      expect(find.byWidgetPredicate(picture), findsOneWidget);
    });

    testWidgets('stopping a medicine asks first and keeps no reminder', (
      tester,
    ) async {
      final f = Family();
      final m = f.backend.addMedicine(f.siti, 'Metformin');
      final reminders = FakeReminders(permission: true);
      f.backend.signInAs(f.siti);
      final c = await pumpApp(
        tester,
        backend: f.backend,
        now: nineAm,
        reminders: reminders,
      );
      expect(reminders.scheduled, hasLength(1));

      await go(tester, c, '/senior/medicine/${m.id}');
      await tapText(tester, 'Stop this medicine');
      expect(find.text('Stop Metformin?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Stop this medicine'));
      await tester.pumpAndSettle();

      expect(f.backend.medicines.single.isActive, isFalse);
      expect(reminders.scheduled, isEmpty);
    });

    testWidgets('the caregiver sees adherence in words and can add one', (
      tester,
    ) async {
      final f = Family();
      final m = f.backend.addMedicine(f.siti, 'Metformin', dosage: '500 mg');
      f.backend.doseLogs[f.siti.id] = [
        for (var i = 1; i <= 5; i++)
          DoseLog(
            timeId: m.times.single.id,
            scheduledFor: DateTime(2026, 12, 10 - i, 8),
            loggedAt: DateTime(2026, 12, 10 - i, 8, 10),
          ),
      ];
      f.backend.signInAs(f.aminah);
      final c = await pumpApp(tester, backend: f.backend, now: nineAm);
      await go(tester, c, '/caregiver/senior/${f.siti.id}');
      // The summary card says it in words, then opens the medicines page.
      await reveal(tester, find.textContaining('doses taken'));
      expect(
        find.text('5 of 6 doses taken in the last 7 days'),
        findsOneWidget,
      );
      await tapText(tester, 'Medicines');
      expect(location(c), '/caregiver/senior/${f.siti.id}/medicine');
      expect(
        find.text('5 of 6 doses taken in the last 7 days'),
        findsOneWidget,
      );
      expect(find.text('Not taken yet'), findsOneWidget);

      await tapText(tester, 'Add or change medicines');
      expect(find.text("Siti binti Abdullah's medicines"), findsOneWidget);
      await tapText(tester, 'Add a medicine');
      await tester.enterText(
        find.widgetWithText(TextField, 'Medicine name'),
        'Vitamin D',
      );
      await tapOn(tester, find.widgetWithText(FilledButton, 'Add a medicine'));
      expect(
        f.backend.medicines.map((m) => m.name),
        containsAll(['Metformin', 'Vitamin D']),
      );
    });

    testWidgets('without health access the caregiver is told, not shown', (
      tester,
    ) async {
      final f = Family();
      f.backend.addMedicine(f.siti, 'Metformin');
      f.backend.links[0] = f.backend.links[0].copyWith(
        canViewHealth: false,
        canReceiveAlerts: false,
      );
      f.backend.signInAs(f.aminah);
      final c = await pumpApp(tester, backend: f.backend, now: nineAm);
      await go(tester, c, '/caregiver/senior/${f.siti.id}');
      // Check-in, medicines and location (not shared in this family).
      expect(find.text('Not shared with you'), findsNWidgets(3));
      expect(find.text('Metformin'), findsNothing);
      await go(tester, c, '/caregiver/senior/${f.siti.id}/medicine');
      expect(
        find.textContaining('has not shared health with you'),
        findsOneWidget,
      );
      expect(find.text('Metformin'), findsNothing);
      await go(tester, c, '/caregiver/senior/${f.siti.id}/checkin');
      expect(find.textContaining('has not turned on alerts'), findsOneWidget);
    });
  });

  group('reminders', () {
    testWidgets('asks for permission after explaining why', (tester) async {
      final f = Family();
      f.backend.addMedicine(f.siti, 'Metformin', dosage: '500 mg');
      final reminders = FakeReminders();
      f.backend.signInAs(f.siti);
      final c = await pumpApp(
        tester,
        backend: f.backend,
        now: nineAm,
        reminders: reminders,
      );
      await go(tester, c, '/senior/medicine');
      expect(find.text('Reminders are off'), findsOneWidget);

      await tapText(tester, 'Turn on reminders');
      expect(location(c), '/senior/reminders');
      expect(find.textContaining('Tap Allow'), findsOneWidget);
      await tapText(tester, 'Turn on reminders');
      expect(find.text('Reminders are on'), findsOneWidget);
      expect(find.text('Metformin 500 mg'), findsOneWidget);

      await tapText(tester, 'Send a test reminder');
      expect(reminders.shown.single.title, 'This is a test reminder');
    });

    testWidgets('a refused permission says where to turn it on', (
      tester,
    ) async {
      final f = Family();
      final reminders = FakeReminders()..grantOnRequest = false;
      f.backend.signInAs(f.siti);
      final c = await pumpApp(tester, backend: f.backend, reminders: reminders);
      await go(tester, c, '/senior/reminders');
      await tapText(tester, 'Turn on reminders');
      expect(find.textContaining("phone's Settings"), findsOneWidget);
    });

    testWidgets('the web version says reminders ring on the phone', (
      tester,
    ) async {
      final f = Family();
      f.backend.signInAs(f.siti);
      final c = await pumpApp(
        tester,
        backend: f.backend,
        reminders: FakeReminders(isSupported: false),
      );
      await go(tester, c, '/senior/reminders');
      expect(find.text('Reminders ring on the phone app'), findsOneWidget);
      expect(find.text('Turn on reminders'), findsNothing);
    });

    testWidgets('"Taken" on a reminder records the dose', (tester) async {
      final f = Family();
      final m = f.backend.addMedicine(f.siti, 'Metformin');
      final reminders = FakeReminders(permission: true);
      f.backend.signInAs(f.siti);
      final c = await pumpApp(
        tester,
        backend: f.backend,
        now: nineAm,
        reminders: reminders,
      );
      reminders.tap(
        ReminderTap(
          action: ReminderAction.taken,
          payload: {
            'kind': 'dose',
            'timeId': m.times.single.id,
            'minutes': 8 * 60,
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(location(c), '/senior/medicine');
      expect(
        f.backend.doseLogs[f.siti.id]!.single.scheduledFor,
        DateTime(2026, 12, 10, 8),
      );
      expect(find.textContaining('Taken at'), findsOneWidget);

      reminders.tap(
        const ReminderTap(
          action: ReminderAction.snooze,
          payload: {'kind': 'dose', 'minutes': 480},
        ),
      );
      await tester.pumpAndSettle();
      expect(reminders.snoozed, hasLength(1));
    });

    testWidgets('"Taken" on a reminder hours late records nothing', (
      tester,
    ) async {
      final f = Family(now: DateTime(2026, 12, 10, 14));
      final m = f.backend.addMedicine(f.siti, 'Metformin');
      final reminders = FakeReminders(permission: true);
      f.backend.signInAs(f.siti);
      final c = await pumpApp(
        tester,
        backend: f.backend,
        now: DateTime(2026, 12, 10, 14),
        reminders: reminders,
      );
      reminders.tap(
        ReminderTap(
          action: ReminderAction.taken,
          payload: {
            'kind': 'dose',
            'timeId': m.times.single.id,
            'minutes': 8 * 60,
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(location(c), '/senior/medicine');
      expect(f.backend.doseLogs[f.siti.id] ?? const [], isEmpty);
      expect(find.text('Missed'), findsOneWidget);
    });
  });

  group('SOS', () {
    testWidgets('a mistaken press can be cancelled: no one is alerted', (
      tester,
    ) async {
      final f = Family();
      f.backend.signInAs(f.siti);
      final c = await pumpApp(tester, backend: f.backend, now: nineAm);
      await holdSos(tester);
      expect(location(c), '/senior/sos');
      expect(find.text('Alerting Aminah binti Ahmad in 10…'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Alerting Aminah binti Ahmad in 7…'), findsOneWidget);
      await tester.tap(find.text("Cancel, I'm OK"));
      await tester.pumpAndSettle();
      expect(location(c), '/senior');
      expect(f.backend.sosEvents, isEmpty);
    });

    testWidgets('after 10 seconds family is alerted; ends when safe', (
      tester,
    ) async {
      final f = Family();
      f.backend.signInAs(f.siti);
      await pumpApp(tester, backend: f.backend, now: nineAm);
      await holdSos(tester);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      expect(f.backend.sosEvents.single.isOpen, isTrue);
      expect(find.text('Aminah binti Ahmad has been alerted'), findsOneWidget);
      expect(find.text('Call Aminah binti Ahmad'), findsOneWidget);
      expect(find.text('Call 999 (emergency)'), findsOneWidget);

      await tapText(tester, "I'm safe now");
      expect(find.text('Are you safe now?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, "I'm safe now"));
      await tester.pumpAndSettle();
      expect(find.text('Glad you are safe'), findsOneWidget);
      expect(f.backend.sosEvents.single.status, SosStatus.resolved);
    });

    testWidgets('an SOS left open is shown on home and reopened, not resent', (
      tester,
    ) async {
      final f = Family();
      f.backend.signInAs(f.siti);
      await f.backend.raiseSos();
      final c = await pumpApp(tester, backend: f.backend, now: nineAm);
      expect(find.text('Your SOS is on'), findsOneWidget);

      await tapText(tester, 'Your SOS is on');
      expect(location(c), '/senior/sos');
      expect(find.text('Aminah binti Ahmad has been alerted'), findsOne);
      expect(f.backend.sosEvents, hasLength(1));
    });

    testWidgets('the caregiver gets a banner and an alert, and can close it', (
      tester,
    ) async {
      final f = Family();
      final reminders = FakeReminders(permission: true);
      f.backend.signInAs(f.aminah);
      final c = await pumpApp(
        tester,
        backend: f.backend,
        now: nineAm,
        reminders: reminders,
      );
      expect(find.textContaining('pressed SOS'), findsNothing);

      // Mak Siti presses SOS on her phone.
      f.backend.fromElsewhere(() {
        f.backend.sosEvents.add(
          SosEvent(id: 'sos-x', seniorId: f.siti.id, createdAt: nineAm),
        );
      });
      await tester.pumpAndSettle();
      expect(find.text('Siti binti Abdullah pressed SOS'), findsOneWidget);
      expect(reminders.shown.single.urgent, isTrue);

      await tapText(tester, 'Siti binti Abdullah pressed SOS');
      expect(location(c), '/caregiver/senior/${f.siti.id}');
      await tapText(tester, 'Mark as dealt with');
      expect(find.text('Has Siti binti Abdullah been helped?'), findsOne);
      await tester.tap(find.widgetWithText(FilledButton, 'Mark as dealt with'));
      await tester.pumpAndSettle();
      expect(f.backend.sosEvents.single.status, SosStatus.resolved);
      expect(find.text('Siti binti Abdullah pressed SOS'), findsNothing);
    });
  });

  group('caregiver sets the check-in time', () {
    testWidgets('shows the current time and saves a new one', (tester) async {
      final f = Family();
      f.backend.signInAs(f.aminah);
      final c = await pumpApp(tester, backend: f.backend, now: nineAm);
      await go(tester, c, '/caregiver/senior/${f.siti.id}/checkin');
      expect(find.textContaining('Expected each day by 11:00'), findsOne);

      await tapText(tester, 'Change check-in time');
      // Switch the picker to typing, then type 10:00 AM.
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '10');
      await tester.enterText(find.byType(TextField).at(1), '00');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(f.backend.dueBy[f.siti.id], 10 * 60);
      expect(find.textContaining('Expected each day by 10:00'), findsOne);
    });
  });

  // Every Sprint 2 screen at the largest text, small phone, both languages,
  // then Flutter's accessibility checks.
  Future<void> visitAll(
    WidgetTester tester, {
    required Future<void> Function(String path) check,
    TextSize? textSize,
    String locale = 'en',
    bool highContrast = false,
    Size size = const Size(412, 915),
  }) async {
    final f = Family();
    final m = f.backend.addMedicine(
      f.siti,
      'Metformin',
      dosage: '500 mg',
      colour: PillColour.white,
      instructions: 'Take with food',
      times: [8 * 60, 20 * 60],
    );
    f.backend.checkIns[f.siti.id] = [
      CheckIn(date: DateTime(2026, 12, 10), createdAt: nineAm, mood: 4),
    ];
    final c = await pumpApp(
      tester,
      backend: f.backend,
      now: nineAm,
      size: size,
      textSize: textSize,
      prefs: {'settings.locale': locale, 'settings.highContrast': highContrast},
    );
    f.backend.signInAs(f.siti);
    await tester.pumpAndSettle();
    for (final path in [
      '/senior',
      '/senior/check-in',
      '/senior/medicine',
      '/senior/medicine/list',
      '/senior/medicine/add',
      '/senior/medicine/${m.id}',
      '/senior/reminders',
    ]) {
      await go(tester, c, path);
      await check(path);
    }
    // SOS: the countdown, then the open SOS.
    await go(tester, c, '/senior/sos');
    await check('/senior/sos countdown');
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    await check('/senior/sos active');

    f.backend.signInAs(f.aminah);
    await tester.pumpAndSettle();
    for (final path in [
      '/caregiver',
      '/caregiver/senior/${f.siti.id}',
      '/caregiver/senior/${f.siti.id}/checkin',
      '/caregiver/senior/${f.siti.id}/medicine',
      '/caregiver/senior/${f.siti.id}/sharing',
      '/caregiver/senior/${f.siti.id}/medicines',
    ]) {
      await go(tester, c, path);
      await check(path);
    }
  }

  for (final locale in ['en', 'ms']) {
    testWidgets(
      'Sprint 2 screens do not overflow: 360w, extra large, $locale',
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
    testWidgets('Sprint 2 screens meet tap-target, label and contrast '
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
