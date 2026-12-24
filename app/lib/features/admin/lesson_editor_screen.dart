import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/admin_models.dart';
import '../../core/backend/backend.dart';
import '../../core/backend/learning_models.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../learn/learning_logic.dart';
import '../learn/lesson_screen.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';
import 'bilingual_field.dart';

class _QuestionForm {
  _QuestionForm([QuizQuestion? q])
    : prompt = BilingualText(q?.prompt),
      options = [
        for (final o in q?.options ?? const [LocalText({}), LocalText({})])
          BilingualText(o),
      ],
      correct = q?.correctIndex ?? 0,
      explanation = BilingualText(q?.explanation);

  final BilingualText prompt;
  final List<BilingualText> options;
  int correct;
  final BilingualText explanation;

  bool get valid =>
      prompt.en.text.trim().isNotEmpty &&
      options.length >= CourseLimits.minAnswers &&
      options.every((o) => o.en.text.trim().isNotEmpty) &&
      correct < options.length;

  QuestionDraft get draft => QuestionDraft(
    prompt: prompt.value,
    options: [for (final o in options) o.value],
    correctIndex: correct,
    explanation: explanation.en.text.trim().isEmpty ? null : explanation.value,
  );

  void dispose() {
    prompt.dispose();
    for (final o in options) {
      o.dispose();
    }
    explanation.dispose();
  }
}

