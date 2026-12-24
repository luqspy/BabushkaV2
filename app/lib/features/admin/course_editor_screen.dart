import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/admin_models.dart';
import '../../core/backend/backend.dart';
import '../../core/backend/learning_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import '../learn/learning_format.dart';
import 'admin_courses.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';
import 'bilingual_field.dart';

/// What still needs Malay, worked out the same way as the database's
/// `course_missing_malay()`.
List<String> courseMissingMalay(CourseDraft draft, List<Lesson> lessons) {
  bool has(LocalText? t) =>
      t == null || (t.byLanguage['ms']?.trim().isNotEmpty ?? false);
  return [
    if (!has(draft.title)) 'course title',
    if (!has(draft.summary)) 'course summary',
    for (final l in lessons) ...[
      if (!has(l.title)) 'lesson ${l.position} title',
      if (!has(l.body)) 'lesson ${l.position} text',
      for (final (i, q) in l.questions.indexed)
        if (!has(q.prompt) ||
            !has(q.explanation) ||
            q.options.any((o) => !has(o)))
          'lesson ${l.position} question ${i + 1}',
    ],
  ];
}

/// The course editor (Sprint 7): details in both languages, Publish, and the
/// lessons in order. [courseId] 'new' starts a new draft.
class CourseEditorScreen extends ConsumerStatefulWidget {
  const CourseEditorScreen({super.key, required this.courseId});

  final String courseId;

  @override
  ConsumerState<CourseEditorScreen> createState() => _CourseEditorScreenState();
}

class _CourseEditorScreenState extends ConsumerState<CourseEditorScreen> {
  final _title = BilingualText();
  final _summary = BilingualText();
  final _minutes = TextEditingController(text: '15');
  var _category = CourseCategory.dailyLife;
  var _difficulty = 1;
  var _icon = 'menu_book';
  bool _loaded = false;
  bool _tried = false;
  bool _busy = false;
  bool _saved = false;

  bool get _isNew => widget.courseId == 'new';

  @override
  void initState() {
    super.initState();
    void changed() {
      if (mounted) setState(() => _saved = false);
    }

    _title.addListener(changed);
    _summary.addListener(changed);
    _minutes.addListener(changed);
  }

  @override
  void dispose() {
    _title.dispose();
    _summary.dispose();
    _minutes.dispose();
    super.dispose();
  }

  void _fill(CourseDraft d) {
    if (_loaded) return;
    _loaded = true;
    _title.en.text = d.title.byLanguage['en'] ?? '';
    _title.ms.text = d.title.byLanguage['ms'] ?? '';
    _summary.en.text = d.summary.byLanguage['en'] ?? '';
    _summary.ms.text = d.summary.byLanguage['ms'] ?? '';
    _minutes.text = '${d.minutes}';
    _category = d.category;
    _difficulty = d.difficulty;
    _icon = d.icon;
    _saved = true;
  }

  int? get _minutesValue {
    final n = int.tryParse(_minutes.text.trim());
    return n != null && n >= 1 && n <= 240 ? n : null;
  }

