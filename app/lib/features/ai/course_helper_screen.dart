import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/ai_models.dart';
import '../../core/backend/backend.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/mascot.dart';
import '../../l10n/gen/app_localizations.dart';
import '../learn/learning_format.dart';
import '../learn/learning_logic.dart';
import '../learn/read_aloud.dart';
import 'ai_shared.dart';

/// "Ask about this lesson": questions answered by AI from the lesson's own
/// text. The questions stay on the phone; leaving the page forgets them.
class CourseHelperScreen extends StatelessWidget {
  const CourseHelperScreen({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  final String courseId;
  final String lessonId;

  @override
  Widget build(BuildContext context) => AiConsentGate(
    title: AppLocalizations.of(context).helperTitle,
    child: LearningPage(
      builder: (context, learning) {
        final course = findCourse(learning, courseId);
        final lesson = findLesson(course, lessonId);
        if (course == null || lesson == null) return const LearningGone();
        return _Helper(
          lessonId: lesson.id,
          lessonTitle: lesson.title.of(languageOf(context)),
        );
      },
    ),
  );
}

class _Helper extends ConsumerStatefulWidget {
  const _Helper({required this.lessonId, required this.lessonTitle});

  final String lessonId;
  final String lessonTitle;

  @override
  ConsumerState<_Helper> createState() => _HelperState();
}

class _HelperState extends ConsumerState<_Helper> {
  final _controller = TextEditingController();
  final _composerKey = GlobalKey();
  final _turns = <HelperTurn>[];
  String? _pending;
  Object? _error;
  String? _problem;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _showComposer() async {
    await WidgetsBinding.instance.endOfFrame;
    final context = _composerKey.currentContext;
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

  Future<void> _ask() async {
    final l10n = AppLocalizations.of(context);
    final question = _controller.text.trim();
    if (_pending != null) return;
    if (question.isEmpty) {
      setState(() => _problem = l10n.questionEmpty);
      return;
    }
    final language = languageOf(context);
    setState(() {
      _pending = question;
      _problem = null;
      _error = null;
      _controller.clear();
    });
    _showComposer();
    try {
      final answer = await ref
          .read(backendProvider)!
          .askCourseHelper(
            widget.lessonId,
            question,
            // The last three questions are enough to follow the thread.
            history: _turns.length > 3
                ? _turns.sublist(_turns.length - 3)
                : List.of(_turns),
            language: language,
          );
      if (!mounted) return;
      setState(() {
        _turns.add(HelperTurn(question: question, answer: answer));
        _pending = null;
      });
    } catch (e) {
      if (!mounted) return;
      if (e case AiException(problem: AiProblem.noConsent)) {
        ref.invalidate(aiConsentProvider);
      }
      setState(() {
        _pending = null;
        _error = e;
        _controller.text = question;
      });
    }
    _showComposer();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return AppPage(
      title: l10n.helperTitle,
      hero: const Mascot(MascotPose.idle, hideWhenCrowded: true),
      children: [
        Text(l10n.helperIntro(widget.lessonTitle), style: text.bodyLarge),
        const SizedBox(height: AppTokens.gap * 1.5),
        for (final (i, turn) in _turns.indexed) ...[
          _Question(turn.question),
          const SizedBox(height: 12),
          _Answer(turn.answer, readAloud: i == _turns.length - 1),
          const SizedBox(height: AppTokens.gap * 1.5),
        ],
        if (_pending case final pending?) ...[
          _Question(pending),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                const Mascot(MascotPose.thinking, size: Mascot.inlineSize),
                const SizedBox(width: 12),
                const SizedBox.square(
                  dimension: 28,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.aiThinking, style: text.bodyLarge)),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.gap),
        ],
        if (_error case final error?) ...[
          ErrorPanel(aiErrorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
        ],
        Composer(
          key: _composerKey,
          controller: _controller,
          label: l10n.questionLabel,
          hint: l10n.questionExample,
          button: l10n.ask,
          icon: Icons.help_outline_rounded,
          busy: _pending != null,
          busyText: l10n.aiThinking,
          problem: _problem,
          onSubmit: _ask,
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        OutlinedButton.icon(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          label: Text(l10n.backToLesson),
        ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question(this.question);

  final String question;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final style = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(left: AppTokens.gap * 2),
      padding: const EdgeInsets.all(AppTokens.gap),
      decoration: BoxDecoration(
        color: colors.panelFill(BadgeTone.teal),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Semantics(
        container: true,
        label: '${l10n.youAsked}: $question',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.youAsked,
              style: style.bodyMedium?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: 4),
            Text(question, style: style.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer(this.answer, {required this.readAloud});

  final AiReply answer;
  final bool readAloud;

  @override
  Widget build(BuildContext context) {
    final colors = BabushkaColors.of(context);
    final style = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppTokens.gap),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppTokens.radius),
            border: Border.all(
              color: colors.divider,
              width: AppTokens.borderWidth,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(answer.text, style: style.bodyLarge),
              if (readAloud) ...[
                const SizedBox(height: 12),
                ReadAloudButton(parts: [answer.text], explainMissing: false),
              ],
            ],
          ),
        ),
        if (answer.support) ...[
          const SizedBox(height: AppTokens.gap),
          SupportPanel(alerted: answer.alerted),
        ],
        if (answer.masked) ...[
          const SizedBox(height: AppTokens.gap),
          const MaskedNote(),
        ],
      ],
    );
  }
}