/// One lesson and its quiz, in both languages, with a preview that shows
/// the text exactly as the lesson screen does at Large text. [lessonId]
/// 'new' adds a lesson at the end of the course.
class LessonEditorScreen extends ConsumerStatefulWidget {
  const LessonEditorScreen({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  final String courseId;
  final String lessonId;

  @override
  ConsumerState<LessonEditorScreen> createState() => _LessonEditorScreenState();
}

class _LessonEditorScreenState extends ConsumerState<LessonEditorScreen> {
  final _title = BilingualText();
  final _body = BilingualText();
  final _questions = <_QuestionForm>[];
  bool _loaded = false;
  bool _tried = false;
  bool _busy = false;
  String _previewLanguage = 'en';

  bool get _isNew => widget.lessonId == 'new';

  @override
  void initState() {
    super.initState();
    _title.addListener(_changed);
    _body.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    for (final q in _questions) {
      q.dispose();
    }
    super.dispose();
  }

  void _fill(Lesson lesson) {
    _title.en.text = lesson.title.byLanguage['en'] ?? '';
    _title.ms.text = lesson.title.byLanguage['ms'] ?? '';
    _body.en.text = lesson.body.byLanguage['en'] ?? '';
    _body.ms.text = lesson.body.byLanguage['ms'] ?? '';
    for (final q in lesson.questions) {
      _addQuestion(_QuestionForm(q));
    }
  }

  void _addQuestion(_QuestionForm q) {
    q.prompt.addListener(_changed);
    q.explanation.addListener(_changed);
    for (final o in q.options) {
      o.addListener(_changed);
    }
    _questions.add(q);
  }

  bool get _valid =>
      _title.en.text.trim().isNotEmpty &&
      _body.en.text.trim().isNotEmpty &&
      _questions.every((q) => q.valid);

  Future<void> _save() async {
    if (!_valid) {
      setState(() => _tried = true);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(backendProvider)!
          .saveLesson(
            LessonDraft(
              id: _isNew ? null : widget.lessonId,
              courseId: widget.courseId,
              title: _title.value,
              body: _body.value,
              questions: [for (final q in _questions) q.draft],
            ),
          );
      invalidateCourses(ref);
      if (mounted) context.pop();
    } catch (e) {
      // Not awaited, so the busy spinner stops while the message shows.
      if (mounted) showAdminError(context, e).ignore();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final course = ref.watch(editableCourseProvider(widget.courseId));
    if (course.value case final c? when !_loaded) {
      _loaded = true;
      if (!_isNew) {
        final lesson = c.lessons.where((l) => l.id == widget.lessonId);
        if (lesson.isNotEmpty) _fill(lesson.first);
      }
    }
    final position = _isNew
        ? (course.value?.lessons.length ?? 0) + 1
        : course.value?.lessons
                  .where((l) => l.id == widget.lessonId)
                  .firstOrNull
                  ?.position ??
              1;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isNew ? l10n.adminNewLesson : l10n.adminEditLesson(position),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.pagePadding * 1.5),
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: AdminAsync(
                value: course,
                onRetry: () =>
                    ref.invalidate(editableCourseProvider(widget.courseId)),
                builder: (_) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _lessonCard(context),
                    const SizedBox(height: AppTokens.gap),
                    _previewCard(context),
                    const SizedBox(height: AppTokens.gap),
                    _quizCard(context),
                    const SizedBox(height: AppTokens.gap),
                    if (_tried && !_valid) ...[
                      Text(
                        l10n.adminFixMarked,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: _busy ? null : _save,
                          icon: const Icon(Icons.save_rounded),
                          label: Text(l10n.adminSaveLesson),
                        ),
                        OutlinedButton(
                          onPressed: _busy ? null : () => context.pop(),
                          child: Text(l10n.cancel),
                        ),
                      ],
                    ),
                    if (_busy) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lessonCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    return AdminCard(
      title: l10n.adminLessonText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BilingualField(
            label: l10n.adminFieldTitle,
            en: _title.en,
            ms: _title.ms,
            maxLength: CourseLimits.title,
            showErrors: _tried,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.adminFormatHelp,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.muted),
          ),
          const SizedBox(height: 8),
          BilingualField(
            label: l10n.adminFieldText,
            en: _body.en,
            ms: _body.ms,
            maxLength: CourseLimits.body,
            minLines: 6,
            maxLines: 16,
            showErrors: _tried,
          ),
        ],
      ),
    );
  }

  Widget _previewCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final source = _previewLanguage == 'ms' ? _body.ms.text : _body.en.text;
    final title = _previewLanguage == 'ms' ? _title.ms.text : _title.en.text;
    final blocks = parseLessonText(source);
    return AdminCard(
      title: l10n.adminPreview,
      trailing: SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'en', label: Text('English')),
          ButtonSegment(value: 'ms', label: Text('Bahasa Melayu')),
        ],
        selected: {_previewLanguage},
        onSelectionChanged: (s) => setState(() => _previewLanguage = s.first),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.adminPreviewHelp),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              width: 412,
              padding: const EdgeInsets.all(AppTokens.pagePadding),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(AppTokens.radius),
                border: Border.all(color: BabushkaColors.of(context).divider),
              ),
              // The lesson screen's own widgets, at Large text.
              child: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(TextSize.large.scale)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title.trim().isEmpty ? l10n.adminPreviewEmpty : title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppTokens.gap),
                    if (blocks.isEmpty) Text(l10n.adminPreviewEmpty),
                    for (final b in blocks) LessonBlock(b),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quizCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    return AdminCard(
      title: l10n.adminQuiz,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_questions.isEmpty) Text(l10n.adminNoQuestions),
          for (final (qi, q) in _questions.indexed) ...[
            Container(
              padding: const EdgeInsets.all(AppTokens.gap),
              margin: const EdgeInsets.only(bottom: AppTokens.gap),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _tried && !q.valid
                      ? Theme.of(context).colorScheme.error
                      : colors.divider,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      Text(
                        l10n.adminQuestionN(qi + 1),
                        style: text.titleMedium,
                      ),
                      TextButton.icon(
                        onPressed: () => setState(() {
                          _questions.removeAt(qi).dispose();
                        }),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text(l10n.adminRemoveQuestion),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  BilingualField(
                    label: l10n.adminFieldQuestion,
                    en: q.prompt.en,
                    ms: q.prompt.ms,
                    maxLength: CourseLimits.question,
                    showErrors: _tried,
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.adminAnswersHelp, style: text.bodyMedium),
                  const SizedBox(height: 8),
                  RadioGroup<int>(
                    groupValue: q.correct,
                    onChanged: (v) => setState(() => q.correct = v ?? 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (oi, o) in q.options.indexed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Semantics(
                                    label: l10n.adminRightAnswerN(oi + 1),
                                    child: Radio<int>(value: oi),
                                  ),
                                ),
                                Expanded(
                                  child: BilingualField(
                                    label: q.correct == oi
                                        ? l10n.adminAnswerRight(oi + 1)
                                        : l10n.adminAnswerN(oi + 1),
                                    en: o.en,
                                    ms: o.ms,
                                    maxLength: CourseLimits.answer,
                                    showErrors: _tried,
                                  ),
                                ),
                                IconButton(
                                  tooltip: l10n.adminRemoveAnswer,
                                  onPressed:
                                      q.options.length <=
                                          CourseLimits.minAnswers
                                      ? null
                                      : () => setState(() {
                                          q.options.removeAt(oi).dispose();
                                          if (q.correct >= q.options.length) {
                                            q.correct = 0;
                                          } else if (q.correct > oi) {
                                            q.correct--;
                                          }
                                        }),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: q.options.length >= CourseLimits.maxAnswers
                          ? null
                          : () => setState(() {
                              final o = BilingualText()..addListener(_changed);
                              q.options.add(o);
                            }),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l10n.adminAddAnswer),
                    ),
                  ),
                  const SizedBox(height: 8),
                  BilingualField(
                    label: l10n.adminFieldExplanation,
                    en: q.explanation.en,
                    ms: q.explanation.ms,
                    maxLength: CourseLimits.explanation,
                    minLines: 1,
                    maxLines: 4,
                    required: false,
                  ),
                ],
              ),
            ),
          ],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: _questions.length >= CourseLimits.maxQuestions
                  ? null
                  : () => setState(() => _addQuestion(_QuestionForm())),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.adminAddQuestion),
            ),
          ),
        ],
      ),
    );
  }
}