  bool get _valid =>
      _title.en.text.trim().isNotEmpty &&
      _summary.en.text.trim().isNotEmpty &&
      _minutesValue != null;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      invalidateCourses(ref);
    } catch (e) {
      // Not awaited, so the busy spinner stops while the message shows.
      if (mounted) showAdminError(context, e).ignore();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveDetails() async {
    if (!_valid) {
      setState(() => _tried = true);
      return;
    }
    final draft = CourseDraft(
      id: _isNew ? null : widget.courseId,
      title: _title.value,
      summary: _summary.value,
      category: _category,
      difficulty: _difficulty,
      minutes: _minutesValue!,
      icon: _icon,
    );
    String? newId;
    await _run(() async {
      newId = await ref.read(backendProvider)!.saveCourse(draft);
      if (mounted) setState(() => _saved = true);
    });
    if (!mounted) return;
    if (_isNew && newId != null) {
      context.pushReplacement('/admin/courses/$newId');
    }
  }

  Future<void> _publish({required bool publish}) async {
    final l10n = AppLocalizations.of(context);
    final yes = await confirmAdmin(
      context,
      title: publish ? l10n.adminPublishTitle : l10n.adminUnpublishTitle,
      body: publish ? l10n.adminPublishBody : l10n.adminUnpublishBody,
      action: publish ? l10n.adminPublish : l10n.adminUnpublish,
    );
    if (!yes) return;
    await _run(
      () => ref
          .read(backendProvider)!
          .setCoursePublished(widget.courseId, published: publish),
    );
  }

  Future<void> _deleteCourse() async {
    final l10n = AppLocalizations.of(context);
    final yes = await confirmAdmin(
      context,
      title: l10n.adminDeleteCourseTitle,
      body: l10n.adminDeleteCourseBody,
      action: l10n.adminDelete,
    );
    if (!yes) return;
    var deleted = false;
    await _run(() async {
      await ref.read(backendProvider)!.deleteCourse(widget.courseId);
      deleted = true;
    });
    if (deleted && mounted) context.pop();
  }

  Future<void> _deleteLesson(Lesson lesson) async {
    final l10n = AppLocalizations.of(context);
    final yes = await confirmAdmin(
      context,
      title: l10n.adminDeleteLessonTitle(lesson.position),
      body: l10n.adminDeleteLessonBody,
      action: l10n.adminDelete,
    );
    if (!yes) return;
    await _run(() => ref.read(backendProvider)!.deleteLesson(lesson.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final course = _isNew
        ? null
        : ref.watch(editableCourseProvider(widget.courseId));
    if (course?.value case final c?) _fill(c.draft);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.adminNewCourse : l10n.adminEditCourse),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.pagePadding * 1.5),
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: course == null
                  ? _details(context)
                  : AdminAsync(
                      value: course,
                      onRetry: () => ref.invalidate(
                        editableCourseProvider(widget.courseId),
                      ),
                      builder: (c) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _details(context),
                          const SizedBox(height: AppTokens.gap),
                          _publishing(context, c),
                          const SizedBox(height: AppTokens.gap),
                          _lessons(context, c),
                          const SizedBox(height: AppTokens.gap),
                          _danger(context),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _details(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return AdminCard(
      title: l10n.adminCourseDetails,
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
          BilingualField(
            label: l10n.adminFieldSummary,
            en: _summary.en,
            ms: _summary.ms,
            maxLength: CourseLimits.summary,
            minLines: 2,
            maxLines: 5,
            showErrors: _tried,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 24,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              SizedBox(
                width: 320,
                child: DropdownButtonFormField<CourseCategory>(
                  initialValue: _category,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.adminCategory),
                  items: [
                    for (final c in CourseCategory.values)
                      DropdownMenuItem(
                        value: c,
                        child: Text(categoryText(l10n, c)),
                      ),
                  ],
                  onChanged: (c) => setState(() {
                    _category = c ?? _category;
                    _saved = false;
                  }),
                ),
              ),
              SizedBox(
                width: 320,
                child: TextField(
                  controller: _minutes,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: l10n.adminMinutes,
                    errorText: _tried && _minutesValue == null
                        ? l10n.adminMinutesRange
                        : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.gap),
          Text(l10n.adminDifficulty, style: text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (n, label) in [
                (1, l10n.adminEasy),
                (2, l10n.adminMedium),
                (3, l10n.adminHarder),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _difficulty == n,
                  onSelected: (_) => setState(() {
                    _difficulty = n;
                    _saved = false;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppTokens.gap),
          Text(l10n.adminIcon, style: text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final icon in courseIcons)
                ChoiceChip(
                  avatar: Icon(learningIcon(icon)),
                  label: Text(_iconLabel(l10n, icon)),
                  selected: _icon == icon,
                  onSelected: (_) => setState(() {
                    _icon = icon;
                    _saved = false;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppTokens.gap),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : _saveDetails,
                icon: const Icon(Icons.save_rounded),
                label: Text(_isNew ? l10n.adminCreateDraft : l10n.adminSave),
              ),
              if (!_isNew)
                _saved
                    ? StatusLabel(
                        icon: Icons.check_circle_rounded,
                        label: l10n.adminSaved,
                        color: BabushkaColors.of(context).success,
                      )
                    : StatusLabel(
                        icon: Icons.edit_rounded,
                        label: l10n.adminUnsaved,
                      ),
            ],
          ),
          if (_busy) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }

  Widget _publishing(BuildContext context, EditableCourse c) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final missing = courseMissingMalay(c.draft, c.lessons);
    final ready = missing.isEmpty && c.lessons.isNotEmpty;
    return AdminCard(
      title: l10n.adminPublishing,
      trailing: PublishedLabel(published: c.published),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            c.published ? l10n.adminSeniorsSeeIt : l10n.adminSeniorsDontSee,
            style: text.bodyLarge,
          ),
          if (!c.published && c.lessons.isEmpty) ...[
            const SizedBox(height: 8),
            Text(l10n.adminNeedsALesson, style: text.bodyLarge),
          ],
          if (missing.isNotEmpty) ...[
            const SizedBox(height: 12),
            InfoPanel(
              icon: Icons.translate_rounded,
              tone: BadgeTone.amber,
              title: l10n.adminMalayMissingTitle,
              body: missing
                  .map((m) => '• ${missingMalayText(l10n, m)}')
                  .join('\n'),
            ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: c.published
                ? OutlinedButton.icon(
                    onPressed: _busy ? null : () => _publish(publish: false),
                    icon: const Icon(Icons.visibility_off_rounded),
                    label: Text(l10n.adminUnpublish),
                  )
                : FilledButton.icon(
                    onPressed: _busy || !ready
                        ? null
                        : () => _publish(publish: true),
                    icon: const Icon(Icons.public_rounded),
                    label: Text(l10n.adminPublish),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _lessons(BuildContext context, EditableCourse c) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final backend = ref.read(backendProvider)!;
    return AdminCard(
      title: l10n.adminLessons,
      trailing: FilledButton.icon(
        onPressed: _busy
            ? null
            : () =>
                  context.push('/admin/courses/${widget.courseId}/lessons/new'),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.adminAddLesson),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (c.lessons.isEmpty)
            Text(l10n.adminNoLessons, style: text.bodyLarge),
          for (final (i, lesson) in c.lessons.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.divider)),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 360,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.adminLessonN(
                            lesson.position,
                            lesson.title.of('en'),
                          ),
                          style: text.titleMedium,
                        ),
                        Text(
                          [
                            l10n.adminQuestionCount(lesson.questions.length),
                            if (c.startedLessons.contains(lesson.id))
                              l10n.adminStartedByPeople,
                          ].join(' · '),
                          style: text.bodyMedium?.copyWith(color: colors.muted),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () => context.push(
                            '/admin/courses/${widget.courseId}/lessons/${lesson.id}',
                          ),
                    icon: const Icon(Icons.edit_rounded),
                    label: Text(l10n.adminEdit),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy || i == 0
                        ? null
                        : () => _run(
                            () => backend.moveLesson(lesson.id, up: true),
                          ),
                    icon: const Icon(Icons.arrow_upward_rounded),
                    label: Text(l10n.adminMoveUp),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy || i == c.lessons.length - 1
                        ? null
                        : () => _run(
                            () => backend.moveLesson(lesson.id, up: false),
                          ),
                    icon: const Icon(Icons.arrow_downward_rounded),
                    label: Text(l10n.adminMoveDown),
                  ),
                  TextButton.icon(
                    onPressed: _busy || c.startedLessons.contains(lesson.id)
                        ? null
                        : () => _deleteLesson(lesson),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(l10n.adminDelete),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _danger(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdminCard(
      title: l10n.adminDeleteCourse,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.adminDeleteCourseHelp),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: _busy ? null : _deleteCourse,
              icon: const Icon(Icons.delete_forever_rounded),
              label: Text(l10n.adminDeleteCourse),
            ),
          ),
        ],
      ),
    );
  }
}

String _iconLabel(AppLocalizations l10n, String icon) => switch (icon) {
  'smartphone' => l10n.adminIconPhone,
  'shield' => l10n.adminIconShield,
  'chat' => l10n.adminIconChat,
  'account_balance' => l10n.adminIconBank,
  'local_taxi' => l10n.adminIconTaxi,
  'shopping_basket' => l10n.adminIconBasket,
  'directions_walk' => l10n.adminIconWalk,
  'star' => l10n.adminIconStar,
  _ => l10n.adminIconBook,
};
