import 'package:babushka/core/backend/location_models.dart';
import 'package:babushka/core/backend/models.dart';
import 'package:babushka/core/location/location_service.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/core/routing/router.dart';
import 'package:babushka/core/settings/settings_controller.dart';
import 'package:babushka/features/location/location_format.dart';
import 'package:babushka/features/location/location_logic.dart';
import 'package:babushka/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';
import 'fake_location.dart';
import 'fake_reminders.dart';
import 'helpers.dart';

/// Thursday 10 December 2026, 9:00 am.
final nineAm = DateTime(2026, 12, 10, 9);

/// Mak Siti's home in the demo data.
const home = GeoPoint(5.3560, 100.3010);

/// [metres] north of home.
GeoPoint north(double metres) =>
    GeoPoint(home.latitude + metres / 111195.0, home.longitude);

/// Mak Siti (senior) linked to Aminah (caregiver), as in the demo data.
class Family {
  Family({bool sharing = false}) : backend = FakeBackend(now: () => nineAm) {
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
    if (sharing) share(true);
  }

  final FakeBackend backend;
  late final FakeUser siti;
  late final FakeUser aminah;

  /// Mak Siti turns Location on (or off) for Aminah.
  void share(bool on) {
    backend.links[0] = backend.links[0].copyWith(canViewLocation: on);
  }

