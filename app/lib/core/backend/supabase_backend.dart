import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/user_role.dart';
import 'admin_models.dart';
import 'ai_models.dart';
import 'backend.dart';
import 'chat_models.dart';
import 'health_models.dart';
import 'learning_models.dart';
import 'location_models.dart';
import 'models.dart';

/// [Backend] on Supabase. Access rules live in the database (row-level
/// security and the functions in supabase/migrations), not here: this class
/// only calls them and turns their errors into [BackendError]s.
class SupabaseBackend implements Backend {
  SupabaseBackend(this._client, {required this.smsIsDemo});

  final sb.SupabaseClient _client;

  @override
  final bool smsIsDemo;

  sb.GoTrueClient get _auth => _client.auth;

  @override
  String? get currentUserId => _auth.currentUser?.id;

  @override
  Stream<String?> userIdChanges() async* {
    yield currentUserId;
    yield* _auth.onAuthStateChange.map((s) => s.session?.user.id).distinct();
  }

  Map<String, dynamic> _metadata(SignUpDetails d) => {
    'role': d.role.name,
    'full_name': d.fullName,
    'locale': d.locale,
  };

  @override
  Future<void> sendPhoneCode(String phone, {SignUpDetails? signUp}) => _guard(
    () => _auth.signInWithOtp(
      phone: phone,
      shouldCreateUser: signUp != null,
      data: signUp == null ? null : _metadata(signUp),
    ),
  );

  @override
  Future<void> verifyPhoneCode(String phone, String code) => _guard(
    () => _auth.verifyOTP(phone: phone, token: code, type: sb.OtpType.sms),
  );

  @override
  Future<void> signUpWithEmail(
    String email,
    String password,
    SignUpDetails details,
  ) => _guard(
    () => _auth.signUp(
      email: email,
      password: password,
      data: _metadata(details),
    ),
  );

  @override
  Future<void> signInWithEmail(String email, String password) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  @override
  Future<Profile> fetchProfile() => _guard(() async {
    final user = _auth.currentUser!;
    final row = await _client
        .from('profiles')
        .select('id, role, full_name, phone, is_suspended')
        .eq('id', user.id)
        .single();
    return Profile(
      id: row['id'] as String,
      role: UserRole.fromName(row['role'] as String),
      fullName: row['full_name'] as String,
      phone: row['phone'] as String?,
      email: user.email,
      isSuspended: row['is_suspended'] as bool? ?? false,
    );
  });

  @override
  Future<bool> hasAcceptedTerms() => hasConsent(ConsentType.terms);

  @override
  Future<bool> hasConsent(ConsentType type) => _guard(() async {
    final rows = await _client
        .from('consents')
        .select('granted')
        .eq('user_id', currentUserId!)
        .eq('consent_type', type.value)
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .limit(1);
    return rows.isNotEmpty && rows.first['granted'] == true;
  });

  @override
  Future<void> recordConsent(ConsentType type, {required bool granted}) =>
      _guard(
        () => _client.from('consents').insert({
          'user_id': currentUserId,
          'consent_type': type.value,
          'granted': granted,
        }),
      );

  @override
  Future<PairingCode> createPairingCode() => _guard(() async {
    final code = await _client.rpc<String>('create_pairing_code');
    final row = await _client
        .from('pairing_codes')
        .select('expires_at')
        .eq('code', code)
        .single();
    return PairingCode(
      code: code,
      expiresAt: DateTime.parse(row['expires_at'] as String).toLocal(),
    );
  });

  @override
  Future<String> redeemPairingCode(String code, {String? relationship}) =>
      _guard(() async {
        final seniorId = await _client.rpc<String>(
          'redeem_pairing_code',
          params: {'p_code': code, 'p_relationship': relationship},
        );
        final row = await _client
            .from('profiles')
            .select('full_name')
            .eq('id', seniorId)
            .single();
        return row['full_name'] as String;
      });

  @override
  Future<List<Link>> fetchLinks() => _guard(() async {
    final me = currentUserId!;
    final rows = await _client
        .from('senior_caregivers')
        .select(
          '*, '
          'senior:profiles!senior_caregivers_senior_id_fkey(full_name, phone), '
          'caregiver:profiles!senior_caregivers_caregiver_id_fkey(full_name, phone)',
        )
        .or('senior_id.eq.$me,caregiver_id.eq.$me')
        // Newest first, so whoever just linked is at the top.
        .order('created_at', ascending: false);
    return [
      for (final r in rows)
        () {
          final iAmSenior = r['senior_id'] == me;
          final other =
              (iAmSenior ? r['caregiver'] : r['senior'])
                  as Map<String, dynamic>;
          return Link(
            seniorId: r['senior_id'] as String,
            caregiverId: r['caregiver_id'] as String,
            otherName: other['full_name'] as String,
            otherPhone: other['phone'] as String?,
            relationship: r['relationship'] as String?,
            canViewHealth: r['can_view_health'] as bool,
            canViewLocation: r['can_view_location'] as bool,
            canReceiveAlerts: r['can_receive_alerts'] as bool,
          );
        }(),
    ];
  });

  @override
  Future<void> updatePermissions(Link link) => _guard(
    () => _client
        .from('senior_caregivers')
        .update({
          'can_view_health': link.canViewHealth,
          'can_view_location': link.canViewLocation,
          'can_receive_alerts': link.canReceiveAlerts,
        })
        .eq('senior_id', link.seniorId)
        .eq('caregiver_id', link.caregiverId),
  );

  @override
  Future<void> removeLink(Link link) => _guard(
    () => _client
        .from('senior_caregivers')
        .delete()
        .eq('senior_id', link.seniorId)
        .eq('caregiver_id', link.caregiverId),
  );

  @override
  Stream<void> linkChanges() {
    final me = currentUserId;
    if (me == null) return const Stream.empty();
    late final sb.RealtimeChannel channel;
    final controller = StreamController<void>(
      onCancel: () => _client.removeChannel(channel),
    );
    void notify(sb.PostgresChangePayload _) => controller.add(null);
    channel = _client.channel('links:$me');
    for (final column in ['senior_id', 'caregiver_id']) {
      channel.onPostgresChanges(
        event: sb.PostgresChangeEvent.all,
        schema: 'public',
        table: 'senior_caregivers',
        filter: sb.PostgresChangeFilter(
          type: sb.PostgresChangeFilterType.eq,
          column: column,
          value: me,
        ),
        callback: notify,
      );
    }
    channel.subscribe();
    return controller.stream;
  }

