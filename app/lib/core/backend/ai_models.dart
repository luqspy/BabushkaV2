// Sprint 5: the AI companion, scam checker and course helper, and the
// "may need support" alert caregivers get when a chat sounds like a crisis.

/// Why an AI request did not get an answer.
enum AiProblem {
  /// No AI key is set on the server yet.
  notConfigured,

  /// The senior has not agreed to the AI notice (or took it back).
  noConsent,

  /// Too many requests: wait [AiException.retryAfter].
  rateLimited,

  /// The text is longer than [AiException.maxLength].
  tooLong,

  /// The AI would not answer this (its own safety filter).
  blocked,

  /// No connection.
  offline,

  /// Anything else: the AI service failed or gave an unusable answer.
  failed,
}

class AiException implements Exception {
  const AiException(this.problem, {this.retryAfter, this.maxLength});

  final AiProblem problem;
  final Duration? retryAfter;
  final int? maxLength;

  @override
  String toString() => 'AiException($problem)';
}

/// One message in the companion chat.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.fromSenior,
    required this.text,
    required this.at,
  });

  final int id;
  final bool fromSenior;
  final String text;
  final DateTime at;
}

/// An answer from the companion or the course helper.
class AiReply {
  const AiReply({
    required this.text,
    this.support = false,
    this.alerted = const [],
    this.masked = false,
  });

  factory AiReply.fromJson(Map<String, dynamic> json) => AiReply(
    text: (json['reply'] ?? json['answer']) as String,
    support: json['support'] == true,
    alerted: [
      for (final n in json['alerted'] as List? ?? const []) n as String,
    ],
    masked: json['masked'] == true,
  );

  final String text;

  /// The words sounded like a crisis: show the support numbers.
  final bool support;

  /// Caregivers told that the senior may need support.
  final List<String> alerted;

  /// An IC or card number was hidden before the text was sent.
  final bool masked;
}

enum ScamVerdict {
  likelyScam('likely_scam'),
  suspicious('suspicious'),
  noClearSigns('no_clear_signs');

  const ScamVerdict(this.dbName);

  final String dbName;

  static ScamVerdict fromName(String name) =>
      values.firstWhere((v) => v.dbName == name);
}

class ScamResult {
  const ScamResult({
    required this.verdict,
    required this.reasons,
    required this.advice,
    this.masked = false,
  });

  factory ScamResult.fromJson(Map<String, dynamic> json) => ScamResult(
    verdict: ScamVerdict.fromName(json['verdict'] as String),
    reasons: [
      for (final r in json['reasons'] as List? ?? const []) r as String,
    ],
    advice: json['advice'] as String? ?? '',
    masked: json['masked'] == true,
  );

  final ScamVerdict verdict;
  final List<String> reasons;
  final String advice;
  final bool masked;
}

/// A question to the course helper and its answer (kept on the phone only).
class HelperTurn {
  const HelperTurn({required this.question, required this.answer});

  final String question;
  final AiReply answer;
}

/// Raised when a senior's companion chat sounded like a crisis. Caregivers
/// see when, never what was said.
class SupportAlert {
  const SupportAlert({
    required this.id,
    required this.seniorId,
    required this.createdAt,
  });

  final String id;
  final String seniorId;
  final DateTime createdAt;
}
