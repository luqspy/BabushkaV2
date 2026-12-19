import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/learning_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import 'learning_format.dart';
import 'learning_logic.dart';
import 'learning_providers.dart';
import 'read_aloud.dart';

/// A lesson's questions, one per screen, then the result.
///
/// Nobody fails: after a wrong answer the explanation shows and the senior
/// tries another option until they find the right one. Only the first answer
/// to each question is sent, and the server works out the score from it.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.courseId, required this.lessonId});

  final String courseId;
  final String lessonId;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _index = 0;
  final List<int> _firstAnswers = [];

  /// Options tried on the current question.
  final Set<int> _tried = {};
  bool _saving = false;
  Object? _error;
  LessonResult? _result;

  /// The explanation and the next button under the answers.
  final _feedbackKey = GlobalKey();

  /// Scrolls just enough for the explanation (and the button after it) to be
  /// on screen, so nobody has to look for what happened (G10).
  Future<void> _showFeedback() async {
    await WidgetsBinding.instance.endOfFrame;
    final context = _feedbackKey.currentContext;
    if (context == null || !context.mounted) return;
    await Scrollable.ensureVisible(
      context,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _submit(Lesson lesson) async {
    final backend = ref.read(backendProvider);
    if (backend == null || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final result = await backend.completeLesson(lesson.id, _firstAnswers);
      ref.invalidate(learningProvider);
      if (!mounted) return;
      setState(() => _result = result);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _answer(QuizQuestion question, int option) {
    if (_tried.contains(question.correctIndex) || _tried.contains(option)) {
      return;
    }
    final right = option == question.correctIndex;
    if (right) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    setState(() {
      if (_tried.isEmpty) _firstAnswers.add(option);
      _tried.add(option);
    });
    _showFeedback();
  }

  void _next() => setState(() {
    _index++;
    _tried.clear();
  });

  @override
  Widget build(BuildContext context) {
    return LearningPage(
      builder: (context, learning) {
        final course = findCourse(learning, widget.courseId);
        final lesson = findLesson(course, widget.lessonId);
        if (course == null || lesson == null) return const LearningGone();
        final result = _result;
        if (result != null) {
          return _ResultView(
            learning: learning,
            course: course,
            lesson: lesson,
            result: result,
          );
        }
        if (lesson.questions.isEmpty) return _finishPage(context, lesson);
        return _questionPage(context, lesson, lesson.questions[_index]);
      },
    );
  }

  /// A lesson without questions: one button to mark it done.
  Widget _finishPage(BuildContext context, Lesson lesson) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: lesson.title.of(languageOf(context)),
      children: [
        if (_error != null) ...[
          ErrorPanel(errorText(l10n, _error)),
          const SizedBox(height: AppTokens.gap),
        ],
        BusyButton(
          label: l10n.finishLesson,
          busyLabel: l10n.saving,
          busy: _saving,
          icon: Icons.check_rounded,
          onPressed: () => _submit(lesson),
        ),
      ],
    );
  }

  Widget _questionPage(
    BuildContext context,
    Lesson lesson,
    QuizQuestion question,
  ) {
    final l10n = AppLocalizations.of(context);
    final lang = languageOf(context);
    final solved = _tried.contains(question.correctIndex);
    final last = _index == lesson.questions.length - 1;
    final options = [for (final o in question.options) o.of(lang)];

    return AppPage(
      // A new key per question resets scrolling and the read-aloud button.
      key: ValueKey(question.id),
      lead: l10n.questionOf(_index + 1, lesson.questions.length),
      title: question.prompt.of(lang),
      children: [
        ReadAloudButton(
          parts: [
            question.prompt.of(lang),
            for (final (i, o) in options.indexed) '${i + 1}. $o',
          ],
          explainMissing: false,
        ),
        const SizedBox(height: AppTokens.gap),
        for (final (i, option) in options.indexed) ...[
          _AnswerCard(
            label: option,
            state: !_tried.contains(i)
                ? _AnswerState.open
                : i == question.correctIndex
                ? _AnswerState.right
                : _AnswerState.wrong,
            onTap: solved ? null : () => _answer(question, i),
          ),
          const SizedBox(height: 12),
        ],
        if (_tried.isNotEmpty)
          // One block, so it can be scrolled into view as a whole.
          Column(
            key: _feedbackKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 4),
              // Kuro cheers a right answer and kindly encourages another try.
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Mascot(
                  solved ? MascotPose.happy : MascotPose.encourage,
                  size: Mascot.inlineSize,
                  hideWhenCrowded: true,
                ),
              ),
              const SizedBox(height: 8),
              InfoPanel(
                icon: solved
                    ? Icons.check_circle_rounded
                    : Icons.lightbulb_rounded,
                tone: solved ? BadgeTone.teal : BadgeTone.amber,
                title: solved ? l10n.quizRight : l10n.quizWrong,
                body: question.explanation?.of(lang) ?? '',
              ),
              const SizedBox(height: AppTokens.gap),
              if (_error != null) ...[
                ErrorPanel(errorText(l10n, _error)),
                const SizedBox(height: AppTokens.gap),
              ],
              if (solved)
                last
                    ? BusyButton(
                        label: l10n.finishQuiz,
                        busyLabel: l10n.saving,
                        busy: _saving,
                        icon: Icons.check_rounded,
                        onPressed: () => _submit(lesson),
                      )
                    : FilledButton.icon(
                        onPressed: _next,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text(l10n.nextQuestion),
                      ),
            ],
          ),
      ],
    );
  }
}

