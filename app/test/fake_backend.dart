import 'dart:async';

import 'package:babushka/core/backend/admin_models.dart';
import 'package:babushka/core/backend/ai_models.dart';
import 'package:babushka/core/backend/backend.dart';
import 'package:babushka/core/backend/chat_models.dart';
import 'package:babushka/core/backend/health_models.dart';
import 'package:babushka/core/backend/learning_models.dart';
import 'package:babushka/core/backend/location_models.dart';
import 'package:babushka/core/backend/models.dart';
import 'package:babushka/core/models/user_role.dart';
import 'package:babushka/features/location/location_logic.dart';

/// In-memory [Backend] for widget tests. It follows the same rules as the
/// database (only seniors make codes, only caregivers redeem them, codes
/// expire after 15 minutes, a used code cannot be reused), so flows can be
/// tested end to end without a server.
class FakeBackend with FakeAi implements Backend {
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
      isSuspended: me.suspended,
    );
  }

  @override
  Future<bool> hasAcceptedTerms() => hasConsent(ConsentType.terms);

  @override
  Future<bool> hasConsent(ConsentType type) async {
    _maybeFail();
    final answers = consents.where(
      (c) => c.$1 == currentUserId && c.$2 == type,
    );
    return answers.isNotEmpty && answers.last.$3;
  }

  @override
  Future<void> recordConsent(ConsentType type, {required bool granted}) async {
    _maybeFail();
    consents.add((currentUserId!, type, granted));
    // Like the database trigger: saying no deletes every memory note.
    if (type == ConsentType.memoryNotes && !granted) {
      topicNotes.clear();
      eventNotes.clear();
    }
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
      openSupport: alerts || seniorId == currentUserId
          ? supportAlerts
                .where(
                  (a) =>
                      a.seniorId == seniorId && !resolvedSupport.contains(a.id),
                )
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

  // ---------------------------------------------------------- Sprint 4 --
  // Learning, with the same rules as complete_lesson() in the database.

  final courses = <Course>[];
  final badges = <LearningBadge>[];

  /// Finished lessons and earned badges, per user.
  final lessonsDone = <String, Map<String, LessonDone>>{};
  final coursesDone = <String, Map<String, DateTime>>{};
  final badgesEarned = <String, Map<String, DateTime>>{};

  /// What each completeLesson() call sent, as 'lesson id:first answers'.
  final completions = <String>[];

  /// Fails the next fetchLearning() only (other calls carry on).
  BackendError? failLearningLoad;

  @override
  Future<Learning> fetchLearning() async {
    if (failLearningLoad case final error?) {
      failLearningLoad = null;
      throw BackendException(error);
    }
    final me = currentUserId!;
    final earned = badgesEarned[me] ?? const {};
    return Learning(
      courses: List.of(courses),
      done: Map.of(lessonsDone[me] ?? const {}),
      finishedCourses: Map.of(coursesDone[me] ?? const {}),
      badges: [
        for (final b in badges)
          LearningBadge(
            slug: b.slug,
            kind: b.kind,
            icon: b.icon,
            title: b.title,
            description: b.description,
            courseId: b.courseId,
            earnedAt: earned[b.slug],
          ),
      ],
    );
  }

  @override
  Future<LessonResult> completeLesson(
    String lessonId,
    List<int> firstAnswers,
  ) async {
    _maybeFail();
    final me = currentUserId!;
    if (users[me]?.role != UserRole.senior) {
      throw const BackendException(BackendError.unknown, 'seniors only');
    }
    final course = courses.firstWhere(
      (c) => c.lessons.any((l) => l.id == lessonId),
    );
    final lesson = course.lessons.firstWhere((l) => l.id == lessonId);
    final questions = lesson.questions;
    if (firstAnswers.length != questions.length) {
      throw const BackendException(BackendError.unknown, 'answer count');
    }
    completions.add('$lessonId:${firstAnswers.join(',')}');
    var right = 0;
    for (var i = 0; i < questions.length; i++) {
      if (firstAnswers[i] == questions[i].correctIndex) right++;
    }
    final score = questions.isEmpty
        ? null
        : (100 * right / questions.length).round();

    final done = lessonsDone.putIfAbsent(me, () => {});
    final before = done[lessonId];
    done[lessonId] = LessonDone(
      completedAt: before?.completedAt ?? _now(),
      score: [
        ?before?.score,
        ?score,
      ].fold<int?>(null, (a, b) => a == null || b > a ? b : a),
    );

    final finished = coursesDone.putIfAbsent(me, () => {});
    var courseFinished = false;
    if (!finished.containsKey(course.id) &&
        course.lessons.every((l) => done.containsKey(l.id))) {
      finished[course.id] = _now();
      courseFinished = true;
    }

    final earned = badgesEarned.putIfAbsent(me, () => {});
    final newBadges = <String>[];
    for (final b in badges) {
      final now = switch (b.kind) {
        BadgeKind.firstLesson => true,
        BadgeKind.perfectQuiz => score == 100,
        BadgeKind.course => finished.containsKey(b.courseId),
        BadgeKind.allCourses =>
          courses.isNotEmpty &&
              courses.every((c) => finished.containsKey(c.id)),
      };
      if (now && !earned.containsKey(b.slug)) {
        earned[b.slug] = _now();
        newBadges.add(b.slug);
      }
    }
    return LessonResult(
      score: score,
      right: right,
      questions: questions.length,
      courseFinished: courseFinished,
      newBadges: newBadges,
    );
  }

  /// Two short courses and their badges, in English and Malay, for tests.
  void addSampleCourses() {
    LocalText t(String en, [String? ms]) => LocalText({'en': en, 'ms': ?ms});
    QuizQuestion q(String id, String prompt, List<String> options, int right) =>
        QuizQuestion(
          id: id,
          prompt: t(prompt),
          options: [for (final o in options) t(o)],
          correctIndex: right,
          explanation: t('Because $id.'),
        );
    courses.addAll([
      Course(
        id: 'scams',
        minutes: 20,
        icon: 'shield',
        title: t('Staying safe from scams', 'Selamat daripada penipuan'),
        summary: t('Spot scam calls.', 'Kenali panggilan penipuan.'),
        lessons: [
          Lesson(
            id: 'scams-1',
            courseId: 'scams',
            position: 1,
            title: t('How scammers trick people', 'Cara penipu memperdaya'),
            body: t(
              'Scammers pretend to be the **police**.\n\n'
                  'Warning signs:\n- Rush\n- Secrecy\n\n'
                  '1. Hang up.\n2. Call **997**.',
              'Penipu menyamar sebagai **polis**.\n\n1. Letak telefon.',
            ),
            questions: [
              q('q1', 'Police ask you to move money. What do you do?', [
                'Transfer quickly',
                'Hang up and call 997',
              ], 1),
              q('q2', 'Who can you tell your TAC?', ['Nobody', 'The bank'], 0),
            ],
          ),
          Lesson(
            id: 'scams-2',
            courseId: 'scams',
            position: 2,
            title: t('What to do if it happens'),
            body: t('Call 997 quickly.'),
            questions: [
              q('q3', 'Which number do you call?', ['997', '123'], 0),
            ],
          ),
        ],
      ),
      Course(
        id: 'phone',
        minutes: 15,
        icon: 'smartphone',
        title: t('Getting to know your phone', 'Mengenali telefon anda'),
        summary: t('Buttons and screens.', 'Butang dan skrin.'),
        lessons: [
          Lesson(
            id: 'phone-1',
            courseId: 'phone',
            position: 1,
            title: t('Turning your phone on'),
            body: t('Hold the power button.'),
          ),
        ],
      ),
    ]);
    LearningBadge badge(
      String slug,
      BadgeKind kind,
      String title, {
      String? course,
    }) => LearningBadge(
      slug: slug,
      kind: kind,
      icon: 'star',
      title: t(title),
      description: t('How to earn $title.'),
      courseId: course,
    );
    badges.addAll([
      badge('first-step', BadgeKind.firstLesson, 'First step'),
      badge('scam-spotter', BadgeKind.course, 'Scam spotter', course: 'scams'),
      badge(
        'phone-explorer',
        BadgeKind.course,
        'Phone explorer',
        course: 'phone',
      ),
      badge('full-marks', BadgeKind.perfectQuiz, 'Full marks'),
      badge('digital-champion', BadgeKind.allCourses, 'Digital champion'),
    ]);
  }

  // ------------------------------------------------------------ Sprint 5 --

  Future<void> _aiGate(String mode, String text, String language) async {
    final hold = aiHold;
    if (hold != null) await hold.future;
    final fail = failAiNext;
    if (fail != null) {
      failAiNext = null;
      throw fail;
    }
    if (me.role != UserRole.senior) throw const AiException(AiProblem.failed);
    if (me.suspended) throw const AiException(AiProblem.paused);
    if (!await hasConsent(ConsentType.aiChat)) {
      throw const AiException(AiProblem.noConsent);
    }
    final max = FakeAi.maxLengths[mode]!;
    if (text.trim().length > max) {
      throw AiException(AiProblem.tooLong, maxLength: max);
    }
    aiRequests.add('$mode|$language|${text.trim()}');
  }

  bool _crisis(String mode, String text) =>
      mode != 'scam_check' && text.toLowerCase().contains('want to die');

  List<String> _raiseSupport() {
    if (!supportAlerts.any(
      (a) => a.seniorId == currentUserId && !resolvedSupport.contains(a.id),
    )) {
      supportAlerts.add(
        SupportAlert(
          id: 'support-${_nextId++}',
          seniorId: currentUserId!,
          createdAt: _now(),
        ),
      );
      _changed();
    }
    return [
      for (final l in links)
        if (l.seniorId == currentUserId && l.canReceiveAlerts)
          users[l.caregiverId]!.name,
    ];
  }

  void _addChat(String text, String reply) {
    final chat = chats.putIfAbsent(currentUserId!, () => []);
    chat
      ..add(
        ChatMessage(id: _nextId++, fromSenior: true, text: text, at: _now()),
      )
      ..add(
        ChatMessage(id: _nextId++, fromSenior: false, text: reply, at: _now()),
      );
  }

  @override
  Future<List<ChatMessage>> fetchCompanionChat() async {
    _maybeFail();
    return [...?chats[currentUserId]];
  }

  @override
  Future<AiReply> sendToCompanion(
    String text, {
    required String language,
  }) async {
    await _aiGate('companion', text, language);
    final t = text.trim();
    if (_crisis('companion', t)) {
      _addChat(t, FakeAi.crisisReply);
      return AiReply(
        text: FakeAi.crisisReply,
        support: true,
        alerted: _raiseSupport(),
      );
    }
    if (!aiConfigured) throw const AiException(AiProblem.notConfigured);
    final reply = companionReply(t);
    _addChat(t, reply);
    final nudge = nudgeNext;
    nudgeNext = null;
    return AiReply(text: reply, nudge: nudge);
  }

  @override
  Future<void> clearCompanionChat() async {
    _maybeFail();
    chats.remove(currentUserId);
  }

  @override
  Future<ScamResult> checkScam(String text, {required String language}) async {
    await _aiGate('scam_check', text, language);
    if (!aiConfigured) throw const AiException(AiProblem.notConfigured);
    return scamResult;
  }

  @override
  Future<AiReply> askCourseHelper(
    String lessonId,
    String question, {
    required List<HelperTurn> history,
    required String language,
  }) async {
    await _aiGate('course_helper', question, language);
    helperRequests.add('$lessonId|${question.trim()}|${history.length}');
    if (_crisis('course_helper', question)) {
      return AiReply(
        text: FakeAi.crisisReply,
        support: true,
        alerted: _raiseSupport(),
      );
    }
    if (!aiConfigured) throw const AiException(AiProblem.notConfigured);
    return AiReply(text: helperAnswer(question.trim()));
  }

  @override
  Future<void> resolveSupportAlert(String alertId) async {
    _maybeFail();
    final a = supportAlerts.firstWhere((a) => a.id == alertId);
    // Only a linked caregiver who gets alerts, like resolve_support_alert().
    final linked = links.any(
      (l) =>
          l.seniorId == a.seniorId &&
          l.caregiverId == currentUserId &&
          l.canReceiveAlerts,
    );
    if (resolvedSupport.contains(alertId) || !linked) {
      throw const BackendException(BackendError.unknown);
    }
    resolvedSupport.add(alertId);
    _changed();
  }

  // ---------------------------------------------------------- Sprint 5.5 --

  final _storyEvents = StreamController<void>.broadcast();

  void _storiesChanged() => _storyEvents.add(null);

  @override
  Future<AiReply> memoryAsk(
    MemoryTopic topic, {
    required List<MemoryTurn> history,
    required String text,
    required String language,
    MemoryStart start = const MemoryStart(),
  }) async {
    await _aiGate('memory', text, language);
    memoryRequests.add('${topic.name}|${history.length}|${text.trim()}');
    memoryStarts.add(start);
    if (_crisis('memory', text)) {
      return AiReply(
        text: FakeAi.crisisReply,
        support: true,
        alerted: _raiseSupport(),
      );
    }
    if (!aiConfigured) throw const AiException(AiProblem.notConfigured);
    return AiReply(text: memoryQuestion(history.length));
  }

  @override
  Future<StoryDraft> memoryWrite(
    MemoryTopic topic, {
    required List<MemoryTurn> history,
    required String language,
    MemoryStart start = const MemoryStart(),
  }) async {
    await _aiGate('memory', '', language);
    if (!aiConfigured) throw const AiException(AiProblem.notConfigured);
    final told = [
      for (final t in history)
        if (t.fromSenior) t.text,
    ];
    if (told.isEmpty) throw const AiException(AiProblem.tooShort);
    // Remembering more: the saved story with what she added.
    if (start.story case final story?) {
      return StoryDraft(
        title: story.title,
        body: [story.body, ...told].join('\n\n'),
      );
    }
    return StoryDraft(title: storyTitle, body: told.join('\n\n'));
  }

  MemoryStory _withSharing(MemoryStory s) => MemoryStory(
    id: s.id,
    topic: s.topic,
    title: s.title,
    body: s.body,
    createdAt: s.createdAt,
    sharedWith: {...?storyShares[s.id]},
    heartsFrom: [
      for (final c in storyHearts[s.id] ?? const <String>{}) users[c]!.name,
    ],
  );

  @override
  Future<List<MemoryStory>> fetchMemoryStories() async {
    _maybeFail();
    return [
      for (final s in stories)
        if (storyOwners[s.id] == currentUserId) _withSharing(s),
    ];
  }

  @override
  Future<String> saveMemoryStory({
    String? id,
    required MemoryTopic topic,
    required String title,
    required String body,
  }) async {
    _maybeFail();
    if (me.role != UserRole.senior) {
      throw const BackendException(BackendError.unknown);
    }
    final storyId = id ?? 'story-${_nextId++}';
    final old = stories.indexWhere((s) => s.id == storyId);
    final story = MemoryStory(
      id: storyId,
      topic: topic,
      title: title,
      body: body,
      createdAt: old >= 0 ? stories[old].createdAt : _now(),
    );
    if (old >= 0) {
      if (storyOwners[storyId] != currentUserId) {
        throw const BackendException(BackendError.unknown);
      }
      stories[old] = story;
    } else {
      stories.add(story);
      storyOwners[storyId] = currentUserId!;
    }
    _storiesChanged();
    return storyId;
  }

  @override
  Future<void> deleteMemoryStory(String id) async {
    _maybeFail();
    if (storyOwners[id] != currentUserId) {
      throw const BackendException(BackendError.unknown);
    }
    stories.removeWhere((s) => s.id == id);
    storyShares.remove(id);
    storyHearts.remove(id);
    _storiesChanged();
  }

  @override
  Future<void> setStorySharing(String storyId, Set<String> caregiverIds) async {
    _maybeFail();
    final owner = storyOwners[storyId];
    // Only the senior, and only people linked to her (the foreign key).
    if (owner != currentUserId ||
        caregiverIds.any(
          (c) => !links.any((l) => l.seniorId == owner && l.caregiverId == c),
        )) {
      throw const BackendException(BackendError.unknown);
    }
    storyShares[storyId] = {...caregiverIds};
    seenStories.removeWhere(
      (k) =>
          k.startsWith('$storyId|') && !caregiverIds.contains(k.split('|')[1]),
    );
    _storiesChanged();
  }

  @override
  Future<List<SharedStory>> fetchSharedStories({String? seniorId}) async {
    _maybeFail();
    final me = currentUserId!;
    return [
      for (final s in stories.reversed)
        if ((storyShares[s.id] ?? const {}).contains(me) &&
            (seniorId == null || storyOwners[s.id] == seniorId))
          SharedStory(
            id: s.id,
            seniorId: storyOwners[s.id]!,
            topic: s.topic,
            title: s.title,
            body: s.body,
            sharedAt: s.createdAt,
            seen: seenStories.contains('${s.id}|$me'),
            hearted: (storyHearts[s.id] ?? const {}).contains(me),
          ),
    ];
  }

  @override
  Future<void> markStorySeen(String storyId) async {
    _maybeFail();
    seenStories.add('$storyId|$currentUserId');
    _storiesChanged();
  }

  @override
  Future<void> setStoryHeart(String storyId, {required bool hearted}) async {
    _maybeFail();
    final me = currentUserId!;
    if (!(storyShares[storyId] ?? const {}).contains(me)) {
      throw const BackendException(BackendError.unknown);
    }
    final hearts = storyHearts.putIfAbsent(storyId, () => {});
    hearted ? hearts.add(me) : hearts.remove(me);
    _storiesChanged();
  }

  @override
  Stream<void> storyChanges() => _storyEvents.stream;

  @override
  Future<MemoryNotes> fetchMemoryNotes() async {
    _maybeFail();
    return MemoryNotes(
      topics: List.of(topicNotes),
      events: List.of(eventNotes),
    );
  }

  @override
  Future<void> removeTopicNote(int id) async {
    _maybeFail();
    topicNotes.removeWhere((n) => n.id == id);
    _noteEvents.add(null);
  }

  @override
  Future<void> removeEventNote(int id) async {
    _maybeFail();
    eventNotes.removeWhere((n) => n.id == id);
    _noteEvents.add(null);
  }

  @override
  Stream<void> noteChanges() => _noteEvents.stream;

  // ---------------------------------------------------------- Sprint 6 --
  // Messaging, with the database's rules: members only, family chat only
  // between linked people, blocks both ways, seniors only in channels,
  // bans, 1 to 1,000 characters, 30 a minute.

  final conversations = <String, FakeConversation>{};

  /// Per conversation: user id → their membership.
  final members = <String, Map<String, FakeMember>>{};

  /// Every message, in the order sent.
  final messages = <Message>[];
  final _messageSeq = <String, int>{};
  var _seq = 0;

  /// (blocker, blocked) → when.
  final blocks = <(String, String), DateTime>{};
  final channelBans = <String>{};
  final reports = <FakeReport>[];
  final _chatEvents = StreamController<void>.broadcast();

  /// The admin made a channel (as in supabase/seed.sql).
  String addChannel(String topic, String en, {String? ms, String? about}) {
    final id = 'channel-${_nextId++}';
    conversations[id] = FakeConversation(
      id: id,
      kind: ConversationKind.channel,
      topic: topic,
      title: LocalText({'en': en, 'ms': ?ms}),
      description: LocalText({'en': about ?? '$en description'}),
    );
    members[id] = {};
    return id;
  }

  /// [user] joins [channelId] on their own phone.
  void joinFromElsewhere(
    FakeUser user,
    String channelId, {
    bool moderator = false,
  }) {
    members[channelId]![user.id] = FakeMember(
      readSeq: _seq,
      isModerator: moderator,
    );
    _chatEvents.add(null);
  }

  /// [user] sends [text] from their own phone (same rules as [sendMessage]).
  Message postFromElsewhere(FakeUser user, String conversationId, String text) {
    final me = currentUserId;
    currentUserId = user.id;
    try {
      return _post(conversationId, text);
    } finally {
      currentUserId = me;
    }
  }

  bool _isLinked(String a, String b) => links.any(
    (l) =>
        (l.seniorId == a && l.caregiverId == b) ||
        (l.seniorId == b && l.caregiverId == a),
  );

  bool _blockedBetween(String a, String b) =>
      blocks.containsKey((a, b)) || blocks.containsKey((b, a));

  bool _iBlocked(String? user) =>
      user != null && blocks.containsKey((currentUserId!, user));

  bool _isMember(String conversationId) =>
      members[conversationId]?.containsKey(currentUserId) ?? false;

  String? _partner(String conversationId) => members[conversationId]?.keys
      .where((u) => u != currentUserId)
      .firstOrNull;

  bool _canPost(String conversationId) {
    final c = conversations[conversationId];
    if (c == null || !_isMember(conversationId)) return false;
    if (c.kind == ConversationKind.direct) {
      final other = _partner(conversationId);
      return other != null && _mayMessage(currentUserId!, other);
    }
    return !channelBans.contains(currentUserId) &&
        me.role != UserRole.caregiver &&
        !me.suspended;
  }

  List<Message> _visible(String conversationId) => [
    for (final m in messages)
      if (m.conversationId == conversationId && !_iBlocked(m.senderId)) m,
  ];

  Message _post(String conversationId, String text) {
    final clean = text
        .replaceAll(RegExp(r'[\x01-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
        .replaceAll('\r\n', '\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    if (clean.isEmpty || clean.length > 1000) {
      throw const BackendException(BackendError.messageInvalid);
    }
    final c = conversations[conversationId];
    if (c == null || !_isMember(conversationId)) {
      throw const BackendException(BackendError.notAllowed);
    }
    if (!_canPost(conversationId)) {
      final other = _partner(conversationId);
      // Paused: groups and friends are closed, family stays open.
      if (me.suspended &&
          (c.kind == ConversationKind.channel ||
              (other != null &&
                  !_isLinked(currentUserId!, other) &&
                  _areFriends(currentUserId!, other)))) {
        throw const BackendException(BackendError.paused);
      }
      // Same order as the database: a block first, then family or friends.
      throw BackendException(
        c.kind == ConversationKind.direct &&
                other != null &&
                !_blockedBetween(currentUserId!, other)
            ? BackendError.notAllowed
            : BackendError.blocked,
      );
    }
    final recent = messages.where(
      (m) =>
          m.senderId == currentUserId &&
          _now().difference(m.at) < const Duration(minutes: 1),
    );
    if (recent.length >= 30) {
      throw const BackendException(BackendError.tooManyMessages);
    }
    final message = Message(
      id: 'message-${_nextId++}',
      conversationId: conversationId,
      senderId: currentUserId,
      body: clean,
      at: _now(),
    );
    messages.add(message);
    _messageSeq[message.id] = ++_seq;
    _chatEvents.add(null);
    return message;
  }

  @override
  Future<List<ConversationSummary>> fetchConversations() async {
    _maybeFail();
    final mine = [
      for (final MapEntry(key: id, value: who) in members.entries)
        if (who.containsKey(currentUserId)) conversations[id]!,
    ];
    final list = <(int, ConversationSummary)>[];
    for (final c in mine) {
      final visible = _visible(c.id);
      final last = visible.lastOrNull;
      final read = members[c.id]![currentUserId]!.readSeq;
      final other = c.kind == ConversationKind.direct ? _partner(c.id) : null;
      list.add((
        last == null ? 0 : _messageSeq[last.id]!,
        ConversationSummary(
          id: c.id,
          kind: c.kind,
          title: c.title,
          topic: c.topic,
          otherId: other,
          otherName: other == null ? null : users[other]?.name,
          lastBody: last?.body,
          lastAt: last?.at,
          lastFromMe: last?.senderId == currentUserId,
          lastRemoved: last?.removed ?? false,
          unread: c.kind == ConversationKind.direct && !_canPost(c.id)
              ? 0
              : visible
                    .where(
                      (m) =>
                          _messageSeq[m.id]! > read &&
                          m.senderId != currentUserId &&
                          !m.removed,
                    )
                    .length,
          canPost: _canPost(c.id),
          isFamily: other != null && _isLinked(currentUserId!, other),
        ),
      ));
    }
    list.sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final (_, c) in list) c];
  }

  @override
  Future<String> openFamilyChat(String otherId) async {
    _maybeFail();
    final me = currentUserId!;
    for (final MapEntry(key: id, value: who) in members.entries) {
      if (conversations[id]!.kind == ConversationKind.direct &&
          who.containsKey(me) &&
          who.containsKey(otherId)) {
        return id;
      }
    }
    if (_blockedBetween(me, otherId)) {
      throw const BackendException(BackendError.blocked);
    }
    if (!_mayMessage(me, otherId)) {
      throw const BackendException(BackendError.notAllowed);
    }
    final id = 'chat-${_nextId++}';
    conversations[id] = FakeConversation(id: id, kind: ConversationKind.direct);
    members[id] = {
      me: FakeMember(readSeq: _seq),
      otherId: FakeMember(readSeq: _seq),
    };
    return id;
  }

  @override
  Future<List<Message>> fetchMessages(
    String conversationId, {
    int limit = 100,
  }) async {
    _maybeFail();
    if (!_isMember(conversationId)) return const [];
    final visible = _visible(conversationId);
    return visible.sublist(visible.length > limit ? visible.length - limit : 0);
  }

  @override
  Future<List<ChatPerson>> fetchPeople(String conversationId) async {
    _maybeFail();
    if (!_isMember(conversationId)) return const [];
    return [
      for (final MapEntry(key: id, value: m)
          in members[conversationId]!.entries)
        ChatPerson(
          id: id,
          name: users[id]!.name,
          isModerator: m.isModerator,
          blocked: _iBlocked(id),
          isOlder: _isSenior(id),
          friendship: _friendStateWith(id),
          canBefriend:
              id != currentUserId &&
              _isSenior(currentUserId!) &&
              _isSenior(id) &&
              !_blockedBetween(currentUserId!, id),
        ),
    ];
  }

  @override
  Future<void> sendMessage(String conversationId, String text) async {
    _maybeFail();
    _post(conversationId, text);
  }

  @override
  Future<void> markRead(String conversationId) async {
    _maybeFail();
    final m = members[conversationId]?[currentUserId];
    if (m == null || !_mayMark(conversationId)) return;
    m
      ..readSeq = _seq
      ..readAt = _now()
      ..deliveredAt = _now();
    _chatEvents.add(null);
  }

  @override
  Stream<void> chatChanges() => _chatEvents.stream;

  @override
  Future<List<Channel>> fetchChannels() async {
    _maybeFail();
    return [
      for (final c in conversations.values)
        if (c.kind == ConversationKind.channel)
          Channel(
            id: c.id,
            title: c.title!,
            description: c.description!,
            topic: c.topic!,
            members: members[c.id]!.length,
            joined: _isMember(c.id),
          ),
    ];
  }

  @override
  Future<void> joinChannel(String channelId) async {
    _maybeFail();
    if (me.role == UserRole.caregiver) {
      throw const BackendException(BackendError.unknown, 'seniors only');
    }
    members[channelId]![currentUserId!] = FakeMember(readSeq: _seq);
    _chatEvents.add(null);
  }

  @override
  Future<void> leaveChannel(String channelId) async {
    _maybeFail();
    members[channelId]!.remove(currentUserId);
    _chatEvents.add(null);
  }

  @override
  Future<void> removeMessage(String messageId) async {
    _maybeFail();
    final i = messages.indexWhere((m) => m.id == messageId);
    final m = messages[i];
    final moderator =
        members[m.conversationId]?[currentUserId]?.isModerator ?? false;
    if (m.senderId != currentUserId && !moderator) {
      throw const BackendException(BackendError.unknown, 'not allowed');
    }
    messages[i] = Message(
      id: m.id,
      conversationId: m.conversationId,
      senderId: m.senderId,
      body: '-',
      at: m.at,
      removed: true,
    );
    _chatEvents.add(null);
  }

  @override
  Future<void> report({
    String? messageId,
    String? userId,
    String? conversationId,
    required ReportCategory category,
    String? note,
  }) async {
    _maybeFail();
    reports.add(
      FakeReport(
        id: 'report-${_nextId++}',
        reporterId: currentUserId!,
        messageId: messageId,
        userId: userId,
        conversationId: conversationId,
        category: category,
        reason: (note?.trim().isNotEmpty ?? false)
            ? note!.trim()
            : category.name,
        at: _now(),
      ),
    );
  }

  @override
  Future<void> block(String userId) async {
    _maybeFail();
    blocks.putIfAbsent((currentUserId!, userId), _now);
    // Blocking ends a friendship and any request between them.
    friendships.remove(_pair(currentUserId!, userId));
    _chatEvents.add(null);
  }

  @override
  Future<void> unblock(String userId) async {
    _maybeFail();
    blocks.remove((currentUserId!, userId));
    _chatEvents.add(null);
  }

  @override
  Future<List<BlockedPerson>> fetchBlocked() async {
    _maybeFail();
    return [
      for (final MapEntry(key: (blocker, blocked), value: at) in blocks.entries)
        if (blocker == currentUserId)
          BlockedPerson(id: blocked, name: users[blocked]!.name, since: at),
    ].reversed.toList();
  }

  @override
  Future<List<ModerationItem>> fetchModerationQueue() async {
    _maybeFail();
    if (me.role != UserRole.admin) {
      throw const BackendException(BackendError.unknown, 'admin only');
    }
    final items = [
      for (final r in reports.reversed)
        () {
          final m = messages.where((m) => m.id == r.messageId).firstOrNull;
          final c = conversations[m?.conversationId ?? r.conversationId];
          return ModerationItem(
            id: r.id,
            category: r.category,
            reason: r.reason,
            open: r.action == null,
            action: r.action,
            createdAt: r.at,
            reporterName: users[r.reporterId]?.name,
            reportedName: users[m?.senderId ?? r.userId]?.name,
            reportedId: m?.senderId ?? r.userId,
            messageBody: r.originalBody ?? m?.body,
            messageAt: m?.at,
            messageRemoved: m?.removed ?? false,
            channelTitle: c?.kind == ConversationKind.channel ? c!.title : null,
          );
        }(),
    ];
    items.sort((a, b) => (a.open == b.open) ? 0 : (a.open ? -1 : 1));
    return items;
  }

  @override
  Future<void> moderate(String reportId, ModerationAction action) async {
    _maybeFail();
    if (me.role != UserRole.admin) {
      throw const BackendException(BackendError.unknown, 'admin only');
    }
    final r = reports.firstWhere((r) => r.id == reportId);
    final m = messages.where((m) => m.id == r.messageId).firstOrNull;
    if (action != ModerationAction.dismiss && m != null) {
      r.originalBody = m.body;
      final i = messages.indexOf(m);
      messages[i] = Message(
        id: m.id,
        conversationId: m.conversationId,
        senderId: m.senderId,
        body: '-',
        at: m.at,
        removed: true,
      );
    }
    if (action == ModerationAction.ban) {
      final who = m?.senderId ?? r.userId;
      if (who != null) channelBans.add(who);
    }
    r.action = switch (action) {
      ModerationAction.remove => 'removed',
      ModerationAction.ban => 'banned',
      ModerationAction.dismiss => 'dismissed',
    };
    _audit('moderate_report', detailAction: action.name);
    _chatEvents.add(null);
  }

  // ---------------------------------------------------------- Sprint 7 --

  /// Newest last.
  final audit = <AuditEntry>[];

  /// Set to show these figures on the dashboard instead of the ones worked
  /// out from the fake's data.
  AdminStats? statsOverride;

  /// Courses as the editor sees them, drafts included. Published ones are
  /// copied into [courses], which is what seniors see.
  final editorCourses = <String, FakeEditorCourse>{};

  /// People who started each course (blocks deleting it).
  final courseStarts = <String, int>{};

  void _requireAdmin() {
    _maybeFail();
    if (me.role != UserRole.admin || me.suspended) {
      throw const BackendException(BackendError.unknown, 'admin only');
    }
  }

  String _reason(String reason) {
    final r = reason.trim();
    if (r.length < CourseLimits.reasonMin ||
        r.length > CourseLimits.reasonMax) {
      throw const BackendException(BackendError.reasonInvalid);
    }
    return r;
  }

  void _audit(
    String action, {
    String? targetName,
    String? reason,
    String? name,
    String? title,
    int? position,
    String? from,
    String? to,
    String? detailAction,
  }) => audit.add(
    AuditEntry(
      id: audit.length + 1,
      at: _now(),
      action: action,
      actorId: currentUserId,
      actorName: users[currentUserId]?.name,
      actorRole: users[currentUserId]?.role,
      targetName: targetName,
      reason: reason,
      name: name,
      title: title,
      position: position,
      from: from,
      to: to,
      detailAction: detailAction,
    ),
  );

  static int? _mask(int n) => n >= 1 && n <= 4 ? null : n;

  AdminUser _adminUser(FakeUser u) => AdminUser(
    id: u.id,
    name: u.name,
    role: u.role,
    phone: u.phone,
    email: u.email,
    joinedAt: u.joinedAt,
    lastActive: u.lastActive,
    suspended: u.suspended,
  );

  @override
  Future<AdminStats> fetchAdminStats() async {
    _requireAdmin();
    final override = statsOverride;
    if (override != null) return override;
    int count(UserRole r) => users.values.where((u) => u.role == r).length;
    final now = _now();
    return AdminStats(
      generatedAt: now,
      seniors: _mask(count(UserRole.senior)),
      caregivers: _mask(count(UserRole.caregiver)),
      admins: _mask(count(UserRole.admin)),
      suspended: _mask(users.values.where((u) => u.suspended).length),
      active7d: 0,
      activePrev7d: 0,
      lessons30d: 0,
      lessonsPrev30d: 0,
      openReports: reports.where((r) => r.action == null).length,
      weeklyActive: [
        for (var i = 11; i >= 0; i--)
          WeekCount(now.subtract(Duration(days: 7 * i)), 0),
      ],
      courses: [
        for (final c in courses)
          CourseStat(id: c.id, title: c.title, published: true),
      ],
      // The fake records none of these; real counts come from the database.
      safety: const SafetyStats(
        sos: 0,
        checkins: 0,
        dosesTaken: 0,
        dosesMissed: 0,
        zoneExits: 0,
        supportAlerts: 0,
      ),
      community: CommunityStats(
        groupMessages: 0,
        privateMessages: 0,
        newFriendships: 0,
        reportsOpened: _mask(reports.length),
        reportsClosed: _mask(reports.where((r) => r.action != null).length),
      ),
    );
  }

  @override
  Future<List<AdminUser>> findUsers({
    String query = '',
    UserRole? role,
    bool? suspended,
  }) async {
    _requireAdmin();
    final q = query.trim().toLowerCase();
    var digits = query.replaceAll(RegExp('[^0-9]'), '');
    if (digits.startsWith('0')) digits = '6$digits';
    return [
      for (final u in users.values)
        if ((role == null || u.role == role) &&
            (suspended == null || u.suspended == suspended) &&
            (q.isEmpty ||
                u.name.toLowerCase().contains(q) ||
                (u.email?.toLowerCase().contains(q) ?? false) ||
                (digits.length >= 3 && (u.phone?.contains(digits) ?? false))))
          _adminUser(u),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Future<AdminUserDetails> fetchUserDetails(String userId) async {
    _requireAdmin();
    final u = users[userId];
    if (u == null) throw const BackendException(BackendError.unknown);
    final suspendedEntry = audit.reversed
        .where((a) => a.action == 'user.suspended' && a.name == u.name)
        .firstOrNull;
    return AdminUserDetails(
      user: _adminUser(u),
      language: u.language,
      isMe: userId == currentUserId,
      suspension: u.suspended && suspendedEntry != null
          ? AdminNote(
              at: suspendedEntry.at,
              reason: suspendedEntry.reason,
              by: suspendedEntry.actorName,
            )
          : null,
      links: [
        for (final l in links)
          if (l.seniorId == userId || l.caregiverId == userId)
            () {
              final other =
                  users[l.seniorId == userId ? l.caregiverId : l.seniorId]!;
              return AdminLink(
                id: other.id,
                name: other.name,
                role: other.role,
                relationship: l.relationship,
                since: DateTime(2026, 12, 1),
              );
            }(),
      ],
      hasFriends: friendships.values.any(
        (f) =>
            f.status != 'declined' &&
            (f.requester == userId || f.addressee == userId),
      ),
      reports: [
        for (final r in reports.reversed)
          if (r.userId == userId ||
              messages.any((m) => m.id == r.messageId && m.senderId == userId))
            AdminReport(
              id: r.id,
              category: r.category,
              open: r.action == null,
              action: r.action,
              createdAt: r.at,
            ),
      ],
      reportsMade: reports.where((r) => r.reporterId == userId).length,
      channelBan: channelBans.contains(userId)
          ? AdminNote(at: DateTime(2026, 12, 1), reason: 'scam')
          : null,
    );
  }

  @override
  Future<void> setSuspended(
    String userId, {
    required bool suspended,
    required String reason,
  }) async {
    _requireAdmin();
    final r = _reason(reason);
    if (userId == currentUserId) {
      throw const BackendException(BackendError.notOnSelf);
    }
    final u = users[userId]!;
    if (u.suspended == suspended) return;
    u.suspended = suspended;
    _audit(
      suspended ? 'user.suspended' : 'user.unsuspended',
      targetName: u.name,
      name: u.name,
      reason: r,
    );
  }

  @override
  Future<void> setRole(
    String userId,
    UserRole role, {
    required String reason,
  }) async {
    _requireAdmin();
    final r = _reason(reason);
    if (userId == currentUserId) {
      throw const BackendException(BackendError.notOnSelf);
    }
    final u = users[userId]!;
    if (u.role == role) return;
    if (u.role == UserRole.admin &&
        !users.values.any(
          (o) => o.id != userId && o.role == UserRole.admin && !o.suspended,
        )) {
      throw const BackendException(BackendError.lastAdmin);
    }
    if (u.role != UserRole.admin &&
        role != UserRole.admin &&
        (links.any((l) => l.seniorId == userId || l.caregiverId == userId) ||
            friendships.values.any(
              (f) =>
                  f.status != 'declined' &&
                  (f.requester == userId || f.addressee == userId),
            ))) {
      throw const BackendException(BackendError.hasLinks);
    }
    final from = u.role;
    u.role = role;
    _audit(
      'user.role_changed',
      targetName: u.name,
      name: u.name,
      reason: r,
      from: from.name,
      to: role.name,
    );
  }

  @override
  Future<List<ChannelBan>> fetchChannelBans() async {
    _requireAdmin();
    return [
      for (final id in channelBans)
        ChannelBan(
          userId: id,
          name: users[id]!.name,
          reason: 'scam',
          at: DateTime(2026, 12, 1),
        ),
    ];
  }

  @override
  Future<void> liftChannelBan(String userId, {required String reason}) async {
    _requireAdmin();
    final r = _reason(reason);
    if (channelBans.remove(userId)) {
      _audit(
        'channel_ban.lifted',
        targetName: users[userId]?.name,
        name: users[userId]?.name,
        reason: r,
      );
    }
  }

  @override
  Future<AuditPage> fetchAuditLog(AuditQuery query) async {
    _requireAdmin();
    bool inDay(DateTime at, DateTime day) =>
        !at.isBefore(DateTime(day.year, day.month, day.day));
    final all = [
      for (final a in audit.reversed)
        if ((query.action == null || a.action == query.action) &&
            (query.actorId == null || a.actorId == query.actorId) &&
            (query.from == null || inDay(a.at, query.from!)) &&
            (query.to == null ||
                a.at.isBefore(
                  DateTime(query.to!.year, query.to!.month, query.to!.day + 1),
                )))
          a,
    ];
    final page = all.skip(query.offset).take(51).toList();
    return AuditPage(page.take(50).toList(), hasOlder: page.length > 50);
  }

  @override
  Future<AuditFilters> fetchAuditFilters() async {
    _requireAdmin();
    final actors = <String, FakeUser>{};
    for (final a in audit) {
      final u = users[a.actorId];
      if (u != null) actors[u.id] = u;
    }
    return AuditFilters(
      actions: {for (final a in audit) a.action}.toList()..sort(),
      actors: [
        for (final u in actors.values) (id: u.id, name: u.name, role: u.role),
      ],
    );
  }

  static bool _hasMalay(LocalText? t) =>
      t == null || (t.byLanguage['ms']?.trim().isNotEmpty ?? false);

  List<String> _missingMalay(FakeEditorCourse c) => [
    if (!_hasMalay(c.draft.title)) 'course title',
    if (!_hasMalay(c.draft.summary)) 'course summary',
    for (final l in c.lessons) ...[
      if (!_hasMalay(l.title)) 'lesson ${l.position} title',
      if (!_hasMalay(l.body)) 'lesson ${l.position} text',
      for (final (i, q) in l.questions.indexed)
        if (!_hasMalay(q.prompt) ||
            !_hasMalay(q.explanation) ||
            q.options.any((o) => !_hasMalay(o)))
          'lesson ${l.position} question ${i + 1}',
    ],
  ];

  /// What seniors see follows the editor.
  void _syncCourse(FakeEditorCourse c) {
    final id = c.draft.id!;
    final i = courses.indexWhere((x) => x.id == id);
    final course = Course(
      id: id,
      minutes: c.draft.minutes,
      icon: c.draft.icon,
      title: c.draft.title,
      summary: c.draft.summary,
      lessons: c.lessons,
    );
    if (!c.published) {
      if (i >= 0) courses.removeAt(i);
    } else if (i >= 0) {
      courses[i] = course;
    } else {
      courses.add(course);
    }
  }

  void _checkPublished(FakeEditorCourse c) {
    if (c.published && _missingMalay(c).isNotEmpty) {
      throw const BackendException(BackendError.malayMissing);
    }
  }

  LocalText _clean(LocalText t, int max) {
    final en = t.byLanguage['en']?.trim() ?? '';
    final ms = t.byLanguage['ms']?.trim() ?? '';
    if (en.isEmpty || en.length > max || ms.length > max) {
      throw const BackendException(BackendError.contentInvalid);
    }
    return LocalText({'en': en, if (ms.isNotEmpty) 'ms': ms});
  }

  @override
  Future<List<AdminCourse>> fetchAdminCourses() async {
    _requireAdmin();
    return [
      for (final c in editorCourses.values)
        AdminCourse(
          id: c.draft.id!,
          title: c.draft.title,
          category: c.draft.category,
          published: c.published,
          lessons: c.lessons.length,
          started: _mask(courseStarts[c.draft.id] ?? 0),
          missingMalay: _missingMalay(c),
        ),
    ];
  }

  @override
  Future<EditableCourse> fetchCourseForEditing(String courseId) async {
    _requireAdmin();
    final c = editorCourses[courseId];
    if (c == null) throw const BackendException(BackendError.unknown);
    return EditableCourse(
      draft: c.draft,
      published: c.published,
      lessons: List.of(c.lessons),
      startedLessons: Set.of(c.startedLessons),
    );
  }

  @override
  Future<String> saveCourse(CourseDraft draft) async {
    _requireAdmin();
    final title = _clean(draft.title, CourseLimits.title);
    final summary = _clean(draft.summary, CourseLimits.summary);
    final id = draft.id ?? 'course-${_nextId++}';
    final clean = CourseDraft(
      id: id,
      title: title,
      summary: summary,
      category: draft.category,
      difficulty: draft.difficulty,
      minutes: draft.minutes,
      icon: draft.icon,
    );
    final old = editorCourses[id];
    final c = FakeEditorCourse(clean)
      ..published = old?.published ?? false
      ..lessons.addAll(old?.lessons ?? const [])
      ..startedLessons.addAll(old?.startedLessons ?? const {});
    _checkPublished(c);
    editorCourses[id] = c;
    _syncCourse(c);
    _audit(
      draft.id == null ? 'course.created' : 'course.changed',
      targetName: title.of('en'),
      title: title.of('en'),
    );
    return id;
  }

  @override
  Future<void> setCoursePublished(
    String courseId, {
    required bool published,
  }) async {
    _requireAdmin();
    final c = editorCourses[courseId]!;
    if (published) {
      if (c.lessons.isEmpty) {
        throw const BackendException(BackendError.contentInvalid);
      }
      if (_missingMalay(c).isNotEmpty) {
        throw const BackendException(BackendError.malayMissing);
      }
    }
    if (c.published == published) return;
    c.published = published;
    _syncCourse(c);
    _audit(
      published ? 'course.published' : 'course.unpublished',
      targetName: c.draft.title.of('en'),
      title: c.draft.title.of('en'),
    );
  }

  @override
  Future<void> deleteCourse(String courseId) async {
    _requireAdmin();
    final c = editorCourses[courseId];
    if (c == null) return;
    if ((courseStarts[courseId] ?? 0) > 0 || c.startedLessons.isNotEmpty) {
      throw const BackendException(BackendError.inUse);
    }
    editorCourses.remove(courseId);
    courses.removeWhere((x) => x.id == courseId);
    _audit(
      'course.deleted',
      targetName: c.draft.title.of('en'),
      title: c.draft.title.of('en'),
    );
  }

  FakeEditorCourse _courseOfLesson(String lessonId) => editorCourses.values
      .firstWhere((c) => c.lessons.any((l) => l.id == lessonId));

  void _renumber(FakeEditorCourse c) {
    for (final (i, l) in c.lessons.indexed) {
      c.lessons[i] = Lesson(
        id: l.id,
        courseId: l.courseId,
        position: i + 1,
        title: l.title,
        body: l.body,
        questions: l.questions,
      );
    }
  }

  @override
  Future<String> saveLesson(LessonDraft draft) async {
    _requireAdmin();
    final title = _clean(draft.title, CourseLimits.title);
    final body = _clean(draft.body, CourseLimits.body);
    final questions = [
      for (final (i, q) in draft.questions.indexed)
        () {
          if (q.options.length < CourseLimits.minAnswers ||
              q.options.length > CourseLimits.maxAnswers ||
              q.correctIndex < 0 ||
              q.correctIndex >= q.options.length) {
            throw const BackendException(BackendError.contentInvalid);
          }
          final explanation = q.explanation;
          return QuizQuestion(
            id: 'question-${_nextId++}-$i',
            prompt: _clean(q.prompt, CourseLimits.question),
            options: [
              for (final o in q.options) _clean(o, CourseLimits.answer),
            ],
            correctIndex: q.correctIndex,
            explanation:
                explanation == null ||
                    (explanation.byLanguage['en']?.trim().isEmpty ?? true)
                ? null
                : _clean(explanation, CourseLimits.explanation),
          );
        }(),
    ];
    final c = draft.id == null
        ? editorCourses[draft.courseId]!
        : _courseOfLesson(draft.id!);
    final id = draft.id ?? 'lesson-${_nextId++}';
    final index = c.lessons.indexWhere((l) => l.id == id);
    final before = List.of(c.lessons);
    final lesson = Lesson(
      id: id,
      courseId: c.draft.id!,
      position: index >= 0 ? c.lessons[index].position : c.lessons.length + 1,
      title: title,
      body: body,
      questions: questions,
    );
    if (index >= 0) {
      c.lessons[index] = lesson;
    } else {
      c.lessons.add(lesson);
    }
    try {
      _checkPublished(c);
    } on BackendException {
      c.lessons
        ..clear()
        ..addAll(before);
      rethrow;
    }
    _syncCourse(c);
    _audit(
      draft.id == null ? 'lesson.created' : 'lesson.changed',
      targetName: c.draft.title.of('en'),
      title: title.of('en'),
      position: lesson.position,
    );
    return id;
  }

  @override
  Future<void> moveLesson(String lessonId, {required bool up}) async {
    _requireAdmin();
    final c = _courseOfLesson(lessonId);
    final i = c.lessons.indexWhere((l) => l.id == lessonId);
    final j = up ? i - 1 : i + 1;
    if (j < 0 || j >= c.lessons.length) return;
    final l = c.lessons.removeAt(i);
    c.lessons.insert(j, l);
    _renumber(c);
    _syncCourse(c);
    _audit(
      'lesson.moved',
      targetName: c.draft.title.of('en'),
      title: l.title.of('en'),
      from: '${i + 1}',
      to: '${j + 1}',
    );
  }

  @override
  Future<void> deleteLesson(String lessonId) async {
    _requireAdmin();
    final c = _courseOfLesson(lessonId);
    if (c.startedLessons.contains(lessonId)) {
      throw const BackendException(BackendError.inUse);
    }
    if (c.published && c.lessons.length == 1) {
      throw const BackendException(BackendError.contentInvalid);
    }
    final l = c.lessons.firstWhere((l) => l.id == lessonId);
    c.lessons.remove(l);
    _renumber(c);
    _syncCourse(c);
    _audit(
      'lesson.deleted',
      targetName: c.draft.title.of('en'),
      title: l.title.of('en'),
      position: l.position,
    );
  }

  // -------------------------------------------------------- Sprint 6.1 --

  /// Pair (sorted ids) → their friendship.
  final friendships = <(String, String), FakeFriendship>{};

  /// When each person tried to send a request (for the daily limit).
  final friendAttempts = <String, List<DateTime>>{};

  /// People who only take requests from their groups.
  final noRequestsByPhone = <String>{};

  /// Typing signals she sent, per chat.
  final typingSent = <String>[];
  final _signals = <String, StreamController<ChatSignal>>{};

  StreamController<ChatSignal> _signalsFor(String conversationId) =>
      _signals.putIfAbsent(conversationId, StreamController.broadcast);

  bool _isSenior(String user) =>
      users[user]?.role == UserRole.senior && !users[user]!.suspended;

  bool _areFriends(String a, String b) =>
      friendships[a.compareTo(b) < 0 ? (a, b) : (b, a)]?.status == 'accepted';

  bool _mayMessage(String a, String b) =>
      (_isLinked(a, b) ||
          (_areFriends(a, b) && _isSenior(a) && _isSenior(b))) &&
      !_blockedBetween(a, b);

  bool _mayMark(String conversationId) {
    if (!_isMember(conversationId)) return false;
    if (conversations[conversationId]!.kind == ConversationKind.channel) {
      return true;
    }
    final other = _partner(conversationId);
    return other != null && _mayMessage(currentUserId!, other);
  }

  bool _sharesChannel(String a, String b) => members.entries.any(
    (e) =>
        conversations[e.key]!.kind == ConversationKind.channel &&
        e.value.containsKey(a) &&
        e.value.containsKey(b),
  );

  FriendState? _friendStateWith(String other) {
    final me = currentUserId!;
    final f = friendships[me.compareTo(other) < 0 ? (me, other) : (other, me)];
    if (f == null || f.status == 'declined') return null;
    if (f.status == 'accepted') return FriendState.friend;
    return f.requester == me ? FriendState.outgoing : FriendState.incoming;
  }

  static String? _phoneKey(String? phone) {
    final digits = (phone ?? '').replaceAll(RegExp('[^0-9]'), '');
    if (RegExp(r'^0[0-9]{8,10}$').hasMatch(digits)) return '+6$digits';
    if (RegExp(r'^60[0-9]{8,10}$').hasMatch(digits)) return '+$digits';
    return null;
  }

  FriendRequestResult _request(String? other, {required bool byPhone}) {
    if (this.me.suspended) throw const BackendException(BackendError.paused);
    final me = currentUserId!;
    final tries = friendAttempts.putIfAbsent(me, () => []);
    if (tries.where((t) => _now().difference(t).inHours < 24).length >= 10) {
      throw const BackendException(BackendError.tooManyFriendRequests);
    }
    tries.add(_now());
    if (other == null ||
        other == me ||
        !_isSenior(me) ||
        !_isSenior(other) ||
        _blockedBetween(me, other)) {
      return FriendRequestResult.refused;
    }
    if (byPhone
        ? noRequestsByPhone.contains(other)
        : !_sharesChannel(me, other)) {
      return FriendRequestResult.refused;
    }
    final key = me.compareTo(other) < 0 ? (me, other) : (other, me);
    final f = friendships[key];
    _chatEvents.add(null);
    if (f == null) {
      friendships[key] = FakeFriendship(
        requester: me,
        addressee: other,
        since: _now(),
      );
      return FriendRequestResult.sent;
    }
    if (f.status == 'accepted') return FriendRequestResult.accepted;
    if (f.status == 'pending') {
      if (f.requester == me) return FriendRequestResult.sent;
      f
        ..status = 'accepted'
        ..answeredAt = _now();
      return FriendRequestResult.accepted;
    }
    if (f.requester == me && _now().difference(f.answeredAt!).inDays < 30) {
      return FriendRequestResult.refused;
    }
    friendships[key] = FakeFriendship(
      requester: me,
      addressee: other,
      since: _now(),
    );
    return FriendRequestResult.sent;
  }

  /// [from] asks [to] on their own phone (from a group they share).
  FriendRequestResult requestFromElsewhere(FakeUser from, FakeUser to) {
    final me = currentUserId;
    currentUserId = from.id;
    try {
      return _request(to.id, byPhone: false);
    } finally {
      currentUserId = me;
    }
  }

  /// [from] answers [to]'s request on their own phone.
  void answerFromElsewhere(FakeUser from, FakeUser to, {required bool accept}) {
    final f =
        friendships[from.id.compareTo(to.id) < 0
            ? (from.id, to.id)
            : (to.id, from.id)]!;
    f
      ..status = accept ? 'accepted' : 'declined'
      ..answeredAt = _now();
    _chatEvents.add(null);
  }

  /// [user]'s app received [conversationId]'s messages, or [user] has the
  /// chat open (read).
  void marksFromElsewhere(
    FakeUser user,
    String conversationId, {
    bool read = false,
  }) {
    final m = members[conversationId]![user.id]!;
    m.deliveredAt = _now();
    if (read) {
      m
        ..readAt = _now()
        ..readSeq = _seq;
    }
    _chatEvents.add(null);
  }

  /// [user] types, or closes the chat, on their own phone.
  void signalFromElsewhere(FakeUser user, String conversationId, ChatSignal s) {
    final allowed =
        members[conversationId]?.containsKey(user.id) == true &&
        members[conversationId]!.keys.any(
          (o) => o != user.id && _mayMessage(user.id, o),
        );
    if (allowed) _signalsFor(conversationId).add(s);
  }

  @override
  Future<List<Friend>> fetchFriends() async {
    _maybeFail();
    final me = currentUserId!;
    final list = <Friend>[];
    for (final MapEntry(key: (a, b), value: f) in friendships.entries) {
      if (f.status == 'declined' || (a != me && b != me)) continue;
      final other = a == me ? b : a;
      final shared = members.entries
          .where(
            (e) =>
                conversations[e.key]!.kind == ConversationKind.channel &&
                e.value.containsKey(me) &&
                e.value.containsKey(other),
          )
          .firstOrNull;
      list.add(
        Friend(
          id: other,
          name: users[other]!.name,
          state: _friendStateWith(other)!,
          since: f.answeredAt ?? f.since,
          sharedChannel: shared == null
              ? null
              : conversations[shared.key]!.title,
        ),
      );
    }
    list.sort((x, y) => x.name.compareTo(y.name));
    return list;
  }

  @override
  Future<FriendRequestResult> requestFriend(String userId) async {
    _maybeFail();
    return _request(userId, byPhone: false);
  }

  @override
  Future<FriendRequestResult> requestFriendByPhone(String phone) async {
    _maybeFail();
    final key = _phoneKey(phone);
    final user = key == null
        ? null
        : users.values.where((u) => _phoneKey(u.phone) == key).firstOrNull;
    return _request(user?.id, byPhone: true);
  }

  @override
  Future<void> answerFriendRequest(
    String userId, {
    required bool accept,
  }) async {
    _maybeFail();
    if (accept && me.suspended) {
      throw const BackendException(BackendError.paused);
    }
    final f = friendships[_pair(currentUserId!, userId)];
    if (f == null || f.status != 'pending' || f.addressee != currentUserId) {
      throw const BackendException(BackendError.unknown, 'no such request');
    }
    f
      ..status = accept ? 'accepted' : 'declined'
      ..answeredAt = _now();
    _chatEvents.add(null);
  }

  @override
  Future<void> cancelFriendRequest(String userId) async {
    _maybeFail();
    final key = _pair(currentUserId!, userId);
    final f = friendships[key];
    if (f != null && f.status == 'pending' && f.requester == currentUserId) {
      friendships.remove(key);
    }
    _chatEvents.add(null);
  }

  @override
  Future<void> removeFriend(String userId) async {
    _maybeFail();
    final key = _pair(currentUserId!, userId);
    if (friendships[key]?.status == 'accepted') friendships.remove(key);
    _chatEvents.add(null);
  }

  @override
  Future<bool> fetchFriendRequestsByPhone() async {
    _maybeFail();
    return !noRequestsByPhone.contains(currentUserId);
  }

  @override
  Future<void> setFriendRequestsByPhone(bool allow) async {
    _maybeFail();
    allow
        ? noRequestsByPhone.remove(currentUserId)
        : noRequestsByPhone.add(currentUserId!);
  }

  @override
  Future<void> markDelivered() async {
    _maybeFail();
    for (final MapEntry(key: id, value: who) in members.entries) {
      final m = who[currentUserId];
      if (m == null ||
          conversations[id]!.kind != ConversationKind.direct ||
          !_mayMark(id)) {
        continue;
      }
      final newer = messages.any(
        (x) =>
            x.conversationId == id &&
            x.senderId != currentUserId &&
            x.at.isAfter(m.deliveredAt),
      );
      if (newer) m.deliveredAt = _now();
    }
  }

  @override
  Future<ChatMarks?> fetchMarks(String conversationId) async {
    _maybeFail();
    if (conversations[conversationId]?.kind != ConversationKind.direct ||
        !_mayMark(conversationId)) {
      return null;
    }
    final other = members[conversationId]![_partner(conversationId)]!;
    return ChatMarks(deliveredAt: other.deliveredAt, readAt: other.readAt);
  }

  @override
  Stream<ChatSignal> chatSignals(String conversationId) =>
      _signalsFor(conversationId).stream;

  @override
  Future<void> sendTyping(String conversationId) async {
    if (_mayMark(conversationId)) typingSent.add(conversationId);
  }
}

// ---------------------------------------------------------- Sprint 6.1 --
// Friends and live chat details, with the database's rules: older people
// only, from a shared group or by full phone number, 10 tries a day, a
// declined sender waits 30 days, the friends-or-family gate on chats.
extension on FakeBackend {
  (String, String) _pair(String a, String b) =>
      a.compareTo(b) < 0 ? (a, b) : (b, a);
}

/// A course in the editor (Sprint 7).
class FakeEditorCourse {
  FakeEditorCourse(this.draft);

  final CourseDraft draft;
  bool published = false;
  final lessons = <Lesson>[];
  final startedLessons = <String>{};
}

class FakeFriendship {
  FakeFriendship({
    required this.requester,
    required this.addressee,
    required this.since,
    this.status = 'pending',
  });

  String requester;
  String addressee;

  /// 'pending', 'accepted' or 'declined'.
  String status;
  DateTime since;
  DateTime? answeredAt;
}

class FakeConversation {
  FakeConversation({
    required this.id,
    required this.kind,
    this.topic,
    this.title,
    this.description,
  });

  final String id;
  final ConversationKind kind;
  final String? topic;
  final LocalText? title;
  final LocalText? description;
}

class FakeMember {
  FakeMember({required this.readSeq, this.isModerator = false});

  /// Messages up to this number have been read.
  int readSeq;
  final bool isModerator;

  /// Sprint 6.1 marks: their app received everything up to [deliveredAt]
  /// and they saw everything up to [readAt].
  DateTime deliveredAt = DateTime(2000);
  DateTime readAt = DateTime(2000);
}

class FakeReport {
  FakeReport({
    required this.id,
    required this.reporterId,
    required this.category,
    required this.reason,
    required this.at,
    this.messageId,
    this.userId,
    this.conversationId,
  });

  final String id;
  final String reporterId;
  final String? messageId;
  final String? userId;
  final String? conversationId;
  final ReportCategory category;
  final String reason;
  final DateTime at;
  String? action;

  /// The words of a message the admin removed.
  String? originalBody;
}

/// Sprint 5: the AI features, scripted. Mirrors the Edge Function's checks
/// (senior, consent, length, crisis words, configured key).
mixin FakeAi {
  /// Per senior, oldest first.
  final chats = <String, List<ChatMessage>>{};

  /// Every request: 'mode|language|text'.
  final aiRequests = <String>[];

  /// Course helper requests: 'lessonId|question|earlier turns'.
  final helperRequests = <String>[];

  /// Raised alerts; ids of the resolved ones.
  final supportAlerts = <SupportAlert>[];
  final resolvedSupport = <String>{};

  /// False until a key is "set" (the server answers not_configured).
  var aiConfigured = true;

  /// The next AI call fails with this.
  AiException? failAiNext;

  /// Holds AI answers until completed, to see the "writing" state.
  Completer<void>? aiHold;

  String Function(String text) companionReply = (text) => 'Reply to: $text';
  String Function(String question) helperAnswer = (q) =>
      'Open Settings, then tap Display.';
  ScamResult scamResult = const ScamResult(
    verdict: ScamVerdict.likelyScam,
    reasons: ['It asks you to move money to a "safe account".'],
    advice: 'Do not reply. Call your bank on the number on your card.',
  );

  /// Sprint 5.5: the nudge returned with the next companion reply.
  Nudge? nudgeNext;

  /// Memory requests: 'topic|earlier turns|answer'.
  final memoryRequests = <String>[];

  /// Where each memory request started from (Sprint 5.6).
  final memoryStarts = <MemoryStart>[];

  /// Sprint 5.6: her memory notes (in the app, written by the server).
  final topicNotes = <TopicNote>[];
  final eventNotes = <LifeEventNote>[];
  final _noteEvents = StreamController<void>.broadcast();

  /// Like the server: only kept while she has said yes.
  void addNotes({
    List<TopicNote> topics = const [],
    List<LifeEventNote> events = const [],
  }) {
    topicNotes.addAll(topics);
    eventNotes.addAll(events);
    _noteEvents.add(null);
  }

  /// The AI friend's question after [turns] earlier turns.
  String Function(int turns) memoryQuestion = (turns) =>
      turns == 0 ? 'What do you remember about it?' : 'Who was there with you?';
  String storyTitle = 'Hari Raya in Kelantan';

  final stories = <MemoryStory>[];
  final storyOwners = <String, String>{};
  final storyShares = <String, Set<String>>{};
  final storyHearts = <String, Set<String>>{};

  /// 'storyId|caregiverId' once opened.
  final seenStories = <String>{};

  static const maxLengths = {
    'companion': 1000,
    'scam_check': 4000,
    'course_helper': 1000,
    'memory': 1000,
  };
  static const crisisReply =
      'Befrienders is free and open 24 hours on 03-7627 2929.';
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

  /// Changed only by an admin (Sprint 7).
  UserRole role;
  final String name;
  final String? phone;
  final String? email;
  final String? password;

  /// Paused by an admin (Sprint 7).
  bool suspended = false;
  DateTime joinedAt = DateTime(2026, 12, 1);
  DateTime? lastActive;
  String language = 'en';
}
