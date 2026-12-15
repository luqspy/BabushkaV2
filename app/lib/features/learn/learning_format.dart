import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/learning_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import 'learning_logic.dart';
import 'learning_providers.dart';

/// The icon named in the database (courses.icon, badges.icon). Unknown names
/// get a book, so an admin typo never leaves a blank space.
IconData learningIcon(String name) => switch (name) {
  'smartphone' => Icons.smartphone_rounded,
  'shield' => Icons.shield_rounded,
  'chat' => Icons.chat_rounded,
  'account_balance' => Icons.account_balance_rounded,
  'local_taxi' => Icons.local_taxi_rounded,
  'shopping_basket' => Icons.shopping_basket_rounded,
  'directions_walk' => Icons.directions_walk_rounded,
  'star' => Icons.star_rounded,
  'workspace_premium' => Icons.workspace_premium_rounded,
  _ => Icons.menu_book_rounded,
};

/// Scam safety is amber, like the scam checker on the home screen (a
/// warning topic); the rest share the calm tones in turn.
BadgeTone courseTone(Course course, int index) => course.icon == 'shield'
    ? BadgeTone.amber
    : const [BadgeTone.teal, BadgeTone.sky, BadgeTone.lilac][index % 3];

/// The app's language, which is also the language lessons are shown in.
String languageOf(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

/// "Not started · about 15 minutes", "2 of 4 lessons done" or "✓ Finished".
StatusLabel courseStatus(
  BuildContext context,
  Course course,
  CourseProgress p,
) {
  final l10n = AppLocalizations.of(context);
  final colors = BabushkaColors.of(context);
  if (p.finished) {
    return StatusLabel(
      icon: Icons.check_circle_rounded,
      text: l10n.courseFinished,
      color: colors.success,
    );
  }
  if (p.started) {
    return StatusLabel(
      icon: Icons.timelapse_rounded,
      text: l10n.lessonsDone(p.done, p.total),
      color: Theme.of(context).colorScheme.primary,
    );
  }
  return StatusLabel(
    icon: Icons.schedule_rounded,
    text: l10n.courseNotStarted(course.minutes),
    color: colors.muted,
  );
}

/// How many questions of [lesson] were right first time in the best try.
int rightFirstTime(Lesson lesson, LessonDone done) =>
    ((done.score ?? 0) * lesson.questions.length / 100).round();

/// A heading inside a page, announced as one by screen readers.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

/// Loads the courses and progress, then builds the page. While loading it
/// shows a spinner, and on failure the reason with "Try again". A reload
/// (after a lesson) keeps showing the last data instead of a spinner.
class LearningPage extends ConsumerWidget {
  const LearningPage({super.key, required this.builder});

  final Widget Function(BuildContext context, Learning learning) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(learningProvider)) {
      AsyncValue(:final value?) => builder(context, value),
      AsyncValue(:final error?) => AppPage(
        title: l10n.tileLearn,
        children: [
          ErrorPanel(errorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(learningProvider),
            child: Text(l10n.tryAgain),
          ),
        ],
      ),
      _ => AppPage(
        title: l10n.tileLearn,
        children: const [Center(child: CircularProgressIndicator())],
      ),
    };
  }
}

/// Shown when a course or lesson was unpublished or removed while open.
class LearningGone extends StatelessWidget {
  const LearningGone({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.tileLearn,
      children: [ErrorPanel(l10n.lessonGone)],
    );
  }
}
