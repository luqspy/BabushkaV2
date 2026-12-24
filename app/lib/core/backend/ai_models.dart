import 'dart:math' as math;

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

  /// Memory book: she has not told enough yet to make a story.
  tooShort,

  /// Her account is paused by an admin (Sprint 7).
  paused,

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
    this.nudge,
  });

  factory AiReply.fromJson(Map<String, dynamic> json) => AiReply(
    text: (json['reply'] ?? json['answer']) as String,
    support: json['support'] == true,
    alerted: [
      for (final n in json['alerted'] as List? ?? const []) n as String,
    ],
    masked: json['masked'] == true,
    nudge: switch (json['nudge']) {
      final Map<String, dynamic> n => Nudge(
        caregiverId: n['caregiver_id'] as String?,
        name: n['name'] as String?,
      ),
      _ => null,
    },
  );

  final String text;

  /// The words sounded like a crisis: show the support numbers.
  final bool support;

  /// Caregivers told that the senior may need support.
  final List<String> alerted;

  /// An IC or card number was hidden before the text was sent.
  final bool masked;

  /// Sprint 5.5: suggest getting in touch with family (at most once a day).
  final Nudge? nudge;
}

/// "Would you like to call Aminah?" after she says she misses someone or
/// feels lonely. [caregiverId] is a linked family member, or null when she
/// has nobody linked yet.
class Nudge {
  const Nudge({this.caregiverId, this.name});

  final String? caregiverId;
  final String? name;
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

// ------------------------------------------------------------ Sprint 5.5 --
// Memory book: guided life-story conversations with the AI friend, kept as
// stories the senior can share with chosen family members.

enum MemoryTopic {
  childhood,
  school,
  wedding,
  work,
  festivals,
  food,
  other;

  static MemoryTopic fromName(String name) =>
      values.firstWhere((t) => t.name == name, orElse: () => other);
}

/// One turn of a memory conversation (kept on the phone until she saves).
class MemoryTurn {
  const MemoryTurn({required this.fromSenior, required this.text});

  final bool fromSenior;
  final String text;
}

/// A story the AI wrote from the conversation, before she saves it.
class StoryDraft {
  const StoryDraft({required this.title, required this.body});

  final String title;
  final String body;
}

/// A saved story in the senior's memory book.
class MemoryStory {
  const MemoryStory({
    required this.id,
    required this.topic,
    required this.title,
    required this.body,
    required this.createdAt,
    this.sharedWith = const {},
    this.heartsFrom = const [],
  });

  final String id;
  final MemoryTopic topic;
  final String title;
  final String body;
  final DateTime createdAt;

  /// Caregiver ids who may read it.
  final Set<String> sharedWith;

  /// Names of family members who sent a heart.
  final List<String> heartsFrom;
}

/// A story a senior shared with the signed-in family member.
class SharedStory {
  const SharedStory({
    required this.id,
    required this.seniorId,
    required this.topic,
    required this.title,
    required this.body,
    required this.sharedAt,
    this.seen = false,
    this.hearted = false,
  });

  final String id;
  final String seniorId;
  final MemoryTopic topic;
  final String title;
  final String body;
  final DateTime sharedAt;
  final bool seen;
  final bool hearted;
}

// ------------------------------------------------------------ Sprint 5.6 --

/// Where a memory conversation starts from: a subject from her memory notes
/// ([about]), or a saved [story] she wants to remember more about.
class MemoryStart {
  const MemoryStart({this.about, this.story});

  final String? about;
  final MemoryStory? story;

  bool get isRevisit => story != null;
}

/// What a topic note is about.
enum NoteKind {
  person,
  place,
  theme,
  phrase;

  static NoteKind fromName(String name) =>
      values.firstWhere((k) => k.name == name, orElse: () => phrase);
}

/// Something she often talks about, found by fixed rules (no AI) in her
/// messages to the AI friend. Only she sees it.
class TopicNote {
  const TopicNote({
    required this.id,
    required this.key,
    required this.kind,
    required this.label,
    required this.mentions,
    required this.score,
    required this.lastAt,
  });

  final int id;

  /// e.g. "theme:cooking", "place:muar".
  final String key;
  final NoteKind kind;

  /// Her own word or name; for themes, the theme's id (shown translated).
  final String label;

  /// Separate messages that mentioned it.
  final int mentions;

  /// The score as it was at [lastAt].
  final double score;
  final DateTime lastAt;

  /// The score now: halved for every 30 days since it was last mentioned.
  double scoreAt(DateTime now) {
    final days = now.difference(lastAt).inMinutes / (60 * 24);
    return score * math.pow(0.5, math.max(0, days) / 30);
  }
}

/// The kinds of life event the rules notice.
enum LifeEventType {
  marriage,
  birth,
  moved,
  work,
  retired,
  school,
  loss,
  festival;

  static LifeEventType? fromName(String name) =>
      values.where((t) => t.name == name).firstOrNull;

  /// The memory book topic a story about this event belongs to.
  MemoryTopic get topic => switch (this) {
    marriage => MemoryTopic.wedding,
    work || retired => MemoryTopic.work,
    school => MemoryTopic.school,
    festival => MemoryTopic.festivals,
    birth || moved || loss => MemoryTopic.other,
  };
}

/// A life event she mentioned, with a short quote of her own words.
class LifeEventNote {
  const LifeEventNote({
    required this.id,
    required this.type,
    required this.quote,
    required this.lastAt,
    this.year,
    this.age,
  });

  final int id;
  final LifeEventType type;
  final int? year;
  final int? age;
  final String quote;
  final DateTime lastAt;
}

/// Her memory notes, as shown in the memory book.
class MemoryNotes {
  const MemoryNotes({required this.topics, required this.events});

  static const empty = MemoryNotes(topics: [], events: []);

  /// A topic is shown once it came up in at least this many messages.
  static const minMentions = 2;

  /// At most this many topics are shown.
  static const maxShown = 10;

  final List<TopicNote> topics;
  final List<LifeEventNote> events;

  /// The topics to show: mentioned at least twice, strongest first.
  List<TopicNote> shownTopics(DateTime now) {
    final shown = [
      for (final t in topics)
        if (t.mentions >= minMentions) t,
    ]..sort((a, b) => b.scoreAt(now).compareTo(a.scoreAt(now)));
    return shown.take(maxShown).toList();
  }

  /// Events in the order they happened (those without a year last).
  List<LifeEventNote> get shownEvents => [...events]
    ..sort((a, b) {
      if (a.year != null && b.year != null) return a.year!.compareTo(b.year!);
      if (a.year != null) return -1;
      if (b.year != null) return 1;
      return a.lastAt.compareTo(b.lastAt);
    });

  bool get isEmpty => topics.isEmpty && events.isEmpty;
}
