import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/user_role.dart';
import 'backend.dart';
import 'health_models.dart';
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
        .select('id, role, full_name, phone')
        .eq('id', user.id)
        .single();
    return Profile(
      id: row['id'] as String,
      role: UserRole.fromName(row['role'] as String),
      fullName: row['full_name'] as String,
      phone: row['phone'] as String?,
      email: user.email,
    );
  });

  @override
  Future<bool> hasAcceptedTerms() => _guard(() async {
    final rows = await _client
        .from('consents')
        .select('granted')
        .eq('user_id', currentUserId!)
        .eq('consent_type', ConsentType.terms.value)
        .order('created_at', ascending: false)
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
    ]);
    final [meds, doses, checkIns, settings, sos] = results;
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
            ),
    );
  });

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
  Future<String> raiseSos() =>
      _guard(() async => await _client.rpc('raise_sos') as String);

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

  static var _channelCount = 0;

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