  // ---------------------------------------------------------- Sprint 2 --

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String _time(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  /// "08:30:00" -> 510.
  static int _minutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static DateTime _instant(Object? value) =>
      DateTime.parse(value! as String).toLocal();

  @override
  Future<SeniorHealth> fetchSeniorHealth(
    String seniorId, {
    required DateTime since,
  }) => _guard(() async {
    final results = await Future.wait([
      _client
          .from('medications')
          .select('*, medication_schedules(*)')
          .eq('senior_id', seniorId)
          .eq('is_active', true)
          .order('created_at'),
      _client
          .from('dose_logs')
          .select()
          .eq('senior_id', seniorId)
          .gte('scheduled_for', since.toUtc().toIso8601String()),
      _client
          .from('checkins')
          .select()
          .eq('senior_id', seniorId)
          .gte('checkin_date', _date(since)),
      _client
          .from('checkin_settings')
          .select('due_by')
          .eq('senior_id', seniorId),
      _client
          .from('sos_events')
          .select()
          .eq('senior_id', seniorId)
          .eq('status', 'active'),
      _client
          .from('support_alerts')
          .select()
          .eq('senior_id', seniorId)
          .isFilter('resolved_at', null),
    ]);
    final [meds, doses, checkIns, settings, sos, support] = results;
    return SeniorHealth(
      medicines: [
        for (final m in meds)
          Medicine(
            id: m['id'] as String,
            seniorId: m['senior_id'] as String,
            name: m['name'] as String,
            dosage: m['dosage'] as String?,
            instructions: m['instructions'] as String?,
            colour: PillColour.fromName(m['colour'] as String?),
            look: PillLook.fromKey(m['pill_look'] as String?),
            times: [
              for (final t in m['medication_schedules'] as List)
                MedicineTime(
                  id: t['id'] as String,
                  minutes: _minutes(t['time_of_day'] as String),
                  days: {for (final d in t['days_of_week'] as List) d as int},
                  createdAt: _instant(t['created_at']),
                ),
            ]..sort((a, b) => a.minutes.compareTo(b.minutes)),
          ),
      ],
      doseLogs: [
        for (final d in doses)
          DoseLog(
            timeId: d['schedule_id'] as String,
            scheduledFor: _instant(d['scheduled_for']),
            loggedAt: _instant(d['logged_at']),
            status: DoseStatus.values.byName(d['status'] as String),
          ),
      ],
      checkIns: [
        for (final c in checkIns)
          CheckIn(
            date: DateTime.parse(c['checkin_date'] as String),
            createdAt: _instant(c['created_at']),
            mood: c['mood'] as int?,
            note: c['note'] as String?,
          ),
      ],
      checkInDueBy: settings.isEmpty
          ? SeniorHealth.defaultDueBy
          : _minutes(settings.first['due_by'] as String),
      openSos: sos.isEmpty
          ? null
          : SosEvent(
              id: sos.first['id'] as String,
              seniorId: sos.first['senior_id'] as String,
              createdAt: _instant(sos.first['created_at']),
              location: _point(sos.first),
            ),
      openSupport: support.isEmpty
          ? null
          : SupportAlert(
              id: support.first['id'] as String,
              seniorId: support.first['senior_id'] as String,
              createdAt: _instant(support.first['created_at']),
            ),
    );
  });

  /// The latitude/longitude columns of [row], or null when not set.
  static GeoPoint? _point(Map<String, dynamic> row) {
    final lat = row['latitude'] as num?;
    final lng = row['longitude'] as num?;
    return lat == null || lng == null
        ? null
        : GeoPoint(lat.toDouble(), lng.toDouble());
  }

  @override
  Future<void> saveMedicine(MedicineDraft draft) => _guard(
    () => _client.rpc(
      'save_medicine',
      params: {
        'p_id': draft.id,
        'p_senior': draft.seniorId,
        'p_name': draft.name,
        'p_dosage': draft.dosage,
        'p_instructions': draft.instructions,
        'p_colour': draft.colour?.name,
        'p_look': draft.look?.key,
        'p_times': [
          for (final t in draft.timesInMinutes)
            {'time': _time(t), 'days': draft.days.toList()..sort()},
        ],
      },
    ),
  );

  @override
  Future<void> stopMedicine(String medicineId) => _guard(
    () => _client
        .from('medications')
        .update({'is_active': false})
        .eq('id', medicineId),
  );

  @override
  Future<void> logDose(String timeId, DateTime scheduledFor) => _guard(
    () => _client.from('dose_logs').upsert({
      'schedule_id': timeId,
      'senior_id': currentUserId,
      'scheduled_for': scheduledFor.toUtc().toIso8601String(),
      'status': 'taken',
      'logged_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'schedule_id,scheduled_for'),
  );

  @override
  Future<void> undoDose(String timeId, DateTime scheduledFor) => _guard(
    () => _client
        .from('dose_logs')
        .delete()
        .eq('schedule_id', timeId)
        .eq('scheduled_for', scheduledFor.toUtc().toIso8601String()),
  );

  @override
  Future<void> checkIn(DateTime date) => _guard(
    () => _client
        .from('checkins')
        .upsert(
          {'senior_id': currentUserId, 'checkin_date': _date(date)},
          onConflict: 'senior_id,checkin_date',
          ignoreDuplicates: true,
        ),
  );

  @override
  Future<void> updateCheckIn(DateTime date, {int? mood, String? note}) =>
      _guard(
        () => _client
            .from('checkins')
            .update({'mood': mood, 'note': note})
            .eq('senior_id', currentUserId!)
            .eq('checkin_date', _date(date)),
      );

  @override
  Future<void> setCheckInDueBy(String seniorId, int minutes) => _guard(
    () => _client.from('checkin_settings').upsert({
      'senior_id': seniorId,
      'due_by': _time(minutes),
      'updated_by': currentUserId,
    }, onConflict: 'senior_id'),
  );

  @override
  Future<String> raiseSos({LocationFix? at}) => _guard(
    () async =>
        await _client.rpc(
              'raise_sos',
              params: {
                if (at != null) ...{
                  'p_latitude': at.point.latitude,
                  'p_longitude': at.point.longitude,
                  'p_accuracy': at.accuracyM,
                },
              },
            )
            as String,
  );

  @override
  Future<void> resolveSos(String sosId) => _guard(
    () => _client
        .from('sos_events')
        .update({'status': 'resolved'})
        .eq('id', sosId),
  );

  @override
  Stream<void> healthChanges(String seniorId) {
    late final sb.RealtimeChannel channel;
    final controller = StreamController<void>(
      onCancel: () => _client.removeChannel(channel),
    );
    void notify(sb.PostgresChangePayload _) => controller.add(null);
    channel = _client.channel('health:$seniorId:${_channelCount++}');
    for (final table in [
      'medications',
      'dose_logs',
      'checkins',
      'checkin_settings',
      'sos_events',
      'support_alerts',
    ]) {
      channel.onPostgresChanges(
        event: sb.PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: sb.PostgresChangeFilter(
          type: sb.PostgresChangeFilterType.eq,
          column: 'senior_id',
          value: seniorId,
        ),
        callback: notify,
      );
    }
    // Times have no senior_id column; row-level security still limits them
    // to medicines this user may see.
    channel.onPostgresChanges(
      event: sb.PostgresChangeEvent.all,
      schema: 'public',
      table: 'medication_schedules',
      callback: notify,
    );
    channel.subscribe();
    return controller.stream;
  }

  /// A stream that fires on any change to [tables] rows of [seniorId].
  Stream<void> _changes(String name, String seniorId, List<String> tables) {
    late final sb.RealtimeChannel channel;
    final controller = StreamController<void>(
      onCancel: () => _client.removeChannel(channel),
    );
    channel = _client.channel('$name:${_channelCount++}');
    for (final table in tables) {
      channel.onPostgresChanges(
        event: sb.PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: sb.PostgresChangeFilter(
          type: sb.PostgresChangeFilterType.eq,
          column: 'senior_id',
          value: seniorId,
        ),
        callback: (_) => controller.add(null),
      );
    }
    channel.subscribe();
    return controller.stream;
  }

  static var _channelCount = 0;

  // ---------------------------------------------------------- Sprint 3 --

  @override
  Future<SeniorLocation> fetchSeniorLocation(
    String seniorId, {
    required DateTime since,
  }) => _guard(() async {
    final results = await Future.wait([
      _client
          .from('location_pings')
          .select()
          .eq('senior_id', seniorId)
          .order('recorded_at', ascending: false)
          // Same time (one transaction): the later row is the newer one.
          .order('id', ascending: false)
          .limit(1),
      _client
          .from('geofences')
          .select()
          .eq('senior_id', seniorId)
          .eq('is_active', true)
          .order('created_at'),
      _client
          .from('geofence_states')
          .select('geofence_id, inside')
          .eq('senior_id', seniorId),
      _client
          .from('geofence_events')
          .select()
          .eq('senior_id', seniorId)
          .gte('occurred_at', since.toUtc().toIso8601String())
          .order('occurred_at', ascending: false)
          // One ping can leave one place and enter another at the same time.
          .order('id', ascending: false)
          .limit(100),
    ]);
    final [pings, zones, states, events] = results;
    final ping = pings.firstOrNull;
    return SeniorLocation(
      lastPing: ping == null
          ? null
          : LocationPing(
              point: _point(ping)!,
              recordedAt: _instant(ping['recorded_at']),
              accuracyM: (ping['accuracy_m'] as num?)?.toDouble(),
              batteryPct: ping['battery_pct'] as int?,
            ),
      zones: [
        for (final z in zones)
          SafeZone(
            id: z['id'] as String,
            seniorId: z['senior_id'] as String,
            name: z['name'] as String,
            center: _point(z)!,
            radiusM: z['radius_m'] as int,
            boundary: switch (z['boundary']) {
              final List<dynamic> corners => [
                for (final c in corners)
                  GeoPoint(
                    ((c as List)[0] as num).toDouble(),
                    (c[1] as num).toDouble(),
                  ),
              ],
              _ => null,
            },
          ),
      ],
      inside: {
        for (final st in states)
          st['geofence_id'] as String: st['inside'] as bool,
      },
      events: [
        for (final e in events)
          ZoneEvent(
            id: e['id'] as int,
            zoneId: e['geofence_id'] as String,
            entered: e['event'] == 'enter',
            occurredAt: _instant(e['occurred_at']),
          ),
      ],
    );
  });

  @override
  Future<void> reportLocation(LocationFix fix, {int? batteryPct}) => _guard(
    () => _client.from('location_pings').insert({
      'senior_id': _client.auth.currentUser!.id,
      'latitude': fix.point.latitude,
      'longitude': fix.point.longitude,
      'accuracy_m': ?fix.accuracyM,
      'battery_pct': ?batteryPct,
    }),
  );

  @override
  Future<void> saveZone(ZoneDraft draft) => _guard(() async {
    final row = {
      'senior_id': draft.seniorId,
      'name': draft.name,
      'latitude': draft.center.latitude,
      'longitude': draft.center.longitude,
      'radius_m': draft.radiusM,
      'boundary': draft.boundary == null
          ? null
          : [
              for (final c in draft.boundary!) [c.latitude, c.longitude],
            ],
    };
    if (draft.id == null) {
      await _client.from('geofences').insert(row);
    } else {
      await _client.from('geofences').update(row).eq('id', draft.id!);
    }
  });

  @override
  Future<void> deleteZone(String zoneId) =>
      _guard(() => _client.from('geofences').delete().eq('id', zoneId));

  @override
  Stream<void> locationChanges(String seniorId) => _changes(
    'location:$seniorId',
    seniorId,
    const ['location_pings', 'geofences', 'geofence_states', 'geofence_events'],
  );

  // ---------------------------------------------------------- Sprint 4 --

  @override
  Future<Learning> fetchLearning() => _guard(() async {
    final me = currentUserId!;
    final results = await Future.wait([
      // Row-level security returns only published courses to seniors.
      _client
          .from('courses')
          .select(
            'id, estimated_minutes, icon, title, summary, sort_order, '
            'lessons(id, position, title, body, '
            'quiz_questions(id, position, prompt, options, correct_index, '
            'explanation))',
          )
          .eq('is_published', true)
          .order('sort_order', ascending: true),
      _client
          .from('lesson_progress')
          .select('lesson_id, completed_at, quiz_score')
          .eq('user_id', me),
      _client
          .from('enrollments')
          .select('course_id, completed_at')
          .eq('user_id', me)
          .not('completed_at', 'is', null),
      _client.from('badges').select().order('sort_order', ascending: true),
      _client
          .from('user_badges')
          .select('badge_slug, earned_at')
          .eq('user_id', me),
    ]);
    final [courses, progress, enrollments, badges, earned] = results;
    final earnedAt = {
      for (final e in earned)
        e['badge_slug'] as String: _instant(e['earned_at']),
    };
    int byPosition(Map<String, dynamic> a, Map<String, dynamic> b) =>
        (a['position'] as int).compareTo(b['position'] as int);

    return Learning(
      courses: [
        for (final c in courses)
          Course(
            id: c['id'] as String,
            minutes: c['estimated_minutes'] as int,
            icon: c['icon'] as String,
            title: LocalText.fromJson(c['title']),
            summary: LocalText.fromJson(c['summary']),
            lessons: [
              for (final l in [
                ...(c['lessons'] as List).cast<Map<String, dynamic>>(),
              ]..sort(byPosition))
                Lesson(
                  id: l['id'] as String,
                  courseId: c['id'] as String,
                  position: l['position'] as int,
                  title: LocalText.fromJson(l['title']),
                  body: LocalText.fromJson(l['body']),
                  questions: [
                    for (final q in [
                      ...(l['quiz_questions'] as List)
                          .cast<Map<String, dynamic>>(),
                    ]..sort(byPosition))
                      QuizQuestion(
                        id: q['id'] as String,
                        prompt: LocalText.fromJson(q['prompt']),
                        options: [
                          for (final o in q['options'] as List)
                            LocalText.fromJson(o),
                        ],
                        correctIndex: q['correct_index'] as int,
                        explanation: q['explanation'] == null
                            ? null
                            : LocalText.fromJson(q['explanation']),
                      ),
                  ],
                ),
            ],
          ),
      ],
      done: {
        for (final p in progress)
          p['lesson_id'] as String: LessonDone(
            completedAt: _instant(p['completed_at']),
            score: p['quiz_score'] as int?,
          ),
      },
      finishedCourses: {
        for (final e in enrollments)
          e['course_id'] as String: _instant(e['completed_at']),
      },
      badges: [
        for (final b in badges)
          LearningBadge(
            slug: b['slug'] as String,
            kind: switch (b['kind'] as String) {
              'first_lesson' => BadgeKind.firstLesson,
              'course' => BadgeKind.course,
              'perfect_quiz' => BadgeKind.perfectQuiz,
              _ => BadgeKind.allCourses,
            },
            icon: b['icon'] as String,
            title: LocalText.fromJson(b['title']),
            description: LocalText.fromJson(b['description']),
            courseId: b['course_id'] as String?,
            earnedAt: earnedAt[b['slug']],
          ),
      ],
    );
  });

  @override
  Future<LessonResult> completeLesson(
    String lessonId,
    List<int> firstAnswers,
  ) => _guard(() async {
    final json = await _client.rpc<Map<String, dynamic>>(
      'complete_lesson',
      params: {'p_lesson': lessonId, 'p_first_answers': firstAnswers},
    );
    return LessonResult.fromJson(json);
  });

  // ---------------------------------------------------------- Sprint 5 --

  @override
  Future<List<ChatMessage>> fetchCompanionChat() => _guard(() async {
    final rows = await _client
        .from('ai_messages')
        .select('id, role, content, created_at, ai_sessions!inner(mode)')
        .eq('ai_sessions.mode', 'companion')
        .eq('ai_sessions.user_id', currentUserId!)
        .order('id', ascending: true);
    return [
      for (final m in rows)
        ChatMessage(
          id: m['id'] as int,
          fromSenior: m['role'] == 'user',
          text: m['content'] as String,
          at: _instant(m['created_at']),
        ),
    ];
  });

  @override
  Future<AiReply> sendToCompanion(String text, {required String language}) =>
      _ai({
        'mode': 'companion',
        'lang': language,
        'text': text,
      }, AiReply.fromJson);

  @override
  Future<void> clearCompanionChat() => _guard(
    () => _client
        .from('ai_sessions')
        .delete()
        .eq('user_id', currentUserId!)
        .eq('mode', 'companion'),
  );

  @override
  Future<ScamResult> checkScam(String text, {required String language}) => _ai({
    'mode': 'scam_check',
    'lang': language,
    'text': text,
  }, ScamResult.fromJson);

  @override
  Future<AiReply> askCourseHelper(
    String lessonId,
    String question, {
    required List<HelperTurn> history,
    required String language,
  }) => _ai({
    'mode': 'course_helper',
    'lang': language,
    'text': question,
    'lesson_id': lessonId,
    'history': [
      for (final t in history) ...[
        {'role': 'user', 'text': t.question},
        {'role': 'model', 'text': t.answer.text},
      ],
    ],
  }, AiReply.fromJson);

  @override
  Future<void> resolveSupportAlert(String alertId) => _guard(
    () => _client.rpc<void>(
      'resolve_support_alert',
      params: {'p_alert': alertId},
    ),
  );

  // -------------------------------------------------------- Sprint 5.5 --

  static List<Map<String, String>> _memoryHistory(List<MemoryTurn> history) => [
    for (final t in history)
      {'role': t.fromSenior ? 'user' : 'model', 'text': t.text},
  ];

  @override
  Future<AiReply> memoryAsk(
    MemoryTopic topic, {
    required List<MemoryTurn> history,
    required String text,
    required String language,
    MemoryStart start = const MemoryStart(),
  }) => _ai({
    'mode': 'memory',
    'step': 'ask',
    'topic': topic.name,
    'lang': language,
    'text': text,
    'history': _memoryHistory(history),
    ..._memoryStart(start),
  }, AiReply.fromJson);

  Map<String, dynamic> _memoryStart(MemoryStart start) => {
    'about': ?start.about,
    'story_id': ?start.story?.id,
  };

  @override
  Future<StoryDraft> memoryWrite(
    MemoryTopic topic, {
    required List<MemoryTurn> history,
    required String language,
    MemoryStart start = const MemoryStart(),
  }) => _ai(
    {
      'mode': 'memory',
      'step': 'write',
      'topic': topic.name,
      'lang': language,
      'text': '',
      'history': _memoryHistory(history),
      ..._memoryStart(start),
    },
    (j) => StoryDraft(title: j['title'] as String, body: j['story'] as String),
  );

  @override
  Future<List<MemoryStory>> fetchMemoryStories() => _guard(() async {
    final rows = await _client
        .from('memory_stories')
        .select(
          'id, topic, title, body, created_at, '
          'memory_story_shares(caregiver_id), '
          'memory_story_hearts(caregiver_id, profiles(full_name))',
        )
        .eq('senior_id', currentUserId!)
        .order('created_at');
    return [
      for (final r in rows)
        MemoryStory(
          id: r['id'] as String,
          topic: MemoryTopic.fromName(r['topic'] as String),
          title: r['title'] as String,
          body: r['body'] as String,
          createdAt: _instant(r['created_at']),
          sharedWith: {
            for (final sh in r['memory_story_shares'] as List)
              sh['caregiver_id'] as String,
          },
          heartsFrom: [
            for (final h in r['memory_story_hearts'] as List)
              (h['profiles'] as Map?)?['full_name'] as String? ?? '',
          ]..removeWhere((n) => n.isEmpty),
        ),
    ];
  });

  @override
  Future<String> saveMemoryStory({
    String? id,
    required MemoryTopic topic,
    required String title,
    required String body,
  }) => _guard(() async {
    final values = {'topic': topic.name, 'title': title, 'body': body};
    if (id != null) {
      await _client.from('memory_stories').update(values).eq('id', id);
      return id;
    }
    final row = await _client
        .from('memory_stories')
        .insert({...values, 'senior_id': currentUserId!})
        .select('id')
        .single();
    return row['id'] as String;
  });

  @override
  Future<void> deleteMemoryStory(String id) =>
      _guard(() => _client.from('memory_stories').delete().eq('id', id));

  @override
  Future<void> setStorySharing(String storyId, Set<String> caregiverIds) =>
      _guard(() async {
        final me = currentUserId!;
        final current = await _client
            .from('memory_story_shares')
            .select('caregiver_id')
            .eq('story_id', storyId);
        final have = {for (final r in current) r['caregiver_id'] as String};
        final remove = have.difference(caregiverIds);
        final add = caregiverIds.difference(have);
        if (remove.isNotEmpty) {
          await _client
              .from('memory_story_shares')
              .delete()
              .eq('story_id', storyId)
              .inFilter('caregiver_id', remove.toList());
        }
        if (add.isNotEmpty) {
          await _client.from('memory_story_shares').insert([
            for (final c in add)
              {'story_id': storyId, 'senior_id': me, 'caregiver_id': c},
          ]);
        }
      });

  @override
  Future<List<SharedStory>> fetchSharedStories({
    String? seniorId,
  }) => _guard(() async {
    final me = currentUserId!;
    var query = _client
        .from('memory_story_shares')
        .select(
          'shared_at, seen_at, senior_id, '
          'memory_stories(id, topic, title, body, memory_story_hearts(caregiver_id))',
        )
        .eq('caregiver_id', me);
    if (seniorId != null) query = query.eq('senior_id', seniorId);
    final rows = await query.order('shared_at', ascending: false);
    return [
      for (final r in rows)
        if (r['memory_stories'] case final Map<String, dynamic> st)
          SharedStory(
            id: st['id'] as String,
            seniorId: r['senior_id'] as String,
            topic: MemoryTopic.fromName(st['topic'] as String),
            title: st['title'] as String,
            body: st['body'] as String,
            sharedAt: _instant(r['shared_at']),
            seen: r['seen_at'] != null,
            hearted: (st['memory_story_hearts'] as List).any(
              (h) => h['caregiver_id'] == me,
            ),
          ),
    ];
  });

  @override
  Future<void> markStorySeen(String storyId) => _guard(
    () => _client.rpc<void>('mark_story_seen', params: {'p_story': storyId}),
  );

  @override
  Future<void> setStoryHeart(String storyId, {required bool hearted}) =>
      _guard(() async {
        final me = currentUserId!;
        if (hearted) {
          await _client.from('memory_story_hearts').upsert({
            'story_id': storyId,
            'caregiver_id': me,
          }, ignoreDuplicates: true);
        } else {
          await _client
              .from('memory_story_hearts')
              .delete()
              .eq('story_id', storyId)
              .eq('caregiver_id', me);
        }
      });

  @override
  Stream<void> storyChanges() {
    final me = currentUserId;
    if (me == null) return const Stream.empty();
    late final sb.RealtimeChannel channel;
    final controller = StreamController<void>(
      onCancel: () => _client.removeChannel(channel),
    );
    void notify(sb.PostgresChangePayload _) => controller.add(null);
    // Row-level security limits both tables to rows this user may see.
    channel = _client.channel('stories:$me:${_channelCount++}');
    for (final table in ['memory_story_shares', 'memory_story_hearts']) {
      channel.onPostgresChanges(
        event: sb.PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        callback: notify,
      );
    }
    channel.subscribe();
    return controller.stream;
  }

  @override
  Future<MemoryNotes> fetchMemoryNotes() => _guard(() async {
    final me = currentUserId!;
    final topics = await _client
        .from('memory_topics')
        .select('id, note_key, kind, label, mentions, score, last_at')
        .eq('senior_id', me);
    final events = await _client
        .from('memory_events')
        .select('id, event_type, year, age, quote, last_at')
        .eq('senior_id', me);
    return MemoryNotes(
      topics: [
        for (final r in topics)
          TopicNote(
            id: (r['id'] as num).toInt(),
            key: r['note_key'] as String,
            kind: NoteKind.fromName(r['kind'] as String),
            label: r['label'] as String,
            mentions: (r['mentions'] as num).toInt(),
            score: (r['score'] as num).toDouble(),
            lastAt: _instant(r['last_at']),
          ),
      ],
      events: [
        for (final r in events)
          if (LifeEventType.fromName(r['event_type'] as String) case final t?)
            LifeEventNote(
              id: (r['id'] as num).toInt(),
              type: t,
              year: (r['year'] as num?)?.toInt(),
              age: (r['age'] as num?)?.toInt(),
              quote: r['quote'] as String,
              lastAt: _instant(r['last_at']),
            ),
      ],
    );
  });

  @override
  Future<void> removeTopicNote(int id) => _guard(
    () => _client.rpc<void>(
      'remove_memory_note',
      params: {'p_kind': 'topic', 'p_id': id},
    ),
  );

  @override
  Future<void> removeEventNote(int id) => _guard(
    () => _client.rpc<void>(
      'remove_memory_note',
      params: {'p_kind': 'event', 'p_id': id},
    ),
  );

  @override
  Stream<void> noteChanges() {
    final me = currentUserId;
    if (me == null) return const Stream.empty();
    late final sb.RealtimeChannel channel;
    final controller = StreamController<void>(
      onCancel: () => _client.removeChannel(channel),
    );
    void notify(sb.PostgresChangePayload _) => controller.add(null);
    channel = _client.channel('notes:$me:${_channelCount++}');
    for (final table in ['memory_topics', 'memory_events']) {
      channel.onPostgresChanges(
        event: sb.PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: sb.PostgresChangeFilter(
          type: sb.PostgresChangeFilterType.eq,
          column: 'senior_id',
          value: me,
        ),
        callback: notify,
      );
    }
    channel.subscribe();
    return controller.stream;
  }

  // ---------------------------------------------------------- Sprint 6 --

  @override
  Future<List<ConversationSummary>> fetchConversations() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('my_conversations');
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        ConversationSummary(
          id: r['conversation_id'] as String,
          kind: ConversationKind.fromName(r['kind'] as String),
          title: r['title'] == null ? null : LocalText.fromJson(r['title']),
          topic: r['topic'] as String?,
          otherId: r['other_id'] as String?,
          otherName: r['other_name'] as String?,
          lastBody: r['last_body'] as String?,
          lastAt: r['last_at'] == null ? null : _instant(r['last_at']),
          lastFromMe: r['last_from_me'] as bool? ?? false,
          lastRemoved: r['last_removed'] as bool? ?? false,
          unread: (r['unread'] as num? ?? 0).toInt(),
          canPost: r['can_post'] as bool? ?? false,
          isFamily: r['is_family'] as bool? ?? false,
        ),
    ];
  });