  bool get sharing => backend.links[0].canViewLocation;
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

/// Scrolls [finder] into view, then taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  // The page is a lazy list: scroll until the widget has been built.
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// [label]'s button in the open dialog.
Finder inDialog(String label) =>
    find.descendant(of: find.byType(AlertDialog), matching: button(label));

/// The button labelled [label] (any kind, including ones with an icon).
Finder button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

Future<void> tapText(WidgetTester tester, String text) =>
    tapOn(tester, find.text(text));

Future<ProviderContainer> signedIn(
  WidgetTester tester,
  Family f,
  FakeUser who, {
  FakeLocation? gps,
  FakeReminders? reminders,
  Size size = const Size(412, 915),
  TextSize? textSize,
  Map<String, Object> prefs = const {},
}) async {
  f.backend.signInAs(who);
  return pumpApp(
    tester,
    backend: f.backend,
    now: nineAm,
    location: gps,
    reminders: reminders,
    size: size,
    textSize: textSize,
    prefs: prefs,
  );
}

void main() {
  group('location logic', () {
    test('distance: one degree of latitude is about 111.2 km', () {
      expect(
        distanceM(const GeoPoint(5, 100), const GeoPoint(6, 100)),
        closeTo(111195, 1),
      );
      expect(distanceM(home, north(500)), closeTo(500, 0.5));
    });

    testWidgets('distances read naturally', (tester) async {
      late AppLocalizations l10n;
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('en'),
          delegates: AppLocalizations.localizationsDelegates,
          child: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(
        [
          for (final m in [45.0, 234.0, 1000.0, 1240.0, 15600.0])
            distanceText(l10n, m),
        ],
        ['45 m', '230 m', '1 km', '1.2 km', '16 km'],
      );
      expect(radiusText(l10n, 1000), 'Large (1 km)');
    });

    SafeZone zone(String id, int radius) => SafeZone(
      id: id,
      seniorId: 's',
      name: id,
      center: home,
      radiusM: radius,
    );

    // A 300 m square around a point 1.6 km north-east of home.
    const parkMiddle = GeoPoint(5.37, 100.31);
    GeoPoint offset(double north, double east) => GeoPoint(
      parkMiddle.latitude + north / 110540,
      parkMiddle.longitude + east / 110831,
    );
    final park = [
      offset(-150, -150),
      offset(-150, 150),
      offset(150, 150),
      offset(150, -150),
    ];

    test('a drawn shape: usable, or why not (same rules as the database)', () {
      expect(boundaryProblem(park), isNull);
      expect(boundaryProblem(park.take(2).toList()), BoundaryProblem.corners);
      expect(
        boundaryProblem([park[0], park[1], park[3], park[2]]),
        BoundaryProblem.crossing,
      );
      expect(
        boundaryProblem([
          offset(0, -150),
          offset(0, 150),
          offset(10, 150),
          offset(10, -150),
        ]),
        BoundaryProblem.narrow,
      );
      expect(
        boundaryProblem([offset(0, 0), offset(0, 12000), offset(9000, 6000)]),
        BoundaryProblem.large,
      );
      final shape = boundaryShape(park);
      expect(distanceM(shape.center, parkMiddle), lessThan(1));
      expect(shape.radiusM, inInclusiveRange(210, 215));
    });

    test('inside a drawn shape, or how far from its nearest side', () {
      expect(boundaryPosition(park, parkMiddle).inside, isTrue);
      final outside = boundaryPosition(park, offset(160, 0));
      expect(outside.inside, isFalse);
      expect(outside.edgeM, closeTo(10, 1));
      // An L-shaped place: the inner corner of the L is outside it.
      final ell = [
        offset(-150, -150),
        offset(-150, 150),
        offset(0, 150),
        offset(0, 0),
        offset(150, 0),
        offset(150, -150),
      ];
      expect(boundaryProblem(ell), isNull);
      expect(boundaryPosition(ell, offset(100, 100)).inside, isFalse);
      expect(boundaryPosition(ell, offset(-100, 100)).inside, isTrue);
    });

    test('in two overlapping zones, the smaller one is where they are', () {
      final loc = SeniorLocation(
        zones: [zone('Taman', 1000), zone('Home', 100)],
        inside: const {'Taman': true, 'Home': true},
      );
      expect(zoneNow(loc)?.name, 'Home');
    });

    test('the away alert lasts until they arrive somewhere', () {
      ZoneEvent e(int id, bool entered) => ZoneEvent(
        id: id,
        zoneId: 'Home',
        entered: entered,
        occurredAt: nineAm,
      );
      final zones = [zone('Home', 200)];
      expect(
        awayFrom(SeniorLocation(zones: zones, events: [e(1, false)]))?.id,
        1,
      );
      expect(
        awayFrom(
          SeniorLocation(zones: zones, events: [e(2, true), e(1, false)]),
        ),
        isNull,
      );
      // A removed zone no longer raises the alert.
      expect(awayFrom(SeniorLocation(events: [e(1, false)])), isNull);
    });
  });

  group('senior: sharing my location', () {
    testWidgets('off by default: nothing is sent and home says so', (
      tester,
    ) async {
      final f = Family();
      final gps = FakeLocation(accessNow: LocationAccess.allowed, here: null);
      final c = await signedIn(tester, f, f.siti, gps: gps);
      expect(find.text('Only you can see where you are'), findsOneWidget);
      expect(gps.watching, 0);

      await tapText(tester, 'My location');
      expect(location(c), '/senior/location');
      expect(find.textContaining('Your family cannot see'), findsOneWidget);
      expect(find.text('Stop sharing with everyone'), findsNothing);
      await tapText(tester, 'Choose who can see it');
      expect(location(c), '/senior/family');
      expect(f.backend.reported, isEmpty);
    });

    testWidgets('asks the phone only after explaining, then sends', (
      tester,
    ) async {
      final f = Family(sharing: true);
      final gps = FakeLocation(here: LocationFix(home, accuracyM: 12));
      await signedIn(tester, f, f.siti, gps: gps);
      // Shared with Aminah, but the phone has not allowed it: nothing sent.
      expect(
        find.text('Aminah binti Ahmad can see where you are'),
        findsOneWidget,
      );
      expect(gps.prompts, 0);
      expect(f.backend.reported, isEmpty);

      await tapText(tester, 'My location');
      expect(find.text('Your phone is not sharing yet'), findsOneWidget);
      expect(find.textContaining('Babushka uses it only'), findsOneWidget);
      await tapText(tester, 'Allow location');
      expect(gps.prompts, 1);
      expect(f.backend.consents.last, (
        f.siti.id,
        ConsentType.locationSharing,
        true,
      ));
      expect(gps.watching, 1);
      expect(f.backend.reported.single.point, home);
      expect(find.text('Sharing is on. Last sent just now.'), findsOneWidget);
      expect(f.backend.pings.single.batteryPct, 64);
    });

    testWidgets('sends when they move about 50 m, not for every wobble', (
      tester,
    ) async {
      final f = Family(sharing: true);
      final gps = FakeLocation(
        accessNow: LocationAccess.allowed,
        here: LocationFix(home),
      );
      await signedIn(tester, f, f.siti, gps: gps);
      expect(f.backend.reported, hasLength(1));

      gps.moveTo(north(20));
      await tester.pumpAndSettle();
      expect(f.backend.reported, hasLength(1));

      gps.moveTo(north(400));
      await tester.pumpAndSettle();
      expect(f.backend.reported, hasLength(2));
    });

    testWidgets('stop sharing with everyone asks first, then stops', (
      tester,
    ) async {
      final f = Family(sharing: true);
      final gps = FakeLocation(
        accessNow: LocationAccess.allowed,
        here: LocationFix(home),
      );
      final c = await signedIn(tester, f, f.siti, gps: gps);
      await go(tester, c, '/senior/location');

      await tapText(tester, 'Stop sharing with everyone');
      expect(find.text('Stop sharing your location?'), findsOneWidget);
      await tester.tap(inDialog('Stop sharing with everyone'));
      await tester.pumpAndSettle();

      expect(f.sharing, isFalse);
      expect(f.backend.consents.last, (
        f.siti.id,
        ConsentType.locationSharing,
        false,
      ));
      expect(find.text('Only you can see where you are'), findsOneWidget);
      final sent = f.backend.reported.length;
      gps.moveTo(north(2000));
      await tester.pumpAndSettle();
      expect(f.backend.reported, hasLength(sent));
    });

    testWidgets('location refused for good: says where to turn it on', (
      tester,
    ) async {
      final f = Family(sharing: true);
      final gps = FakeLocation(accessNow: LocationAccess.blocked);
      final c = await signedIn(tester, f, f.siti, gps: gps);
      await go(tester, c, '/senior/location');
      expect(find.textContaining("in your phone's settings"), findsOneWidget);
      await tapText(tester, 'Open phone settings');
      expect(gps.settingsOpened, [LocationAccess.blocked]);
    });

    testWidgets('turning Location on for someone points to the phone setting', (
      tester,
    ) async {
      final f = Family();
      final c = await signedIn(tester, f, f.siti);
      await go(tester, c, '/senior/family/${f.aminah.id}');
      await tapOn(tester, find.widgetWithText(SwitchListTile, 'Location'));
      expect(f.sharing, isTrue);
      expect(find.text('Your phone is not sharing yet'), findsOneWidget);
      await tapOn(tester, button('Allow location'));
      expect(location(c), '/senior/location');
    });

    testWidgets('lists the safe places the family is told about', (
      tester,
    ) async {
      final f = Family(sharing: true);
      f.backend.addZone(f.siti, 'Home', home, radiusM: 300);
      final c = await signedIn(tester, f, f.siti);
      await go(tester, c, '/senior/location');
      expect(find.text('Home · Medium (300 m)'), findsOneWidget);
    });
  });

  group('caregiver: where they are', () {
    testWidgets('without location access the caregiver is told, not shown', (
      tester,
    ) async {
      final f = Family();
      final c = await signedIn(tester, f, f.aminah);
      await go(tester, c, '/caregiver/senior/${f.siti.id}');
      expect(find.text('Not shared with you'), findsOneWidget);
      await tapText(tester, 'Location');
      expect(
        find.text(
          'Siti binti Abdullah does not share their location with you.',
        ),
        findsOneWidget,
      );
      expect(find.text('Get directions'), findsNothing);
    });

    testWidgets('at home, last seen and battery, in words', (tester) async {
      final f = Family(sharing: true);
      f.backend.addZone(f.siti, 'Home', home);
      f.backend.pingFrom(f.siti, north(10), accuracyM: 15, battery: 64);
      final c = await signedIn(tester, f, f.aminah);
      await go(tester, c, '/caregiver/senior/${f.siti.id}');
      expect(find.text('At Home'), findsOneWidget);
      // The Location card opens the map page, with the details.
      await tapText(tester, 'Location');
      expect(location(c), '/caregiver/senior/${f.siti.id}/map');
      expect(find.text('Last seen just now. Battery 64%.'), findsOneWidget);
      expect(find.text('Home'), findsWidgets);
    });

    testWidgets('leaving home alerts the caregiver until she is back', (
      tester,
    ) async {
      final f = Family(sharing: true);
      f.backend.addZone(f.siti, 'Home', home);
      f.backend.pingFrom(f.siti, home);
      final reminders = FakeReminders();
      await signedIn(tester, f, f.aminah, reminders: reminders);
      expect(
        find.text('Siti binti Abdullah left Home today at 9:00 AM'),
        findsNothing,
      );

      f.backend.pingFrom(f.siti, north(1500));
      await tester.pumpAndSettle();
      const left = 'Siti binti Abdullah left Home today at 9:00 AM';
      // The banner and the senior's card both say so; the phone rings.
      expect(find.text(left), findsNWidgets(2));
      expect(reminders.shown.single.title, left);
      expect(find.text('Call Aminah binti Ahmad'), findsNothing);
      expect(find.text('Call Siti binti Abdullah'), findsOneWidget);

      f.backend.pingFrom(f.siti, north(100));
      await tester.pumpAndSettle();
      expect(find.text(left), findsNothing);
      expect(
        reminders.shown.last.title,
        'Siti binti Abdullah arrived at Home today at 9:00 AM',
      );
    });

    testWidgets('leaving and arriving work for a drawn shape too', (
      tester,
    ) async {
      final f = Family(sharing: true);
      // A 300 m square drawn around home.
      GeoPoint at(double n, double e) =>
          GeoPoint(home.latitude + n / 110540, home.longitude + e / 110831);
      f.backend.addZone(
        f.siti,
        'Taman',
        home,
        boundary: [at(-150, -150), at(-150, 150), at(150, 150), at(150, -150)],
      );
      f.backend.pingFrom(f.siti, home);
      final reminders = FakeReminders();
      await signedIn(tester, f, f.aminah, reminders: reminders);

      // 10 m past the drawn edge: too close to call, nothing is said.
      f.backend.pingFrom(f.siti, north(160));
      await tester.pumpAndSettle();
      expect(reminders.shown, isEmpty);

      f.backend.pingFrom(f.siti, north(400));
      await tester.pumpAndSettle();
      const left = 'Siti binti Abdullah left Taman today at 9:00 AM';
      expect(find.text(left), findsNWidgets(2));
      expect(reminders.shown.single.title, left);

      f.backend.pingFrom(f.siti, home);
      await tester.pumpAndSettle();
      expect(find.text(left), findsNothing);
    });

    testWidgets('the map screen says everything in words, even without a map', (
      tester,
    ) async {
      final f = Family(sharing: true);
      f.backend.addZone(f.siti, 'Home', home);
      f.backend.addZone(f.siti, 'Klinik', north(800), radiusM: 100);
      f.backend.pingFrom(f.siti, home, accuracyM: 20);
      f.backend.pingFrom(f.siti, north(1500), accuracyM: 20);
      final c = await signedIn(tester, f, f.aminah);
      await go(tester, c, '/caregiver/senior/${f.siti.id}/map');
      expect(find.text('Where is Siti binti Abdullah?'), findsOneWidget);
      // No Maps key in tests: said plainly, not a blank box.
      expect(find.text('No map in this version'), findsOneWidget);
      expect(find.text('Accurate to about 20 m.'), findsOneWidget);
      expect(find.text('Get directions'), findsOneWidget);
      expect(find.text('Medium (300 m) · Not here'), findsNothing);
      expect(find.text('200 m · Not here'), findsOneWidget);
      expect(find.text('Small (100 m) · Not here'), findsOneWidget);
      expect(
        find.text('Siti binti Abdullah left Home today at 9:00 AM'),
        findsNWidgets(2),
      );
      expect(find.text('Locations are deleted after 30 days.'), findsOneWidget);
    });
  });

  group('safe places', () {
    testWidgets('adding one: name and place are required, size is chosen', (
      tester,
    ) async {
      final f = Family(sharing: true);
      f.backend.pingFrom(f.siti, north(5));
      final c = await signedIn(tester, f, f.aminah);
      await go(tester, c, '/caregiver/senior/${f.siti.id}');
      await tapText(tester, 'Location');
      await tapText(tester, 'Change safe places');
      expect(find.textContaining('No safe places for Siti'), findsOneWidget);
      await tapOn(tester, button('Add a safe place'));
      expect(location(c), '/caregiver/senior/${f.siti.id}/zones/add');

      await tapOn(tester, button('Add a safe place'));
      expect(find.text('Please give the place a name.'), findsOneWidget);
      // The page scrolls back to the name and puts the cursor in it.
      expectOnScreen(tester, find.text('Please give the place a name.'));
      expect(hasFocus(tester, find.byType(TextField).first), isTrue);
      await tester.enterText(find.byType(TextField).first, 'Masjid');
      await tapOn(tester, button('Add a safe place'));
      expect(find.textContaining('Please choose where the place is'), findsOne);
      expectOnScreen(tester, find.textContaining('Please choose where'));

      await tapText(tester, 'Use where Siti binti Abdullah is');
      expect(find.text('Where Siti binti Abdullah was last seen'), findsOne);
      await tapText(tester, 'Large (1 km)');
      await tapOn(tester, button('Add a safe place'));

      final z = f.backend.zones.single;
      expect((z.name, z.center, z.radiusM), ('Masjid', north(5), 1000));
      expect(location(c), '/caregiver/senior/${f.siti.id}/zones');
      expect(find.text('Masjid'), findsOneWidget);
    });

    testWidgets('typing an address finds the place (phone app)', (
      tester,
    ) async {
      final f = Family(sharing: true);
      final gps = FakeLocation()
        ..addresses['Klinik Gelugor'] = [
          AddressMatch(north(800), 'Klinik Kesihatan, Gelugor'),
        ];
      final c = await signedIn(tester, f, f.aminah, gps: gps);
      await go(tester, c, '/caregiver/senior/${f.siti.id}/zones/add');
      await tester.enterText(find.byType(TextField).first, 'Klinik');
      await tester.enterText(find.byType(TextField).last, 'Klinik Gelugor');
      await tapText(tester, 'Find this address');
      await tapText(tester, 'Use: Klinik Kesihatan, Gelugor');
      await tapOn(tester, button('Add a safe place'));
      expect(f.backend.zones.single.center, north(800));
    });

    testWidgets('in a browser, the address box is replaced by a note', (
      tester,
    ) async {
      final f = Family(sharing: true);
      final c = await signedIn(
        tester,
        f,
        f.aminah,
        gps: FakeLocation(canSearchAddress: false),
      );
      await go(tester, c, '/caregiver/senior/${f.siti.id}/zones/add');
      expect(find.text('Find this address'), findsNothing);
      expect(find.textContaining('works in the phone app'), findsOneWidget);
    });

    testWidgets("using the caregiver's own position asks first", (
      tester,
    ) async {
      final f = Family(sharing: true);
      final gps = FakeLocation(here: LocationFix(north(30)));
      final c = await signedIn(tester, f, f.aminah, gps: gps);
      await go(tester, c, '/caregiver/senior/${f.siti.id}/zones/add');
      await tapText(tester, 'Use where I am now');
      expect(gps.prompts, 1);
      expect(find.text('Where you are now'), findsOneWidget);
    });

    testWidgets('changing and removing one (removing asks first)', (
      tester,
    ) async {
      final f = Family(sharing: true);
      final z = f.backend.addZone(f.siti, 'Home', home, radiusM: 100);
      final c = await signedIn(tester, f, f.aminah);
      await go(tester, c, '/caregiver/senior/${f.siti.id}/zones/${z.id}');
      expect(find.text('Where it was saved'), findsOneWidget);
      await tapText(tester, 'Medium (300 m)');
      await tapText(tester, 'Save changes');
      expect(f.backend.zones.single.radiusM, 300);

      await go(tester, c, '/caregiver/senior/${f.siti.id}/zones/${z.id}');
      await tapText(tester, 'Remove this place');
      expect(
        find.text("Remove Home from Siti binti Abdullah's safe places?"),
        findsOneWidget,
      );
      await tester.tap(inDialog('Remove this place'));
      await tester.pumpAndSettle();
      expect(f.backend.zones, isEmpty);
    });
  });

  group('drawn safe places', () {
    testWidgets('listed as "Own shape"; without a map the shape is kept', (
      tester,
    ) async {
      final f = Family(sharing: true);
      GeoPoint at(double n, double e) =>
          GeoPoint(home.latitude + n / 110540, home.longitude + e / 110831);
      final corners = [
        at(-150, -150),
        at(-150, 150),
        at(150, 150),
        at(150, -150),
      ];
      final z = f.backend.addZone(f.siti, 'Taman', home, boundary: corners);
      final c = await signedIn(tester, f, f.aminah);
      await go(tester, c, '/caregiver/senior/${f.siti.id}/zones');
      expect(find.textContaining('Own shape'), findsOneWidget);

      // No Maps key in tests, so no drawing; the shape stays as it is.
      await go(tester, c, '/caregiver/senior/${f.siti.id}/zones/${z.id}');
      expect(find.text('Draw my own shape'), findsNothing);
      expect(
        find.textContaining('The map isn\'t available here'),
        findsOneWidget,
      );
      expect(find.text('Medium (300 m)'), findsNothing);
      await tester.enterText(
        find.widgetWithText(TextField, 'Name of the place'),
        'Taman Indah',
      );
      await tapText(tester, 'Save changes');
      final saved = f.backend.zones.single;
      expect(saved.name, 'Taman Indah');
      expect(saved.boundary, corners);
    });
  });

  group('SOS with location', () {
    testWidgets('sent with the position when the phone already allows it', (
      tester,
    ) async {
      final f = Family(sharing: true);
      final gps = FakeLocation(
        accessNow: LocationAccess.allowed,
        here: LocationFix(north(40)),
      );
      final c = await signedIn(tester, f, f.siti, gps: gps);
      await go(tester, c, '/senior/sos');
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Your location was sent with the alert.'),
        findsOneWidget,
      );
      expect(f.backend.sosEvents.single.location, north(40));

      f.backend.signInAs(f.aminah);
      await tester.pumpAndSettle();
      await go(tester, c, '/caregiver/senior/${f.siti.id}');
      expect(
        find.textContaining('Their location was sent with the alert.'),
        findsOneWidget,
      );
      await tapOn(tester, button('See on map').first);
      expect(location(c), '/caregiver/senior/${f.siti.id}/map');
      expect(
        find.textContaining('SOS sent at 9:00 AM from the red pin'),
        findsOneWidget,
      );
    });

    testWidgets('never asks for permission during an emergency', (
      tester,
    ) async {
      final f = Family();
      final gps = FakeLocation(here: LocationFix(home));
      final c = await signedIn(tester, f, f.siti, gps: gps);
      await go(tester, c, '/senior/sos');
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(gps.prompts, 0);
      expect(f.backend.sosEvents.single.location, isNull);
      expect(find.textContaining('Your location was not sent'), findsOneWidget);
    });
  });

