/// Courses, lessons, quizzes, the senior's progress and badges (Sprint 4).
/// Plain data: the rules (grading, finishing a course, awarding badges) live
/// in the database function `complete_lesson()`.
library;

/// Text stored once per language, e.g. {"en": "Scam spotter", "ms": "..."}.
/// English is always there (the database requires it), so a missing
/// translation falls back to English rather than to nothing.
class LocalText {
  const LocalText(this.byLanguage);

  factory LocalText.fromJson(Object? json) => LocalText({
    for (final e in (json as Map? ?? const {}).entries)
      e.key as String: e.value as String,
  });

  final Map<String, String> byLanguage;

  String of(String languageCode) =>
      byLanguage[languageCode] ?? byLanguage['en'] ?? '';
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });

  final String id;
  final LocalText prompt;
  final List<LocalText> options;
  final int correctIndex;

  /// Why the right answer is right; shown after every answer.
  final LocalText? explanation;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.courseId,
    required this.position,
    required this.title,
    required this.body,
    this.questions = const [],
  });

  final String id;
  final String courseId;

  /// 1, 2, 3… within the course.
  final int position;
  final LocalText title;

  /// A small part of Markdown; see `lesson_text.dart`.
  final LocalText body;
  final List<QuizQuestion> questions;
}

class Course {
  const Course({
    required this.id,
    required this.minutes,
    required this.icon,
    required this.title,
    required this.summary,
    required this.lessons,
  });

  final String id;

  /// Roughly how long the whole course takes.
  final int minutes;

  /// A Material icon name from the database, e.g. 'shield'.
  final String icon;
  final LocalText title;
  final LocalText summary;

  /// In order.
  final List<Lesson> lessons;
}

enum BadgeKind { firstLesson, course, perfectQuiz, allCourses }

class LearningBadge {
  const LearningBadge({
    required this.slug,
    required this.kind,
    required this.icon,
    required this.title,
    required this.description,
    this.courseId,
    this.earnedAt,
  });

  final String slug;
  final BadgeKind kind;
  final String icon;
  final LocalText title;

  /// How to earn it, e.g. "Finish Staying safe from scams."
  final LocalText description;
  final String? courseId;

  /// Null until the senior has earned it.
  final DateTime? earnedAt;

  bool get earned => earnedAt != null;
}

/// One finished lesson.
class LessonDone {
  const LessonDone({required this.completedAt, this.score});

  /// The first time it was finished.
  final DateTime completedAt;

  /// The best quiz score, 0–100, counting first tries only. Null for a
  /// lesson without questions.
  final int? score;
}

/// Everything the learning screens show, for the signed-in senior.
class Learning {
  const Learning({
    required this.courses,
    required this.done,
    required this.finishedCourses,
    required this.badges,
  });

  /// Published courses, in catalogue order.
  final List<Course> courses;

  /// Finished lessons by lesson id.
  final Map<String, LessonDone> done;

  /// When each finished course was finished, by course id.
  final Map<String, DateTime> finishedCourses;

  /// Every badge, earned or not, in display order.
  final List<LearningBadge> badges;
}

/// What `complete_lesson()` answers.
class LessonResult {
  const LessonResult({
    required this.right,
    required this.questions,
    required this.courseFinished,
    required this.newBadges,
    this.score,
  });

  factory LessonResult.fromJson(Map<String, dynamic> json) => LessonResult(
    score: json['score'] as int?,
    right: json['right'] as int,
    questions: json['questions'] as int,
    courseFinished: json['course_finished'] as bool,
    newBadges: [for (final s in json['new_badges'] as List) s as String],
  );

  final int? score;

  /// Questions answered right on the first try.
  final int right;
  final int questions;

  /// This lesson was the last one left in its course.
  final bool courseFinished;

  /// Slugs of badges earned just now.
  final List<String> newBadges;
}
