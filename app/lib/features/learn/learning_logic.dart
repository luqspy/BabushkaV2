import '../../core/backend/learning_models.dart';

// ------------------------------------------------------------- lesson text --

/// One run of text inside a block, bold or not.
typedef TextRun = ({String text, bool bold});

/// A paragraph or one list item of a lesson. Each block is read aloud on its
/// own, so the screen can show which one is being read.
class TextBlock {
  const TextBlock(this.runs, {this.marker});

  /// '•' for a bullet, '1.', '2.'… for a numbered step, null for a paragraph.
  final String? marker;
  final List<TextRun> runs;

  /// The words without formatting, for reading aloud and screen readers.
  String get plain {
    final words = runs.map((r) => r.text).join();
    return marker == null || marker == '•' ? words : '$marker $words';
  }
}

final _numbered = RegExp(r'^(\d+)\.\s+');

/// Turns lesson text into blocks. Lessons use only a small part of Markdown,
/// so this is a few lines instead of a package:
///
/// - a blank line separates paragraphs;
/// - a line starting with "- " is a bullet, "1. " a numbered step;
/// - **two stars** around words make them bold.
List<TextBlock> parseLessonText(String source) {
  final blocks = <TextBlock>[];
  final paragraph = <String>[];

  void endParagraph() {
    if (paragraph.isEmpty) return;
    blocks.add(TextBlock(_runs(paragraph.join(' '))));
    paragraph.clear();
  }

  for (final raw in source.split('\n')) {
    final line = raw.trim();
    final step = _numbered.firstMatch(line);
    if (line.isEmpty) {
      endParagraph();
    } else if (line.startsWith('- ')) {
      endParagraph();
      blocks.add(TextBlock(_runs(line.substring(2)), marker: '•'));
    } else if (step != null) {
      endParagraph();
      blocks.add(
        TextBlock(_runs(line.substring(step.end)), marker: '${step[1]}.'),
      );
    } else {
      paragraph.add(line);
    }
  }
  endParagraph();
  return blocks;
}

List<TextRun> _runs(String text) {
  final parts = text.split('**');
  return [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].isNotEmpty) (text: parts[i], bold: i.isOdd),
  ];
}

// ---------------------------------------------------------------- progress --

class CourseProgress {
  const CourseProgress({
    required this.done,
    required this.total,
    required this.finished,
    this.next,
  });

  /// Lessons finished, out of [total].
  final int done;
  final int total;

  /// Every lesson has been finished at least once.
  final bool finished;

  /// The first lesson not finished yet; null when all are.
  final Lesson? next;

  bool get started => done > 0;
}

CourseProgress courseProgress(Learning learning, Course course) {
  final done = course.lessons.where((l) => learning.done.containsKey(l.id));
  return CourseProgress(
    done: done.length,
    total: course.lessons.length,
    finished: course.lessons.isNotEmpty && done.length == course.lessons.length,
    next: course.lessons
        .where((l) => !learning.done.containsKey(l.id))
        .firstOrNull,
  );
}

/// Where to carry on: the unfinished course the senior worked on most
/// recently, and its next lesson. Null when nothing is in progress.
({Course course, Lesson lesson})? continueLearning(Learning learning) {
  ({Course course, Lesson lesson})? best;
  DateTime? latest;
  for (final course in learning.courses) {
    final progress = courseProgress(learning, course);
    if (!progress.started || progress.next == null) continue;
    final last = course.lessons
        .map((l) => learning.done[l.id]?.completedAt)
        .whereType<DateTime>()
        .reduce((a, b) => a.isAfter(b) ? a : b);
    if (latest == null || last.isAfter(latest)) {
      latest = last;
      best = (course: course, lesson: progress.next!);
    }
  }
  return best;
}

/// The lesson after [lesson] in its course, or null after the last one.
Lesson? lessonAfter(Course course, Lesson lesson) {
  final i = course.lessons.indexWhere((l) => l.id == lesson.id);
  return i < 0 || i + 1 >= course.lessons.length ? null : course.lessons[i + 1];
}

Course? findCourse(Learning learning, String courseId) =>
    learning.courses.where((c) => c.id == courseId).firstOrNull;

Lesson? findLesson(Course? course, String lessonId) =>
    course?.lessons.where((l) => l.id == lessonId).firstOrNull;