  @override
  Future<String> openFamilyChat(String otherId) => _guard(
    () => _client.rpc<String>(
      'get_or_create_direct_conversation',
      params: {'p_other': otherId},
    ),
  );

  @override
  Future<List<Message>> fetchMessages(
    String conversationId, {
    int limit = 100,
  }) => _guard(() async {
    final rows = await _client
        .from('messages')
        .select('id, conversation_id, sender_id, body, created_at, deleted_at')
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: false)
        .limit(limit);
    return [
      for (final r in rows.reversed)
        Message(
          id: r['id'] as String,
          conversationId: r['conversation_id'] as String,
          senderId: r['sender_id'] as String?,
          body: r['body'] as String,
          at: _instant(r['created_at']),
          removed: r['deleted_at'] != null,
        ),
    ];
  });

  @override
  Future<List<ChatPerson>> fetchPeople(String conversationId) =>
      _guard(() async {
        final rows = await _client.rpc<List<dynamic>>(
          'conversation_people',
          params: {'p_conversation': conversationId},
        );
        return [
          for (final r in rows.cast<Map<String, dynamic>>())
            ChatPerson(
              id: r['user_id'] as String,
              name: r['name'] as String,
              isModerator: r['is_moderator'] as bool? ?? false,
              blocked: r['blocked'] as bool? ?? false,
              isOlder: r['is_senior'] as bool? ?? false,
              friendship: FriendState.fromName(r['friendship'] as String?),
              canBefriend: r['can_befriend'] as bool? ?? false,
            ),
        ];
      });

  @override
  Future<void> sendMessage(String conversationId, String text) => _guard(
    () => _client.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': currentUserId,
      'body': text,
    }),
  );

  @override
  Future<void> markRead(String conversationId) => _guard(
    () => _client.rpc<void>(
      'mark_read',
      params: {'p_conversation': conversationId},
    ),
  );

  @override
  Stream<void> chatChanges() {
    final me = currentUserId;
    if (me == null) return const Stream.empty();
    late final sb.RealtimeChannel channel;
    final controller = StreamController<void>(
      onCancel: () => _client.removeChannel(channel),
    );
    void notify(sb.PostgresChangePayload _) => controller.add(null);
    // Row-level security limits every table to rows this user may see.
    channel = _client.channel('chat:$me:${_channelCount++}');
    for (final table in ['messages', 'conversation_members', 'friendships']) {
      channel.onPostgresChanges(
        event: sb.PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        callback: notify,
      );
    }
    channel.subscribe();
    return controller.stream;
  }

  @override
  Future<List<Channel>> fetchChannels() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('list_channels');
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        Channel(
          id: r['id'] as String,
          title: LocalText.fromJson(r['title']),
          description: LocalText.fromJson(r['description']),
          topic: r['topic'] as String? ?? '',
          members: (r['members'] as num).toInt(),
          joined: r['joined'] as bool,
        ),
    ];
  });

  @override
  Future<void> joinChannel(String channelId) => _guard(
    () => _client.from('conversation_members').insert({
      'conversation_id': channelId,
      'user_id': currentUserId,
    }),
  );

  @override
  Future<void> leaveChannel(String channelId) => _guard(
    () => _client
        .from('conversation_members')
        .delete()
        .eq('conversation_id', channelId)
        .eq('user_id', currentUserId!),
  );

  @override
  Future<void> removeMessage(String messageId) => _guard(
    () => _client.rpc<void>('remove_message', params: {'p_message': messageId}),
  );

  @override
  Future<void> report({
    String? messageId,
    String? userId,
    String? conversationId,
    required ReportCategory category,
    String? note,
  }) => _guard(() {
    final words = note?.trim() ?? '';
    return _client.from('reports').insert({
      'reporter_id': currentUserId,
      'message_id': messageId,
      'reported_user_id': userId,
      'conversation_id': conversationId,
      'category': category.name,
      'reason': words.isEmpty ? category.name : words,
    });
  });

  @override
  Future<void> block(String userId) => _guard(
    () => _client.from('user_blocks').upsert({
      'blocker_id': currentUserId,
      'blocked_id': userId,
    }, ignoreDuplicates: true),
  );

  @override
  Future<void> unblock(String userId) => _guard(
    () => _client
        .from('user_blocks')
        .delete()
        .eq('blocker_id', currentUserId!)
        .eq('blocked_id', userId),
  );

  @override
  Future<List<BlockedPerson>> fetchBlocked() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('my_blocks');
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        BlockedPerson(
          id: r['user_id'] as String,
          name: r['name'] as String,
          since: _instant(r['created_at']),
        ),
    ];
  });

  @override
  Future<List<ModerationItem>> fetchModerationQueue() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('moderation_queue');
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        ModerationItem(
          id: r['id'] as String,
          category: ReportCategory.values.firstWhere(
            (c) => c.name == r['category'],
            orElse: () => ReportCategory.other,
          ),
          reason: r['reason'] as String,
          open: r['status'] == 'open',
          action: r['action'] as String?,
          createdAt: _instant(r['created_at']),
          reporterName: r['reporter_name'] as String?,
          reportedName: r['reported_name'] as String?,
          reportedId: r['reported_id'] as String?,
          messageBody: r['message_body'] as String?,
          messageAt: r['message_at'] == null ? null : _instant(r['message_at']),
          messageRemoved: r['message_removed'] as bool? ?? false,
          channelTitle: r['conversation_kind'] == 'channel'
              ? LocalText.fromJson(r['conversation_title'])
              : null,
        ),
    ];
  });

  @override
  Future<void> moderate(String reportId, ModerationAction action) => _guard(
    () => _client.rpc<void>(
      'moderate_report',
      params: {'p_report': reportId, 'p_action': action.name},
    ),
  );

  // -------------------------------------------------------- Sprint 6.1 --

  @override
  Future<List<Friend>> fetchFriends() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('my_friends');
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        if (FriendState.fromName(r['state'] as String?) case final state?)
          Friend(
            id: r['user_id'] as String,
            name: r['name'] as String,
            state: state,
            since: _instant(r['since']),
            sharedChannel: r['shared_channel'] == null
                ? null
                : LocalText.fromJson(r['shared_channel']),
          ),
    ];
  });

  @override
  Future<FriendRequestResult> requestFriend(String userId) => _guard(
    () async => FriendRequestResult.fromName(
      await _client.rpc<String>(
        'send_friend_request',
        params: {'p_user': userId},
      ),
    ),
  );

  @override
  Future<FriendRequestResult> requestFriendByPhone(String phone) => _guard(
    () async => FriendRequestResult.fromName(
      await _client.rpc<String>(
        'send_friend_request_by_phone',
        params: {'p_phone': phone},
      ),
    ),
  );

  @override
  Future<void> answerFriendRequest(String userId, {required bool accept}) =>
      _guard(
        () => _client.rpc<void>(
          'respond_friend_request',
          params: {'p_user': userId, 'p_accept': accept},
        ),
      );

  @override
  Future<void> cancelFriendRequest(String userId) => _guard(
    () =>
        _client.rpc<void>('cancel_friend_request', params: {'p_user': userId}),
  );

  @override
  Future<void> removeFriend(String userId) => _guard(
    () => _client.rpc<void>('remove_friend', params: {'p_user': userId}),
  );

  @override
  Future<bool> fetchFriendRequestsByPhone() => _guard(
    () async => await _client.rpc<bool?>('friend_requests_by_phone') ?? true,
  );

  @override
  Future<void> setFriendRequestsByPhone(bool allow) => _guard(
    () => _client.rpc<void>(
      'set_friend_requests_by_phone',
      params: {'p_allow': allow},
    ),
  );

  @override
  Future<void> markDelivered() =>
      _guard(() => _client.rpc<void>('mark_delivered'));

  @override
  Future<ChatMarks?> fetchMarks(String conversationId) => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'chat_marks',
      params: {'p_conversation': conversationId},
    );
    final r = rows.cast<Map<String, dynamic>>().firstOrNull;
    if (r == null) return null;
    return ChatMarks(
      deliveredAt: _instant(r['delivered_at']),
      readAt: _instant(r['read_at']),
    );
  });

  /// Open typing channels, one per chat on screen.
  final _typingRooms = <String, sb.RealtimeChannel>{};

  @override
  Stream<ChatSignal> chatSignals(String conversationId) {
    // A private channel: Realtime asks the database (`may_signal`) whether
    // she may join, so only the two people in an allowed chat hear it.
    late final sb.RealtimeChannel room;
    final controller = StreamController<ChatSignal>(
      onCancel: () async {
        if (_typingRooms[conversationId] == room) {
          _typingRooms.remove(conversationId);
        }
        await _client.removeChannel(room);
      },
    );
    room = _client.channel(
      'typing:$conversationId',
      opts: const sb.RealtimeChannelConfig(private: true),
    );
    room
      ..onBroadcast(
        event: 'typing',
        callback: (_) => controller.add(ChatSignal.typing),
      )
      ..onPresenceLeave((_) => controller.add(ChatSignal.left))
      ..subscribe((status, _) {
        if (status == sb.RealtimeSubscribeStatus.subscribed) {
          room.track({'online': true});
        }
      });
    _typingRooms[conversationId] = room;
    return controller.stream;
  }

  @override
  Future<void> sendTyping(String conversationId) async {
    final room = _typingRooms[conversationId];
    // Only over the joined private room. Before it has joined, the library
    // would fall back to a public REST broadcast, which the other person's
    // private room never hears.
    if (room == null || !room.canPush) return;
    try {
      // A new map each time: the library writes the event into it, and a
      // const map would throw.
      await room.sendBroadcastMessage(
        event: 'typing',
        payload: <String, dynamic>{},
      );
    } catch (_) {
      // A missed typing signal does no harm.
    }
  }

  // ---------------------------------------------------------- Sprint 7 --

  static int? _count(Object? v) => (v as num?)?.toInt();

  static AdminUser _adminUser(Map<String, dynamic> r) => AdminUser(
    id: r['id'] as String,
    name: r['full_name'] as String,
    role: UserRole.fromName(r['role'] as String),
    phone: r['phone'] as String?,
    email: r['email'] as String?,
    joinedAt: _instant(r['joined_at']),
    lastActive: r['last_active'] == null ? null : _instant(r['last_active']),
    suspended: r['is_suspended'] as bool? ?? false,
  );

  static AdminNote? _note(Object? json) {
    if (json is! Map) return null;
    return AdminNote(
      at: _instant(json['at']),
      reason: json['reason'] as String?,
      by: json['by'] as String?,
    );
  }

  @override
  Future<AdminStats> fetchAdminStats() => _guard(() async {
    final j = Map<String, dynamic>.from(
      await _client.rpc<Map<String, dynamic>>('admin_stats'),
    );
    final people = j['people'] as Map;
    final safety = j['safety_30d'] as Map;
    final community = j['community_30d'] as Map;
    return AdminStats(
      generatedAt: _instant(j['generated_at']),
      seniors: _count(people['seniors']),
      caregivers: _count(people['caregivers']),
      admins: _count(people['admins']),
      suspended: _count(people['suspended']),
      active7d: _count(j['active_7d']),
      activePrev7d: _count(j['active_prev_7d']),
      lessons30d: _count(j['lessons_30d']),
      lessonsPrev30d: _count(j['lessons_prev_30d']),
      openReports: _count(j['open_reports']) ?? 0,
      weeklyActive: [
        for (final w in (j['weekly_active'] as List).cast<Map>())
          WeekCount(_instant(w['week_start']), _count(w['people'])),
      ],
      courses: [
        for (final c in (j['courses'] as List).cast<Map>())
          CourseStat(
            id: c['id'] as String,
            title: LocalText.fromJson(c['title']),
            published: c['published'] as bool,
            started: _count(c['started']),
            finished: _count(c['finished']),
            averageScore: _count(c['average_score']),
          ),
      ],
      safety: SafetyStats(
        sos: _count(safety['sos']),
        checkins: _count(safety['checkins']),
        dosesTaken: _count(safety['doses_taken']),
        dosesMissed: _count(safety['doses_missed']),
        zoneExits: _count(safety['zone_exits']),
        supportAlerts: _count(safety['support_alerts']),
      ),
      community: CommunityStats(
        groupMessages: _count(community['group_messages']),
        privateMessages: _count(community['private_messages']),
        newFriendships: _count(community['new_friendships']),
        reportsOpened: _count(community['reports_opened']),
        reportsClosed: _count(community['reports_closed']),
      ),
    );
  });

  @override
  Future<List<AdminUser>> findUsers({
    String query = '',
    UserRole? role,
    bool? suspended,
  }) => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'admin_find_users',
      params: {
        'p_query': query,
        'p_role': role?.name,
        'p_suspended': suspended,
      },
    );
    return [for (final r in rows.cast<Map<String, dynamic>>()) _adminUser(r)];
  });

  @override
  Future<AdminUserDetails> fetchUserDetails(String userId) => _guard(() async {
    final j = Map<String, dynamic>.from(
      await _client.rpc<Map<String, dynamic>>(
        'admin_user_details',
        params: {'p_user': userId},
      ),
    );
    return AdminUserDetails(
      user: _adminUser(j),
      language: j['locale'] as String? ?? 'en',
      isMe: j['is_me'] as bool? ?? false,
      suspension: _note(j['suspension']),
      links: [
        for (final l in (j['links'] as List).cast<Map>())
          AdminLink(
            id: l['id'] as String,
            name: l['name'] as String,
            role: UserRole.fromName(l['role'] as String),
            relationship: l['relationship'] as String?,
            since: _instant(l['since']),
          ),
      ],
      hasFriends: j['has_friends'] as bool? ?? false,
      reports: [
        for (final r in (j['reports'] as List).cast<Map>())
          AdminReport(
            id: r['id'] as String,
            category: ReportCategory.values.firstWhere(
              (c) => c.name == r['category'],
              orElse: () => ReportCategory.other,
            ),
            open: r['status'] == 'open',
            action: r['action'] as String?,
            createdAt: _instant(r['created_at']),
          ),
      ],
      reportsMade: _count(j['reports_made']) ?? 0,
      channelBan: _note(j['channel_ban']),
    );
  });

  @override
  Future<void> setSuspended(
    String userId, {
    required bool suspended,
    required String reason,
  }) => _guard(
    () => _client.rpc<void>(
      'admin_set_suspended',
      params: {'p_user': userId, 'p_suspended': suspended, 'p_reason': reason},
    ),
  );

  @override
  Future<void> setRole(
    String userId,
    UserRole role, {
    required String reason,
  }) => _guard(
    () => _client.rpc<void>(
      'admin_set_role',
      params: {'p_user': userId, 'p_role': role.name, 'p_reason': reason},
    ),
  );

  @override
  Future<List<ChannelBan>> fetchChannelBans() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('admin_channel_bans');
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        ChannelBan(
          userId: r['user_id'] as String,
          name: r['name'] as String,
          reason: r['reason'] as String?,
          bannedBy: r['banned_by'] as String?,
          at: _instant(r['created_at']),
        ),
    ];
  });

  @override
  Future<void> liftChannelBan(String userId, {required String reason}) =>
      _guard(
        () => _client.rpc<void>(
          'admin_lift_channel_ban',
          params: {'p_user': userId, 'p_reason': reason},
        ),
      );

  @override
  Future<AuditPage> fetchAuditLog(AuditQuery query) => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'admin_audit_log',
      params: {
        'p_offset': query.offset,
        'p_action': query.action,
        'p_actor': query.actorId,
        'p_from': query.from == null ? null : _date(query.from!),
        'p_to': query.to == null ? null : _date(query.to!),
      },
    );
    final entries = [
      for (final r in rows.cast<Map<String, dynamic>>())
        AuditEntry(
          id: (r['id'] as num).toInt(),
          at: _instant(r['created_at']),
          action: r['action'] as String,
          actorId: r['actor_id'] as String?,
          actorName: r['actor_name'] as String?,
          actorRole: r['actor_role'] == null
              ? null
              : UserRole.fromName(r['actor_role'] as String),
          targetName: r['target_name'] as String?,
          reason: (r['details'] as Map?)?['reason'] as String?,
          name: (r['details'] as Map?)?['name'] as String?,
          title: (r['details'] as Map?)?['title'] as String?,
          position: _count((r['details'] as Map?)?['position']),
          from: (r['details'] as Map?)?['from']?.toString(),
          to: (r['details'] as Map?)?['to']?.toString(),
          detailAction: (r['details'] as Map?)?['action'] as String?,
        ),
    ];
    return AuditPage(entries.take(50).toList(), hasOlder: entries.length > 50);
  });

  @override
  Future<AuditFilters> fetchAuditFilters() => _guard(() async {
    final j = Map<String, dynamic>.from(
      await _client.rpc<Map<String, dynamic>>('admin_audit_filters'),
    );
    return AuditFilters(
      actions: [for (final a in j['actions'] as List) a as String],
      actors: [
        for (final a in (j['actors'] as List).cast<Map>())
          (
            id: a['id'] as String,
            name: a['name'] as String,
            role: UserRole.fromName(a['role'] as String),
          ),
      ],
    );
  });

  @override
  Future<List<AdminCourse>> fetchAdminCourses() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('admin_courses');
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        AdminCourse(
          id: r['id'] as String,
          title: LocalText.fromJson(r['title']),
          category: CourseCategory.fromName(r['category'] as String?),
          published: r['is_published'] as bool,
          lessons: _count(r['lessons']) ?? 0,
          started: _count(r['started']),
          missingMalay: [
            for (final m in r['missing_malay'] as List? ?? const [])
              m as String,
          ],
        ),
    ];
  });

  @override
  Future<EditableCourse> fetchCourseForEditing(
    String courseId,
  ) => _guard(() async {
    final results = await Future.wait<Object?>([
      // Admins read drafts too (row-level security).
      _client
          .from('courses')
          .select(
            'id, category, difficulty, estimated_minutes, icon, title, '
            'summary, is_published, lessons(id, position, title, body, '
            'quiz_questions(id, position, prompt, options, correct_index, '
            'explanation))',
          )
          .eq('id', courseId)
          .single(),
      _client.rpc<List<dynamic>>(
        'admin_lessons_started',
        params: {'p_course': courseId},
      ),
    ]);
    final c = results[0] as Map<String, dynamic>;
    final started = (results[1] as List).cast<Map<String, dynamic>>();
    int byPosition(Map<String, dynamic> a, Map<String, dynamic> b) =>
        (a['position'] as int).compareTo(b['position'] as int);
    return EditableCourse(
      draft: CourseDraft(
        id: c['id'] as String,
        title: LocalText.fromJson(c['title']),
        summary: LocalText.fromJson(c['summary']),
        category: CourseCategory.fromName(c['category'] as String?),
        difficulty: c['difficulty'] as int,
        minutes: c['estimated_minutes'] as int,
        icon: c['icon'] as String,
      ),
      published: c['is_published'] as bool,
      lessons: [
        for (final l in [
          ...(c['lessons'] as List).cast<Map<String, dynamic>>(),
        ]..sort(byPosition))
          Lesson(
            id: l['id'] as String,
            courseId: courseId,
            position: l['position'] as int,
            title: LocalText.fromJson(l['title']),
            body: LocalText.fromJson(l['body']),
            questions: [
              for (final q in [
                ...(l['quiz_questions'] as List).cast<Map<String, dynamic>>(),
              ]..sort(byPosition))
                QuizQuestion(
                  id: q['id'] as String,
                  prompt: LocalText.fromJson(q['prompt']),
                  options: [
                    for (final o in q['options'] as List) LocalText.fromJson(o),
                  ],
                  correctIndex: q['correct_index'] as int,
                  explanation: q['explanation'] == null
                      ? null
                      : LocalText.fromJson(q['explanation']),
                ),
            ],
          ),
      ],
      startedLessons: {
        for (final s in started)
          if (s['started'] == true) s['lesson_id'] as String,
      },
    );
  });

  @override
  Future<String> saveCourse(CourseDraft draft) => _guard(
    () => _client.rpc<String>(
      'admin_save_course',
      params: {
        'p_id': draft.id,
        'p_title': draft.title.byLanguage,
        'p_summary': draft.summary.byLanguage,
        'p_category': draft.category.dbName,
        'p_difficulty': draft.difficulty,
        'p_minutes': draft.minutes,
        'p_icon': draft.icon,
      },
    ),
  );

  @override
  Future<void> setCoursePublished(String courseId, {required bool published}) =>
      _guard(
        () => _client.rpc<void>(
          'admin_set_course_published',
          params: {'p_course': courseId, 'p_published': published},
        ),
      );

  @override
  Future<void> deleteCourse(String courseId) => _guard(
    () => _client.rpc<void>(
      'admin_delete_course',
      params: {'p_course': courseId},
    ),
  );

  @override
  Future<String> saveLesson(LessonDraft draft) => _guard(
    () => _client.rpc<String>(
      'admin_save_lesson',
      params: {
        'p_id': draft.id,
        'p_course': draft.courseId,
        'p_title': draft.title.byLanguage,
        'p_body': draft.body.byLanguage,
        'p_questions': [
          for (final q in draft.questions)
            {
              'prompt': q.prompt.byLanguage,
              'options': [for (final o in q.options) o.byLanguage],
              'correct_index': q.correctIndex,
              'explanation': q.explanation?.byLanguage,
            },
        ],
      },
    ),
  );

  @override
  Future<void> moveLesson(String lessonId, {required bool up}) => _guard(
    () => _client.rpc<void>(
      'admin_move_lesson',
      params: {'p_lesson': lessonId, 'p_up': up},
    ),
  );

  @override
  Future<void> deleteLesson(String lessonId) => _guard(
    () => _client.rpc<void>(
      'admin_delete_lesson',
      params: {'p_lesson': lessonId},
    ),
  );

  /// Calls the `ai` Edge Function and turns its errors into [AiException]s.
  Future<T> _ai<T>(
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) read,
  ) async {
    try {
      final res = await _client.functions.invoke('ai', body: body);
      return read(Map<String, dynamic>.from(res.data as Map));
    } on sb.FunctionException catch (e) {
      final details = e.details is Map ? e.details as Map : const {};
      final seconds = details['retry_after_seconds'];
      throw AiException(
        switch (details['error']) {
          'not_configured' => AiProblem.notConfigured,
          'no_consent' => AiProblem.noConsent,
          'rate_limited' => AiProblem.rateLimited,
          'too_long' => AiProblem.tooLong,
          'blocked' => AiProblem.blocked,
          'too_short' => AiProblem.tooShort,
          'paused' => AiProblem.paused,
          _ when e.status == 404 => AiProblem.notConfigured,
          _ => AiProblem.failed,
        },
        retryAfter: seconds is int ? Duration(seconds: seconds) : null,
        maxLength: details['max_length'] as int?,
      );
    } on AiException {
      rethrow;
    } catch (e) {
      final text = e.toString();
      final offline =
          text.contains('SocketException') ||
          text.contains('ClientException') ||
          text.contains('Failed host lookup') ||
          text.contains('XMLHttpRequest');
      throw AiException(offline ? AiProblem.offline : AiProblem.failed);
    }
  }

  /// Runs [call] and rethrows any failure as a [BackendException].
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on sb.AuthException catch (e) {
      throw BackendException(_authError(e), e.message);
    } on sb.PostgrestException catch (e) {
      throw BackendException(switch (e.code) {
        'P0002' => BackendError.pairingCodeInvalid,
        'P0001' => BackendError.tooManyAttempts,
        'BB001' => BackendError.blocked,
        'BB002' => BackendError.tooManyMessages,
        'BB003' => BackendError.messageInvalid,
        'BB004' => BackendError.notAllowed,
        'BB006' => BackendError.tooManyFriendRequests,
        'BB007' => BackendError.paused,
        'BB008' => BackendError.contentInvalid,
        'BB009' => BackendError.notOnSelf,
        'BB010' => BackendError.lastAdmin,
        'BB011' => BackendError.hasLinks,
        'BB012' => BackendError.inUse,
        'BB013' => BackendError.reasonInvalid,
        'BB014' => BackendError.malayMissing,
        _ => BackendError.unknown,
      }, e.message);
    } on BackendException {
      rethrow;
    } catch (e) {
      final text = e.toString();
      final offline =
          text.contains('SocketException') ||
          text.contains('ClientException') ||
          text.contains('Failed host lookup') ||
          text.contains('XMLHttpRequest');
      throw BackendException(
        offline ? BackendError.offline : BackendError.unknown,
        text,
      );
    }
  }

  static BackendError _authError(sb.AuthException e) {
    if (e is sb.AuthRetryableFetchException) return BackendError.offline;
    return switch (e.code) {
      'invalid_credentials' => BackendError.wrongPassword,
      'otp_disabled' || 'user_not_found' => BackendError.noAccount,
      'user_already_exists' ||
      'email_exists' ||
      'phone_exists' => BackendError.alreadyRegistered,
      'otp_expired' => BackendError.wrongCode,
      'sms_send_failed' => BackendError.smsNotSent,
      'weak_password' => BackendError.weakPassword,
      _ => BackendError.unknown,
    };
  }
}
