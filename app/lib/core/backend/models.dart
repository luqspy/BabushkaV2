import 'package:flutter/foundation.dart';

import '../models/user_role.dart';

/// The signed-in person's profile (`public.profiles`).
@immutable
class Profile {
  const Profile({
    required this.id,
    required this.role,
    required this.fullName,
    this.phone,
    this.email,
    this.isSuspended = false,
  });

  final String id;
  final UserRole role;
  final String fullName;
  final String? phone;
  final String? email;

  /// Paused by an admin (Sprint 7): groups, friends and the AI friend are
  /// closed; SOS, check-in, medicines and family chat still work.
  final bool isSuspended;
}

/// What a new account starts with. Sent as sign-up metadata; the database
/// trigger `handle_new_user` copies it into `profiles` and refuses "admin".
@immutable
class SignUpDetails {
  const SignUpDetails({
    required this.role,
    required this.fullName,
    required this.locale,
  });

  final UserRole role;
  final String fullName;
  final String locale;
}

/// Mirrors `public.consent_type`.
enum ConsentType {
  terms,
  locationSharing('location_sharing'),
  healthSharing('health_sharing'),
  aiChat('ai_chat'),

  /// Keeping notes of what she talks about (Sprint 5.6).
  memoryNotes('memory_notes');

  const ConsentType([this.dbName]);

  final String? dbName;

  String get value => dbName ?? name;
}

/// A short-lived code a senior shows to a family member.
@immutable
class PairingCode {
  const PairingCode({required this.code, required this.expiresAt});

  final String code;
  final DateTime expiresAt;

  /// "482913" → "482 913", easier to read aloud and copy.
  String get grouped => '${code.substring(0, 3)} ${code.substring(3)}';
}

/// One senior–caregiver link (`public.senior_caregivers`), seen from either
/// side. [otherName] and [otherPhone] are the person on the other end.
@immutable
class Link {
  const Link({
    required this.seniorId,
    required this.caregiverId,
    required this.otherName,
    this.otherPhone,
    this.relationship,
    this.canViewHealth = true,
    this.canViewLocation = false,
    this.canReceiveAlerts = true,
  });

  final String seniorId;
  final String caregiverId;
  final String otherName;
  final String? otherPhone;
  final String? relationship;
  final bool canViewHealth;
  final bool canViewLocation;
  final bool canReceiveAlerts;

  Link copyWith({
    bool? canViewHealth,
    bool? canViewLocation,
    bool? canReceiveAlerts,
  }) => Link(
    seniorId: seniorId,
    caregiverId: caregiverId,
    otherName: otherName,
    otherPhone: otherPhone,
    relationship: relationship,
    canViewHealth: canViewHealth ?? this.canViewHealth,
    canViewLocation: canViewLocation ?? this.canViewLocation,
    canReceiveAlerts: canReceiveAlerts ?? this.canReceiveAlerts,
  );
}

/// Why a backend call failed, in terms the screens can explain.
enum BackendError {
  /// Email or password is wrong.
  wrongPassword,

  /// No account uses this phone number or email.
  noAccount,

  /// An account already uses this phone number or email.
  alreadyRegistered,

  /// The SMS code is wrong or has expired.
  wrongCode,

  /// The SMS could not be sent (no SMS provider in the demo).
  smsNotSent,

  /// The pairing code is wrong, used or expired.
  pairingCodeInvalid,

  /// Too many pairing attempts in the last hour.
  tooManyAttempts,

  /// The password is too short or too common.
  weakPassword,

  /// One of the two people blocked the other, or she may not post in
  /// channels (Sprint 6).
  blocked,

  /// More than 30 messages in a minute.
  tooManyMessages,

  /// A message with no words, or more than 1,000 characters.
  messageInvalid,

  /// Messaging someone who is not (or no longer) linked family or a friend.
  notAllowed,

  /// More than 10 friend requests in a day (Sprint 6.1).
  tooManyFriendRequests,

  /// Her account is paused by an admin (Sprint 7).
  paused,

  /// Admin: course text breaks a rule (missing English, too long, a quiz
  /// answer that isn't one of its options).
  contentInvalid,

  /// Admin: Malay text is missing, so the course can't be published.
  malayMissing,

  /// Admin: not on your own account.
  notOnSelf,

  /// Admin: the last admin can't be removed.
  lastAdmin,

  /// Admin: linked to family or friends, so the role can't change.
  hasLinks,

  /// Admin: people have started this course or lesson.
  inUse,

  /// Admin: the reason needs 5 to 300 characters.
  reasonInvalid,

  /// No connection to the server.
  offline,
  unknown,
}

class BackendException implements Exception {
  const BackendException(this.error, [this.detail]);

  final BackendError error;
  final String? detail;

  @override
  String toString() => 'BackendException($error, $detail)';
}
