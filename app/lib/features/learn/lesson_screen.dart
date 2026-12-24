import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/mascot.dart';
import '../../l10n/gen/app_localizations.dart';
import 'learning_format.dart';
import 'learning_logic.dart';
import 'read_aloud.dart';

/// One lesson, large and short (G17, G18): "Read it to me" at the top, the
/// text in paragraphs and numbered steps (the one being read is shaded), then
/// one button to the questions.
class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  final String courseId;
  final String lessonId;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int? _reading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = languageOf(context);

    return LearningPage(
      builder: (context, learning) {
        final course = findCourse(learning, widget.courseId);
        final lesson = findLesson(course, widget.lessonId);
        if (course == null || lesson == null) return const LearningGone();
        final blocks = parseLessonText(lesson.body.of(lang));
        final count = lesson.questions.length;

        return AppPage(
          lead: l10n.lessonOf(lesson.position, course.lessons.length),
          title: lesson.title.of(lang),
          hero: const Mascot(MascotPose.teaching, hideWhenCrowded: true),
          children: [
            ReadAloudButton(
              // Reading starts with the title, as a person would.
              parts: [lesson.title.of(lang), for (final b in blocks) b.plain],
              onReading: (i) =>
                  setState(() => _reading = i == null || i == 0 ? null : i - 1),
            ),
            const SizedBox(height: AppTokens.gap),
            for (final (i, block) in blocks.indexed)
              LessonBlock(block, reading: _reading == i),
            const SizedBox(height: AppTokens.gap),
            OutlinedButton.icon(
              onPressed: () =>
                  context.push('/senior/learn/${course.id}/${lesson.id}/ask'),
              icon: const Icon(Icons.help_outline_rounded),
              label: Text(l10n.askAboutLesson),
            ),
            const SizedBox(height: AppTokens.gap),
            FilledButton.icon(
              onPressed: () =>
                  context.push('/senior/learn/${course.id}/${lesson.id}/quiz'),
              icon: Icon(count == 0 ? Icons.check_rounded : Icons.quiz_rounded),
              label: Text(
                count == 0 ? l10n.finishLesson : l10n.answerQuestions(count),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A paragraph or a step. The marker ("•", "1.") sits in its own column so
/// wrapped lines start under the words, not under the number.
class LessonBlock extends StatelessWidget {
  const LessonBlock(this.block, {super.key, this.reading = false});

  final TextBlock block;
  final bool reading;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final style = text.bodyLarge;
    final words = Text.rich(
      TextSpan(
        children: [
          for (final run in block.runs)
            TextSpan(
              text: run.text,
              style: run.bold ? style?.weighted(FontWeight.w700) : null,
            ),
        ],
      ),
      style: style,
    );
    final marker = block.marker;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: reading ? colors.pressedFill : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTokens.radius / 2),
      ),
      child: marker == null
          ? words
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 36 * MediaQuery.textScalerOf(context).scale(1),
                  child: Text(marker, style: style?.weighted(FontWeight.w700)),
                ),
                Expanded(child: words),
              ],
            ),
    );
  }
}