enum _AnswerState { open, right, wrong }

/// An answer, as a large card. Once tried it says what it was in words and
/// with an icon, not only in colour (G16): "✓ Right answer" or "✗ Not this one".
class _AnswerCard extends StatelessWidget {
  const _AnswerCard({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _AnswerState state;

  /// Null once the question is answered: the cards stay readable but can no
  /// longer be changed.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final right = state == _AnswerState.right;
    final onFill = right ? Colors.white : null;
    final note = switch (state) {
      _AnswerState.open => null,
      _AnswerState.right => l10n.quizRightAnswer,
      _AnswerState.wrong => l10n.quizNotThis,
    };
    final warn = colors.badgeIcons[BadgeTone.amber]!;

    return TappableCard(
      onTap: onTap ?? () {},
      fillColor: right ? colors.success : null,
      radius: 28,
      semanticLabel: [label, ?note].join('. '),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: right ? Colors.white : Colors.transparent,
              shape: BoxShape.circle,
              border: switch (state) {
                _AnswerState.open => Border.all(
                  color: colors.interactiveBorder,
                  width: 2,
                ),
                _AnswerState.wrong => Border.all(color: warn, width: 2),
                _AnswerState.right => null,
              },
            ),
            child: switch (state) {
              _AnswerState.open => null,
              _AnswerState.right => Icon(
                Icons.check_rounded,
                size: 24,
                color: colors.success,
              ),
              _AnswerState.wrong => Icon(
                Icons.close_rounded,
                size: 24,
                color: warn,
              ),
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.titleMedium?.copyWith(color: onFill)),
                if (note != null)
                  Text(
                    note,
                    style: text.labelLarge
                        ?.weighted(FontWeight.w600)
                        .copyWith(color: onFill ?? warn),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// After the last question: the score in words, a finished course, any new
/// badge, and the obvious next step.
class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.learning,
    required this.course,
    required this.lesson,
    required this.result,
  });

  final Learning learning;
  final Course course;
  final Lesson lesson;
  final LessonResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = languageOf(context);
    final next = lessonAfter(course, lesson);
    final summary = result.questions == 0
        ? l10n.resultNoQuiz
        : result.right == result.questions
        ? l10n.resultAllRight
        : l10n.resultRight(result.right, result.questions);
    final badges = [
      for (final slug in result.newBadges)
        ?learning.badges.where((b) => b.slug == slug).firstOrNull,
    ];

    return AppPage(
      lead: course.title.of(lang),
      title: l10n.lessonFinished,
      hero: const Mascot(MascotPose.happy, hideWhenCrowded: true),
      children: [
        Text(summary, style: text.bodyLarge),
        const SizedBox(height: AppTokens.gap),
        if (result.courseFinished) ...[
          InfoPanel(
            icon: Icons.check_circle_rounded,
            tone: BadgeTone.teal,
            body: l10n.courseFinishedNote(course.title.of(lang)),
          ),
          const SizedBox(height: AppTokens.gap),
        ],
        for (final badge in badges) ...[
          InfoPanel(
            icon: learningIcon(badge.icon),
            tone: BadgeTone.amber,
            title: l10n.newBadge(badge.title.of(lang)),
            body: badge.description.of(lang),
          ),
          const SizedBox(height: AppTokens.gap),
        ],
        const SizedBox(height: AppTokens.gap * 0.5),
        if (next != null) ...[
          FilledButton.icon(
            onPressed: () =>
                context.go('/senior/learn/${course.id}/${next.id}'),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(l10n.nextLesson),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => context.go('/senior/learn/${course.id}'),
            child: Text(l10n.backToCourse),
          ),
        ] else ...[
          FilledButton(
            onPressed: () => context.go('/senior/learn'),
            child: Text(l10n.backToCourses),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => context.go('/senior/learn/${course.id}'),
            child: Text(l10n.backToCourse),
          ),
        ],
      ],
    );
  }
}