  // Every Sprint 3 screen at the largest text, small phone, both languages,
  // then Flutter's accessibility checks.
  Future<void> visitAll(
    WidgetTester tester, {
    required Future<void> Function(String path) check,
    TextSize? textSize,
    String locale = 'en',
    bool highContrast = false,
    Size size = const Size(412, 915),
  }) async {
    final f = Family(sharing: true);
    final z = f.backend.addZone(f.siti, 'Rumah', home);
    f.backend.addZone(f.siti, 'Klinik Kesihatan Gelugor', north(800));
    f.backend.pingFrom(f.siti, home, battery: 64);
    f.backend.pingFrom(f.siti, north(1500), accuracyM: 30, battery: 63);
    final gps = FakeLocation(accessNow: LocationAccess.notAllowed);
    final c = await signedIn(
      tester,
      f,
      f.siti,
      gps: gps,
      size: size,
      textSize: textSize,
      prefs: {'settings.locale': locale, 'settings.highContrast': highContrast},
    );
    for (final path in [
      '/senior',
      '/senior/location',
      '/senior/family/${f.aminah.id}',
    ]) {
      await go(tester, c, path);
      await check(path);
    }
    f.backend.signInAs(f.aminah);
    await tester.pumpAndSettle();
    for (final path in [
      '/caregiver',
      '/caregiver/senior/${f.siti.id}',
      '/caregiver/senior/${f.siti.id}/map',
      '/caregiver/senior/${f.siti.id}/zones',
      '/caregiver/senior/${f.siti.id}/zones/add',
      '/caregiver/senior/${f.siti.id}/zones/${z.id}',
    ]) {
      await go(tester, c, path);
      await check(path);
    }
  }

  for (final locale in ['en', 'ms']) {
    testWidgets(
      'Sprint 3 screens do not overflow: 360w, extra large, $locale',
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
    testWidgets('Sprint 3 screens meet tap-target, label and contrast '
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
