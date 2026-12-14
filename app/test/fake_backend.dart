import 'dart:async';

import 'package:babushka/core/backend/backend.dart';
import 'package:babushka/core/backend/health_models.dart';
import 'package:babushka/core/backend/location_models.dart';
import 'package:babushka/core/backend/models.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/features/location/location_logic.dart';

/// In-memory [Backend] for widget tests. It follows the same rules as the
/// database (only seniors make codes, only caregivers redeem them, codes
/// expire after 15 minutes, a used code cannot be reused), so flows can be
/// tested end to end without a server.
class FakeBackend implements Backend {
  FakeBackend({this.smsIsDemo = true, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  @override
  final bool smsIsDemo;

  /// The SMS code every number receives.
  static const smsCode = '123456';

  final users = <String, FakeUser>{};
  final links = <Link>[];
  final consents = <(String, ConsentType, bool)>[];
  final _codes = <String, (String seniorId, DateTime expires, bool used)>{};
  final _auth = StreamController<String?>.broadcast();
  final _linkEvents = StreamController<void>.broadcast();
  var _nextId = 1;
  var _nextCode = 482913;
  String? _pendingPhone;
  SignUpDetails? _pendingSignUp;

  /// Calls that fail on purpose, e.g. `failNext = BackendError.offline`.
  BackendError? failNext;

  @override
  String? currentUserId;

  FakeUser get me => users[currentUserId]!;

  FakeUser addUser({
    required UserRole role,
    required String name,
    String? phone,
    String? email,
    String? password,
    bool acceptedTerms = true,
  }) {
    final user = FakeUser(
      id: 'user-${_nextId++}',
      role: role,
      name: name,
      phone: phone,
      email: email,
      password: password,
    );
    users[user.id] = user;
    if (acceptedTerms) consents.add((user.id, ConsentType.terms, true));
    return user;
  }

  void signInAs(FakeUser user) {
    currentUserId = user.id;
    _auth.add(user.id);
  }

  /// Another phone links to [senior] (as if they typed the code there).
  void linkFromElsewhere(FakeUser senior, FakeUser caregiver) {
    links.add(
      Link(
        seniorId: senior.id,
        caregiverId: caregiver.id,
        otherName: caregiver.name,
      ),
    );
    _linkEvents.add(null);
  }

  void _maybeFail() {
    final error = failNext;
    if (error != null) {
      failNext = null;
      throw BackendException(error);
    }
  }

  @override
  Stream<String?> userIdChanges() async* {
    yield currentUserId;
    yield* _auth.stream;
  }

  @override
  Future<void> sendPhoneCode(String phone, {SignUpDetails? signUp}) async {
    _maybeFail();
    final exists = users.values.any((u) => u.phone == phone);
    if (signUp == null && !exists) {
      throw const BackendException(BackendError.noAccount);
    }
    if (!phone.startsWith('+60120000')) {
      throw const BackendException(BackendError.smsNotSent);
    }
    _pendingPhone = phone;
    _pendingSignUp = signUp;
  }

  @override
  Future<void> verifyPhoneCode(String phone, String code) async {
    _maybeFail();
    if (phone != _pendingPhone || code != smsCode) {
      throw const BackendException(BackendError.wrongCode);
    }
    var user = users.values.where((u) => u.phone == phone).firstOrNull;
    if (user == null) {
      final d = _pendingSignUp!;
      user = addUser(
        role: d.role,
        name: d.fullName,
        phone: phone,
        acceptedTerms: false,
      );
    }
    signInAs(user);
  }

  @override
  Future<void> signUpWithEmail(
    String email,
    String password,
    SignUpDetails details,
  ) async {
    _maybeFail();
    if (users.values.any((u) => u.email == email)) {
      throw const BackendException(BackendError.alreadyRegistered);
    }
    signInAs(
      addUser(
        role: details.role,
        name: details.fullName,
        email: email,
        password: password,
        acceptedTerms: false,
      ),
    );
  }

  @override
  Future<void> signInWithEmail(String email, String password) async {
    _maybeFail();
    final user = users.values.where((u) => u.email == email).firstOrNull;
    if (user == null || user.password != password) {
      throw const BackendException(BackendError.wrongPassword);
    }
    signInAs(user);
  }

  @override
  Future<void> signOut() async {
    currentUserId = null;
    _auth.add(null);
  }

  @override
  Future<Profile> fetchProfile() async {
    _maybeFail();
    return Profile(
      id: me.id,
      role: me.role,
      fullName: me.name,
      phone: me.phone,
      email: me.email,
    );
  }

  @override
  Future<bool> hasAcceptedTerms() async {
    _maybeFail();
    final answers = consents.where(
      (c) => c.$1 == currentUserId && c.$2 == ConsentType.terms,
    );
    return answers.isNotEmpty && answers.last.$3;
  }

  @override
  Future<void> recordConsent(ConsentType type, {required bool granted}) async {
    _maybeFail();
    consents.add((currentUserId!, type, granted));
  }

  @override
  Future<PairingCode> createPairingCode() async {
    _maybeFail();
    if (me.role != UserRole.senior) {
      throw const BackendException(BackendError.unknown);
    }
    _codes.removeWhere((_, v) => v.$1 == me.id && !v.$3);
    final code = '${_nextCode++}';
    final expires = _now().add(const Duration(minutes: 15));
    _codes[code] = (me.id, expires, false);
    return PairingCode(code: code, expiresAt: expires);
  }

  @override
  Future<String> redeemPairingCode(String code, {String? relationship}) async {
    _maybeFail();
    final entry = _codes[code];
    if (entry == null || entry.$3 || !entry.$2.isAfter(_now())) {
      throw const BackendException(BackendError.pairingCodeInvalid);
    }
    _codes[code] = (entry.$1, entry.$2, true);
    final senior = users[entry.$1]!;
    links.add(
      Link(
        seniorId: senior.id,
        caregiverId: me.id,
        otherName: me.name,
        relationship: relationship,
      ),
    );
    _linkEvents.add(null);
    return senior.name;
  }

  /// Links seen from the signed-in user's side.
  @override
  Future<List<Link>> fetchLinks() async {
    _maybeFail();
    return [
      for (final l in links)
        if (l.seniorId == currentUserId || l.caregiverId == currentUserId)
          Link(
            seniorId: l.seniorId,
            caregiverId: l.caregiverId,
            otherName:
                users[l.seniorId == currentUserId ? l.caregiverId : l.seniorId]!
                    .name,
            otherPhone:
                users[l.seniorId == currentUserId ? l.caregiverId : l.seniorId]!
                    .phone,
            relationship: l.relationship,
            canViewHealth: l.canViewHealth,
            canViewLocation: l.canViewLocation,
            canReceiveAlerts: l.canReceiveAlerts,
          ),
    ];
  }

  @override
  Future<void> updatePermissions(Link link) async {
    _maybeFail();
    final i = links.indexWhere(
      (l) => l.seniorId == link.seniorId && l.caregiverId == link.caregiverId,
    );
    if (link.seniorId != currentUserId) {
      throw const BackendException(BackendError.unknown);
    }
    links[i] = links[i].copyWith(
      canViewHealth: link.canViewHealth,
      canViewLocation: link.canViewLocation,
      canReceiveAlerts: link.canReceiveAlerts,
    );
  }

  @override
  Future<void> removeLink(Link link) async {
    _maybeFail();
    links.removeWhere(
      (l) => l.seniorId == link.seniorId && l.caregiverId == link.caregiverId,
    );
  }

  @override
  Stream<void> linkChanges() => _linkEvents.stream;

  // ---------------------------------------------------------- Sprint 2 --
  // Same rules as the database: a caregiver sees health only with health
  // access, check-ins and SOS only with alerts access; only the senior logs
  // doses, checks in and raises SOS; one open SOS at a time.

  final medicines = <Medicine>[];
  final doseLogs = <String, List<DoseLog>>{};
  final checkIns = <String, List<CheckIn>>{};
  final dueBy = <String, int>{};
  final sosEvents = <SosEvent>[];
  final _healthEvents = StreamController<void>.broadcast();

  /// Medicines added with [addMedicine] start existing from this time.
  DateTime medicinesSince = DateTime(2026);

  bool _can(String seniorId, String kind) {
    if (currentUserId == seniorId) return true;
    final link = links
        .where((l) => l.seniorId == seniorId && l.caregiverId == currentUserId)
        .firstOrNull;
    if (link == null) return false;
    return switch (kind) {
      'health' => link.canViewHealth,
      'location' => link.canViewLocation,
      _ => link.canReceiveAlerts,
    };
  }

  void _changed() => _healthEvents.add(null);

  /// Test setup: a medicine already on the list.
  Medicine addMedicine(
    FakeUser senior,
    String name, {
    String? dosage,
    PillColour? colour,
    PillLook? look,
    String? instructions,
    List<int> times = const [8 * 60],
    Set<int> days = everyDay,
  }) {
    final m = Medicine(
      id: 'med-${_nextId++}',
      seniorId: senior.id,
      name: name,
      dosage: dosage,
      colour: colour ?? look?.colour,
      look: look,
      instructions: instructions,
      times: [
        for (final t in times)
          MedicineTime(
            id: 'time-${_nextId++}',
            minutes: t,
            days: days,
            createdAt: medicinesSince,
          ),
      ],
    );
    medicines.add(m);
    _changed();
    return m;
  }

  /// Another phone (the senior's) does something.
  void fromElsewhere(void Function() change) {
    change();
    _changed();
  }

  @override
  Future<SeniorHealth> fetchSeniorHealth(
    String seniorId, {
    required DateTime since,
  }) async {
    _maybeFail();
    final health = _can(seniorId, 'health');
    final alerts = _can(seniorId, 'alerts');
    return SeniorHealth(
      medicines: health
          ? [
              for (final m in medicines)
                if (m.seniorId == seniorId && m.isActive) m,
            ]
          : const [],
      doseLogs: health ? [...?doseLogs[seniorId]] : const [],
      checkIns: alerts ? [...?checkIns[seniorId]] : const [],
      checkInDueBy: dueBy[seniorId] ?? SeniorHealth.defaultDueBy,
      openSos: alerts
          ? sosEvents
                .where((e) => e.seniorId == seniorId && e.isOpen)
                .firstOrNull
          : null,
    );
  }

  @override
  Future<void> saveMedicine(MedicineDraft draft) async {
    _maybeFail();
    if (!_can(draft.seniorId, 'health')) {
      throw const BackendException(BackendError.unknown);
    }
    final old = medicines.where((m) => m.id == draft.id).firstOrNull;
    final times = [
      for (final t in draft.timesInMinutes.toSet().toList()..sort())
        old?.times
                .where(
                  (o) =>
                      o.minutes == t &&
                      o.days.length == draft.days.length &&
                      o.days.containsAll(draft.days),
                )
                .firstOrNull ??
            MedicineTime(
              id: 'time-${_nextId++}',
              minutes: t,
              days: draft.days,
              createdAt: _now(),
            ),
    ];
    final m = Medicine(
      id: old?.id ?? 'med-${_nextId++}',
      seniorId: draft.seniorId,
      name: draft.name,
      dosage: draft.dosage?.isEmpty ?? true ? null : draft.dosage,
      instructions: draft.instructions?.isEmpty ?? true
          ? null
          : draft.instructions,
      colour: draft.colour,
      look: draft.look,
      times: times,
    );
    if (old != null) medicines.remove(old);
    medicines.add(m);
    _changed();
  }

  @override
  Future<void> stopMedicine(String medicineId) async {
    _maybeFail();
    final i = medicines.indexWhere((m) => m.id == medicineId);
    final m = medicines[i];
    medicines[i] = Medicine(
      id: m.id,
      seniorId: m.seniorId,
      name: m.name,
      dosage: m.dosage,
      colour: m.colour,
      look: m.look,
      instructions: m.instructions,
      times: m.times,
      isActive: false,
    );
    _changed();
  }

  @override
  Future<void> logDose(String timeId, DateTime scheduledFor) async {
    _maybeFail();
    final logs = doseLogs.putIfAbsent(currentUserId!, () => []);
    logs.removeWhere(
      (l) => l.timeId == timeId && l.scheduledFor == scheduledFor,
    );
    logs.add(
      DoseLog(timeId: timeId, scheduledFor: scheduledFor, loggedAt: _now()),
    );
    _changed();
  }

  @override
  Future<void> undoDose(String timeId, DateTime scheduledFor) async {
    _maybeFail();
    doseLogs[currentUserId!]?.removeWhere(
      (l) => l.timeId == timeId && l.scheduledFor == scheduledFor,
    );
    _changed();
  }

  @override
  Future<void> checkIn(DateTime date) async {
    _maybeFail();
    if (me.role != UserRole.senior) {
      throw const BackendException(BackendError.unknown);
    }
    final day = DateTime(date.year, date.month, date.day);
    final list = checkIns.putIfAbsent(me.id, () => []);
    if (list.every((c) => c.date != day)) {
      list.add(CheckIn(date: day, createdAt: _now()));
    }
    _changed();
  }

  @override
  Future<void> updateCheckIn(DateTime date, {int? mood, String? note}) async {
    _maybeFail();
    final day = DateTime(date.year, date.month, date.day);
    final list = checkIns[me.id]!;
    final i = list.indexWhere((c) => c.date == day);
    list[i] = CheckIn(
      date: day,
      createdAt: list[i].createdAt,
      mood: mood,
      note: note,
    );
    _changed();
  }

  @override
  Future<void> setCheckInDueBy(String seniorId, int minutes) async {
    _maybeFail();
    if (!_can(seniorId, 'alerts')) {
      throw const BackendException(BackendError.unknown);
    }
    dueBy[seniorId] = minutes;
    _changed();
  }

  @override
  Future<String> raiseSos({LocationFix? at}) async {
    _maybeFail();
    final i = sosEvents.indexWhere((e) => e.seniorId == me.id && e.isOpen);
    if (i >= 0) {
      final open = sosEvents[i];
      if (open.location == null && at != null) {
        sosEvents[i] = SosEvent(
          id: open.id,
          seniorId: open.seniorId,
          createdAt: open.createdAt,
          location: at.point,
        );
        _changed();
      }
      return open.id;
    }
    final sos = SosEvent(
      id: 'sos-${_nextId++}',
      seniorId: me.id,
      createdAt: _now(),
      location: at?.point,
    );
    sosEvents.add(sos);
    _changed();
    return sos.id;
  }

  @override
  Future<void> resolveSos(String sosId) async {
    _maybeFail();
    final i = sosEvents.indexWhere((e) => e.id == sosId);
    final e = sosEvents[i];
    if (!e.isOpen || !_can(e.seniorId, 'alerts')) {
      throw const BackendException(BackendError.unknown);
    }
    sosEvents[i] = SosEvent(
      id: e.id,
      seniorId: e.seniorId,
      createdAt: e.createdAt,
      status: SosStatus.resolved,
      resolvedAt: _now(),
      location: e.location,
    );
    _changed();
  }

  @override
  Stream<void> healthChanges(String seniorId) => _healthEvents.stream;

  // ---------------------------------------------------------- Sprint 3 --
  // Same rules as 20261211000008_location_sharing.sql: positions only while
  // someone may see them, zone events worked out here from the positions
  // (with the same edge margin), and nothing without location access.

  final pings = <LocationPing>[];
  final zones = <SafeZone>[];
  final zoneInside = <String, bool>{};
  final zoneEvents = <ZoneEvent>[];
  final _locationEvents = StreamController<void>.broadcast();
  var _nextEventId = 1;

  void _locationChanged() => _locationEvents.add(null);

  bool _shared(String seniorId) =>
      links.any((l) => l.seniorId == seniorId && l.canViewLocation);

  /// Test setup: a safe zone already saved.
  SafeZone addZone(
    FakeUser senior,
    String name,
    GeoPoint center, {
    int radiusM = 200,
    List<GeoPoint>? boundary,
  }) {
    final shape = boundary == null ? null : boundaryShape(boundary);
    final z = SafeZone(
      id: 'zone-${_nextId++}',
      seniorId: senior.id,
      name: name,
      center: shape?.center ?? center,
      radiusM: shape?.radiusM ?? radiusM,
      boundary: boundary,
    );
    zones.add(z);
    _locationChanged();
    return z;
  }

  /// Test setup: [senior]'s phone sends a position from somewhere else.
  void pingFrom(
    FakeUser senior,
    GeoPoint at, {
    double? accuracyM,
    int? battery,
  }) {
    _record(senior.id, LocationFix(at, accuracyM: accuracyM), battery);
  }

  void _record(String seniorId, LocationFix fix, int? battery) {
    final ping = LocationPing(
      point: fix.point,
      recordedAt: _now(),
      accuracyM: fix.accuracyM,
      batteryPct: battery,
    );
    pings.add(ping);
    final accuracy = fix.accuracyM;
    if (accuracy == null || accuracy <= 250) {
      final margin = (accuracy ?? 25).clamp(25, 100);
      for (final z in zones.where((z) => z.seniorId == seniorId)) {
        final bool inside;
        if (z.boundary case final corners?) {
          final at = boundaryPosition(corners, fix.point);
          if (!at.inside && at.edgeM <= margin) continue;
          inside = at.inside;
        } else {
          final d = distanceM(z.center, fix.point);
          if (d <= z.radiusM) {
            inside = true;
          } else if (d > z.radiusM + margin) {
            inside = false;
          } else {
            continue;
          }
        }
        final before = zoneInside[z.id];
        zoneInside[z.id] = inside;
        if (before != null && before != inside) {
          zoneEvents.insert(
            0,
            ZoneEvent(
              id: _nextEventId++,
              zoneId: z.id,
              entered: inside,
              occurredAt: ping.recordedAt,
            ),
          );
        }
      }
    }
    _locationChanged();
  }

  @override
  Future<SeniorLocation> fetchSeniorLocation(
    String seniorId, {
    required DateTime since,
  }) async {
    _maybeFail();
    if (!_can(seniorId, 'location')) return const SeniorLocation();
    final mine = zones.where((z) => z.seniorId == seniorId).toList();
    return SeniorLocation(
      // Every ping in the fake belongs to a senior with zones or the test's
      // one senior, so the newest is theirs.
      lastPing: pings.lastOrNull,
      zones: mine,
      inside: {for (final z in mine) z.id: ?zoneInside[z.id]},
      events: [
        for (final e in zoneEvents)
          if (mine.any((z) => z.id == e.zoneId) &&
              !e.occurredAt.isBefore(since))
            e,
      ],
    );
  }

  /// Every position sent with [reportLocation], for assertions.
  final reported = <LocationFix>[];

  @override
  Future<void> reportLocation(LocationFix fix, {int? batteryPct}) async {
    _maybeFail();
    if (me.role != UserRole.senior || !_shared(me.id)) {
      throw const BackendException(BackendError.unknown, '42501');
    }
    reported.add(fix);
    _record(me.id, fix, batteryPct);
  }

  @override
  Future<void> saveZone(ZoneDraft draft) async {
    _maybeFail();
    if (!_can(draft.seniorId, 'location')) {
      throw const BackendException(BackendError.unknown, '42501');
    }
    // Like the database: a drawn shape must be usable, and its middle and
    // size come from its corners.
    final corners = draft.boundary;
    if (corners != null && boundaryProblem(corners) != null) {
      throw const BackendException(BackendError.unknown, '22023');
    }
    final shape = corners == null ? null : boundaryShape(corners);
    final zone = SafeZone(
      id: draft.id ?? 'zone-${_nextId++}',
      seniorId: draft.seniorId,
      name: draft.name,
      center: shape?.center ?? draft.center,
      radiusM: shape?.radiusM ?? draft.radiusM,
      boundary: corners,
    );
    final i = zones.indexWhere((z) => z.id == draft.id);
    if (i >= 0) {
      zones[i] = zone;
      zoneInside.remove(zone.id);
    } else {
      zones.add(zone);
    }
    _locationChanged();
  }

  @override
  Future<void> deleteZone(String zoneId) async {
    _maybeFail();
    zones.removeWhere((z) => z.id == zoneId);
    zoneInside.remove(zoneId);
    _locationChanged();
  }

  @override
  Stream<void> locationChanges(String seniorId) => _locationEvents.stream;
}

class FakeUser {
  FakeUser({
    required this.id,
    required this.role,
    required this.name,
    this.phone,
    this.email,
    this.password,
  });

  final String id;
  final UserRole role;
  final String name;
  final String? phone;
  final String? email;
  final String? password;
}
