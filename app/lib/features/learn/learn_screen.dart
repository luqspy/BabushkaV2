import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import 'learning_format.dart';
import 'learning_logic.dart';

/// The course catalogue (G1, G8): where to carry on first, then the
/// badges, then every course with its progress in words.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final lang = languageOf(context);

    return LearningPage(
      builder: (context, learning) {
        final resume = continueLearning(learning);
        final earned = learning.badges.where((b) => b.earned).length;
        return AppPage(
          title: l10n.tileLearn,
          children: [
            Text(
              l10n.learnIntro,
              style: text.bodyLarge?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: AppTokens.gap * 1.5),
            if (resume != null) ...[
              ActionCard(
                icon: Icons.play_arrow_rounded,
                fillColor: Theme.of(context).colorScheme.primary,
                topLine: l10n.continueLearning,
                title: resume.course.title.of(lang),
                description: l10n.continueNext(resume.lesson.title.of(lang)),
                onTap: () => context.push(
                  '/senior/learn/${resume.course.id}/${resume.lesson.id}',
                ),
              ),
              const SizedBox(height: AppTokens.gap),
            ],
            if (learning.badges.isNotEmpty) ...[
              ActionCard(
                icon: Icons.workspace_premium_rounded,
                tone: BadgeTone.amber,
                title: l10n.myBadges,
                description: l10n.badgesCount(earned, learning.badges.length),
                onTap: () => context.push('/senior/learn/badges'),
              ),
              const SizedBox(height: AppTokens.gap * 1.5),
            ],
            SectionHeading(l10n.coursesHeading),
            if (learning.courses.isEmpty)
              Text(
                l10n.noCourses,
                style: text.bodyLarge?.copyWith(color: colors.muted),
              ),
            for (final (i, course) in learning.courses.indexed) ...[
              Builder(
                builder: (context) {
                  final status = courseStatus(
                    context,
                    course,
                    courseProgress(learning, course),
                  );
                  return ActionCard(
                    icon: learningIcon(course.icon),
                    tone: courseTone(course, i),
                    title: course.title.of(lang),
                    status: status,
                    description: course.summary.of(lang),
                    semanticLabel: [
                      course.title.of(lang),
                      status.text,
                      course.summary.of(lang),
                    ].join('. '),
                    onTap: () => context.push('/senior/learn/${course.id}'),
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
}
