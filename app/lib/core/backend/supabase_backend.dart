import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/user_role.dart';
import 'backend.dart';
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
