import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/learning_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import 'learning_format.dart';
import 'learning_logic.dart';

/// One course: what it covers, how far the senior is, one button for the
/// obvious next step, then every lesson. Every lesson can be opened at any
/// time (to read again or skip ahead); none is locked.
class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = languageOf(context);

    return LearningPage(
      builder: (context, learning) {
        final course = findCourse(learning, courseId);
        if (course == null || course.lessons.isEmpty) {
          return const LearningGone();
        }
        final progress = courseProgress(learning, course);
        final status = courseStatus(context, course, progress);
        final (label, target) = switch (progress) {
          CourseProgress(finished: true) => (
            l10n.readAgain,
            course.lessons.first,
          ),
          CourseProgress(started: true, :final next?) => (
            l10n.continueWith(next.title.of(lang)),
            next,
          ),
          _ => (l10n.startCourse, course.lessons.first),
        };
        void open(Lesson lesson) =>
            context.push('/senior/learn/${course.id}/${lesson.id}');

        return AppPage(
          lead: l10n.courseLead,
          title: course.title.of(lang),
          children: [
            Text(course.summary.of(lang), style: text.bodyLarge),
            const SizedBox(height: AppTokens.gap),
            Semantics(container: true, child: status),
            const SizedBox(height: AppTokens.gap),
            FilledButton.icon(
              onPressed: () => open(target),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(label),
            ),
            const SizedBox(height: AppTokens.gap * 1.5),
            SectionHeading(l10n.lessonsHeading),
            for (final lesson in course.lessons) ...[
              Builder(
                builder: (context) {
                  final lessonStatus = _lessonStatus(
                    context,
                    lesson,
                    learning.done[lesson.id],
                    upNext: progress.next?.id == lesson.id,
                  );
                  final topLine = l10n.lessonOf(
                    lesson.position,
                    course.lessons.length,
                  );
                  return ActionCard(
                    icon: learning.done.containsKey(lesson.id)
                        ? Icons.check_circle_rounded
                        : Icons.menu_book_rounded,
                    tone: learning.done.containsKey(lesson.id)
                        ? BadgeTone.teal
                        : BadgeTone.neutral,
                    topLine: topLine,
                    title: lesson.title.of(lang),
                    status: lessonStatus,
                    semanticLabel: [
                      topLine,
                      lesson.title.of(lang),
                      lessonStatus.text,
                    ].join('. '),
                    onTap: () => open(lesson),
                  );
                },
              ),
              const SizedBox(height: AppTokens.gap),
            ],
          ],
        );
      },
    );
  }

  StatusLabel _lessonStatus(
    BuildContext context,
    Lesson lesson,
    LessonDone? done, {
    required bool upNext,
  }) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    if (done != null) {
      return StatusLabel(
        icon: Icons.check_rounded,
        text: lesson.questions.isEmpty
            ? l10n.lessonDone
            : l10n.lessonDoneScore(
                rightFirstTime(lesson, done),
                lesson.questions.length,
              ),
        color: colors.success,
      );
    }
    if (upNext) {
      return StatusLabel(
        icon: Icons.arrow_forward_rounded,
        text: l10n.lessonUpNext,
        color: Theme.of(context).colorScheme.primary,
      );
    }
    return StatusLabel(
      icon: Icons.radio_button_unchecked_rounded,
      text: l10n.lessonNotYet,
      color: colors.muted,
    );
  }
}
