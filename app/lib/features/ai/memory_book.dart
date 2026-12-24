import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/backend/ai_models.dart';
import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/paused_notice.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../learn/learning_format.dart';
import '../learn/read_aloud.dart';
import 'ai_shared.dart';
import 'memory_notes.dart';

// Memory book (Sprint 5.5): the AI friend asks gentle questions about a part
// of her life, one at a time (reminiscence), then writes a short story in her
// own words. The conversation stays on the phone; only a story she saves is
// stored, and it stays private until she shares it with chosen family.
//
// Sprint 5.6: presented as a way to recall and keep life stories (never as
// treatment). A story can start from one of her memory notes, and a saved
// story can be revisited ("Remember more about this") to add new details.
// Questions are never a quiz: "Skip this question" is always offered.

/// The senior's saved stories, newest first. Reloads when family send a heart.
final memoryStoriesProvider = FutureProvider<List<MemoryStory>>((ref) async {
  await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (backend == null) {
    throw const BackendException(BackendError.unknown, 'No server');
  }
  final changes = backend.storyChanges().listen((_) => ref.invalidateSelf());
  ref.onDispose(changes.cancel);
  final stories = await backend.fetchMemoryStories();
  return stories.reversed.toList();
});

String topicLabel(AppLocalizations l10n, MemoryTopic topic) => switch (topic) {
  MemoryTopic.childhood => l10n.memoryTopicChildhood,
  MemoryTopic.school => l10n.memoryTopicSchool,
  MemoryTopic.wedding => l10n.memoryTopicWedding,
  MemoryTopic.work => l10n.memoryTopicWork,
  MemoryTopic.festivals => l10n.memoryTopicFestivals,
  MemoryTopic.food => l10n.memoryTopicFood,
  MemoryTopic.other => l10n.memoryTopicOther,
};

IconData topicIcon(MemoryTopic topic) => switch (topic) {
  MemoryTopic.childhood => Icons.cottage_rounded,
  MemoryTopic.school => Icons.school_rounded,
  MemoryTopic.wedding => Icons.favorite_rounded,
  MemoryTopic.work => Icons.work_rounded,
  MemoryTopic.festivals => Icons.celebration_rounded,
  MemoryTopic.food => Icons.restaurant_rounded,
  MemoryTopic.other => Icons.auto_stories_rounded,
};

String storyDate(BuildContext context, DateTime at) => DateFormat.yMMMMd(
  Localizations.localeOf(context).toString(),
).format(at.toLocal());

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ==
    true;

// --------------------------------------------------------------- the book --

/// "My memory book": her stories, and "Tell a new story".
class MemoryBookScreen extends StatelessWidget {
  const MemoryBookScreen({super.key});

  @override
  Widget build(BuildContext context) => AiConsentGate(
    title: AppLocalizations.of(context).memoryBook,
    child: const _Book(),
  );
}

class _Book extends ConsumerWidget {
  const _Book();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final stories = ref.watch(memoryStoriesProvider);
    final links = ref.watch(linksProvider).value ?? const <Link>[];
    String names(Set<String> ids) => [
      for (final l in links)
        if (ids.contains(l.caregiverId)) l.otherName,
    ].join(', ');

    return AppPage(
      title: l10n.memoryBook,
      children: [
        const PausedNotice(),
        Text(l10n.memoryBookIntro, style: text.bodyLarge),
        const SizedBox(height: AppTokens.gap),
        FilledButton.icon(
          onPressed: () => context.push('/senior/memories/new'),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.memoryNew),
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        switch (stories) {
          AsyncValue(:final value?) when value.isEmpty => InfoPanel(
            icon: Icons.auto_stories_rounded,
            body: l10n.memoryEmpty,
            tone: BadgeTone.lilac,
          ),
          AsyncValue(:final value?) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final s in value) ...[
                ActionCard(
                  icon: topicIcon(s.topic),
                  tone: BadgeTone.lilac,
                  topLine: storyDate(context, s.createdAt),
                  title: s.title,
                  description: s.sharedWith.isEmpty
                      ? l10n.storyPrivate
                      : l10n.storySharedWith(names(s.sharedWith)),
                  status: s.heartsFrom.isEmpty
                      ? null
                      : StatusLabel(
                          icon: Icons.favorite_rounded,
                          text: l10n.storyHeartsCount(s.heartsFrom.length),
                          color: BabushkaColors.of(context).muted,
                        ),
                  onTap: () => context.push('/senior/memories/${s.id}'),
                ),
                const SizedBox(height: AppTokens.gap),
              ],
            ],
          ),
          AsyncValue(:final error?) when !stories.isLoading => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErrorPanel(aiErrorText(l10n, error)),
              const SizedBox(height: AppTokens.gap),
              FilledButton(
                onPressed: () => ref.invalidate(memoryStoriesProvider),
                child: Text(l10n.tryAgain),
              ),
            ],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
        const SizedBox(height: AppTokens.gap * 1.5),
        const MemoryNotesSection(),
      ],
    );
  }
}

// ------------------------------------------------------- telling a story --

/// Choose a topic, answer the AI friend's questions, then review the story
/// and save it (or throw it away).
///
/// Started from a memory note, [topic] and [about] are given and the topic
/// list is skipped. With [storyId], she remembers more about a saved story
/// and the story is updated (Sprint 5.6).
class NewMemoryScreen extends StatelessWidget {
  const NewMemoryScreen({super.key, this.topic, this.about, this.storyId});

  final MemoryTopic? topic;
  final String? about;
  final String? storyId;

  @override
  Widget build(BuildContext context) => AiConsentGate(
    title: storyId == null
        ? AppLocalizations.of(context).memoryNew
        : AppLocalizations.of(context).memoryRememberTitle,
    child: _NewMemory(topic: topic, about: about, storyId: storyId),
  );
}

class _NewMemory extends ConsumerStatefulWidget {
  const _NewMemory({this.topic, this.about, this.storyId});

  final MemoryTopic? topic;
  final String? about;
  final String? storyId;

  @override
  ConsumerState<_NewMemory> createState() => _NewMemoryState();
}

class _NewMemoryState extends ConsumerState<_NewMemory> {
  /// Most turns sent in one conversation (the server allows 40).
  static const maxTurns = 36;

  final _answer = TextEditingController();
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _composerKey = GlobalKey();

  MemoryTopic? _topic;
  final List<MemoryTurn> _turns = [];
  StoryDraft? _draft;

  /// Waiting for the AI: a question, or the story.
  bool _asking = false;
  bool _writing = false;
  bool _saving = false;
  Object? _error;
  String? _problem;
  AiReply? _support;
  bool _masked = false;

  /// Where the conversation starts from (a note, or a saved story).
  MemoryStart _start = const MemoryStart();

  /// Remembering more about a saved story that could not be found.
  bool _storyGone = false;

  bool get _started => _turns.any((t) => t.fromSenior);

  @override
  void initState() {
    super.initState();
    if (widget.storyId case final id?) {
      _openStory(id);
    } else if (widget.topic case final topic?) {
      _topic = topic;
      final about = widget.about?.trim() ?? '';
      if (about.isNotEmpty) {
        _start = MemoryStart(
          about: about.length > 80 ? about.substring(0, 80) : about,
        );
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ask();
      });
    }
  }

  Future<void> _openStory(String id) async {
    try {
      final stories = await ref.read(memoryStoriesProvider.future);
      final story = stories.where((s) => s.id == id).firstOrNull;
      if (!mounted) return;
      if (story == null) {
        setState(() => _storyGone = true);
        return;
      }
      setState(() {
        _topic = story.topic;
        _start = MemoryStart(story: story);
      });
      await _ask();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  void dispose() {
    _answer.dispose();
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _keepInView() async {
    await WidgetsBinding.instance.endOfFrame;
    final context = _composerKey.currentContext;
    if (context == null || !context.mounted) return;
    await Scrollable.ensureVisible(
      context,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
    );
  }

  Future<void> _ask({String text = ''}) async {
    final topic = _topic!;
    final language = languageOf(context);
    final history = List<MemoryTurn>.of(_turns);
    setState(() {
      _asking = true;
      _error = null;
      _problem = null;
      _support = null;
      if (text.isNotEmpty) {
        _turns.add(MemoryTurn(fromSenior: true, text: text));
        _answer.clear();
      }
    });
    unawaited(_keepInView());
    try {
      final reply = await ref
          .read(backendProvider)!
          .memoryAsk(
            topic,
            history: history,
            text: text,
            language: language,
            start: _start,
          );
      if (!mounted) return;
      setState(() {
        _asking = false;
        _masked = _masked || reply.masked;
        if (reply.support) {
          _support = reply;
        } else {
          _turns.add(MemoryTurn(fromSenior: false, text: reply.text));
        }
      });
    } catch (e) {
      if (!mounted) return;
      recheckAiConsent(ref, e);
      setState(() {
        _asking = false;
        _error = e;
        // Put her answer back so nothing she said is lost.
        if (text.isNotEmpty) {
          _turns.removeLast();
          _answer.text = text;
        }
      });
    }
    unawaited(_keepInView());
  }

  void _sendAnswer() {
    final text = _answer.text.trim();
    if (_asking) return;
    if (text.isEmpty) {
      setState(() => _problem = AppLocalizations.of(context).messageEmpty);
      return;
    }
    _ask(text: text);
  }

  Future<void> _write() async {
    setState(() {
      _writing = true;
      _error = null;
    });
    try {
      final draft = await ref
          .read(backendProvider)!
          .memoryWrite(
            _topic!,
            history: _turns,
            language: languageOf(context),
            start: _start,
          );
      if (!mounted) return;
      _title.text = draft.title;
      _body.text = draft.body;
      setState(() {
        _writing = false;
        _draft = draft;
      });
    } catch (e) {
      if (!mounted) return;
      recheckAiConsent(ref, e);
      setState(() {
        _writing = false;
        _error = e;
      });
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (title.isEmpty || body.isEmpty) {
      setState(() => _problem = l10n.storyNeedsWords);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _problem = null;
    });
    try {
      final id = await ref
          .read(backendProvider)!
          .saveMemoryStory(
            id: _start.story?.id,
            topic: _topic!,
            title: title,
            body: body,
          );
      ref.invalidate(memoryStoriesProvider);
      if (!mounted) return;
      if (_start.isRevisit) {
        context.pop();
      } else {
        context.pushReplacement('/senior/memories/$id?saved=1');
      }
    } catch (e) {
      if (!mounted) return;
      recheckAiConsent(ref, e);
      setState(() {
        _saving = false;
        _error = e;
      });
    }
  }

  Future<void> _throwAway() async {
    final l10n = AppLocalizations.of(context);
    if (_start.isRevisit) {
      context.pop();
      return;
    }
    if (!await _confirm(
      context,
      title: l10n.memoryThrowTitle,
      body: l10n.memoryThrowBody,
      action: l10n.memoryThrowAway,
    )) {
      return;
    }
    if (mounted) context.pop();
  }

  /// Leaving mid-story loses it: ask first.
  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context);
    if (!_started ||
        await _confirm(
          context,
          title: l10n.memoryLeaveTitle,
          body: l10n.memoryLeaveBody,
          action: l10n.memoryLeave,
        )) {
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = _asking || _writing || _saving;
    return PopScope(
      canPop: !_started,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: AppPage(
        title:
            _start.story?.title ??
            (_topic == null
                ? (widget.storyId == null
                      ? l10n.memoryChooseTopic
                      : l10n.memoryRememberTitle)
                : topicLabel(l10n, _topic!)),
        onBack: _started ? _leave : null,
        children: _storyGone
            ? [
                InfoPanel(
                  icon: Icons.info_outline_rounded,
                  body: l10n.storyGone,
                ),
              ]
            : _topic == null && widget.storyId != null
            ? [
                if (_error case final error?)
                  ErrorPanel(aiErrorText(l10n, error))
                else
                  const Center(child: CircularProgressIndicator()),
              ]
            : _topic == null
            ? _chooseTopic(l10n)
            : _draft == null
            ? _conversation(l10n, busy)
            : _review(l10n),
      ),
    );
  }

  List<Widget> _chooseTopic(AppLocalizations l10n) => [
    Text(l10n.memoryIntro, style: Theme.of(context).textTheme.bodyLarge),
    const SizedBox(height: AppTokens.gap * 1.5),
    for (final topic in MemoryTopic.values) ...[
      ActionCard(
        icon: topicIcon(topic),
        tone: BadgeTone.lilac,
        title: topicLabel(l10n, topic),
        onTap: () {
          setState(() => _topic = topic);
          _ask();
        },
      ),
      const SizedBox(height: AppTokens.gap),
    ],
  ];

  List<Widget> _conversation(AppLocalizations l10n, bool busy) {
    final text = Theme.of(context).textTheme;
    final full = _turns.length >= maxTurns;
    return [
      for (final t in _turns) ...[
        MemoryBubble(turn: t),
        const SizedBox(height: 12),
      ],
      if (_asking || _writing) ...[
        Semantics(
          liveRegion: true,
          child: Row(
            children: [
              const SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _writing ? l10n.memoryWriting : l10n.aiWriting,
                  style: text.bodyLarge,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.gap),
      ],
      if (_support case final support?) ...[
        SupportPanel(alerted: support.alerted),
        const SizedBox(height: AppTokens.gap),
      ],
      if (_masked) ...[
        const MaskedNote(),
        const SizedBox(height: AppTokens.gap),
      ],
      if (_error case final error?) ...[
        ErrorPanel(aiErrorText(l10n, error)),
        const SizedBox(height: AppTokens.gap),
        if (_turns.isEmpty) ...[
          FilledButton(
            onPressed: busy ? null : () => _ask(),
            child: Text(l10n.tryAgain),
          ),
          const SizedBox(height: AppTokens.gap),
        ],
      ],
      if (_turns.isNotEmpty) ...[
        if (full)
          InfoPanel(icon: Icons.auto_stories_rounded, body: l10n.memoryFull)
        else
          Composer(
            key: _composerKey,
            controller: _answer,
            label: l10n.memoryAnswerLabel,
            button: l10n.send,
            icon: Icons.send_rounded,
            busy: _asking,
            busyText: l10n.aiWriting,
            problem: _problem,
            onSubmit: _sendAnswer,
            canSpeak: true,
          ),
        // Never a quiz: she can always pass on a question.
        if (!full && !_turns.last.fromSenior) ...[
          const SizedBox(height: AppTokens.gap),
          OutlinedButton.icon(
            onPressed: busy ? null : () => _ask(text: l10n.memorySkipSaid),
            icon: const Icon(Icons.skip_next_rounded),
            label: Text(l10n.memorySkip),
          ),
        ],
        if (_started) ...[
          const SizedBox(height: AppTokens.gap * 1.5),
          Text(l10n.memoryMakeHint, style: text.bodyLarge),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: busy ? null : _write,
            icon: const Icon(Icons.auto_stories_rounded),
            label: Text(l10n.memoryMake),
          ),
        ],
      ],
    ];
  }

  List<Widget> _review(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    return [
      Text(
        _start.isRevisit ? l10n.memoryRevisitReviewHint : l10n.memoryReviewHint,
        style: text.bodyLarge,
      ),
      const SizedBox(height: AppTokens.gap),
      ReadAloudButton(parts: [_title.text, _body.text]),
      const SizedBox(height: AppTokens.gap),
      Text(l10n.storyTitleLabel, style: text.titleMedium),
      const SizedBox(height: 8),
      TextField(
        controller: _title,
        maxLength: 120,
        textCapitalization: TextCapitalization.sentences,
      ),
      const SizedBox(height: 12),
      Text(l10n.storyBodyLabel, style: text.titleMedium),
      const SizedBox(height: 8),
      TextField(
        controller: _body,
        minLines: 6,
        maxLines: null,
        maxLength: 6000,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(errorText: _problem, errorMaxLines: 3),
      ),
      const SizedBox(height: AppTokens.gap),
      if (_error case final error?) ...[
        ErrorPanel(aiErrorText(l10n, error)),
        const SizedBox(height: AppTokens.gap),
      ],
      FilledButton.icon(
        onPressed: _saving ? null : _save,
        icon: const Icon(Icons.bookmark_added_rounded),
        label: Text(
          _saving
              ? l10n.saving
              : _start.isRevisit
              ? l10n.memoryUpdate
              : l10n.memorySave,
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _saving ? null : _throwAway,
        icon: Icon(
          _start.isRevisit ? Icons.undo_rounded : Icons.delete_outline_rounded,
        ),
        label: Text(
          _start.isRevisit ? l10n.memoryKeepOld : l10n.memoryThrowAway,
        ),
      ),
    ];
  }
}

/// One turn of the memory conversation: hers in green on the right, the AI
/// friend's on the left, each saying who in words.
class MemoryBubble extends StatelessWidget {
  const MemoryBubble({super.key, required this.turn});

  final MemoryTurn turn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final style = Theme.of(context).textTheme;
    final who = turn.fromSenior ? l10n.chatYou : l10n.navAiFriend;
    return Padding(
      padding: EdgeInsets.only(
        left: turn.fromSenior ? AppTokens.gap * 2 : 0,
        right: turn.fromSenior ? 0 : AppTokens.gap * 2,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppTokens.gap),
        decoration: BoxDecoration(
          color: turn.fromSenior
              ? colors.panelFill(BadgeTone.teal)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppTokens.radius),
          border: turn.fromSenior
              ? null
              : Border.all(color: colors.divider, width: AppTokens.borderWidth),
        ),
        child: Semantics(
          container: true,
          label: '$who. ${turn.text}',
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(who, style: style.bodyMedium?.copyWith(color: colors.muted)),
              const SizedBox(height: 4),
              Text(turn.text, style: style.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- one story --

/// A saved story: read or listen, choose who may read it, change the words,
/// or delete it. [justSaved] thanks her and points to sharing.
class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({super.key, required this.storyId, this.justSaved = false});

  final String storyId;
  final bool justSaved;

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  bool _editing = false;
  bool _busy = false;
  String? _sharingWith;
  Object? _error;
  String? _problem;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      ref.invalidate(memoryStoriesProvider);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _sharingWith = null;
        });
      }
    }
  }

  Future<void> _toggleShare(MemoryStory story, Link link) async {
    final next = {...story.sharedWith};
    if (!next.remove(link.caregiverId)) next.add(link.caregiverId);
    setState(() => _sharingWith = link.caregiverId);
    await _run(
      () => ref.read(backendProvider)!.setStorySharing(story.id, next),
    );
  }

  Future<void> _saveEdit(MemoryStory story) async {
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (title.isEmpty || body.isEmpty) {
      setState(() => _problem = AppLocalizations.of(context).storyNeedsWords);
      return;
    }
    setState(() => _problem = null);
    await _run(
      () => ref
          .read(backendProvider)!
          .saveMemoryStory(
            id: story.id,
            topic: story.topic,
            title: title,
            body: body,
          ),
    );
    if (mounted && _error == null) setState(() => _editing = false);
  }

  Future<void> _delete(MemoryStory story) async {
    final l10n = AppLocalizations.of(context);
    if (!await _confirm(
      context,
      title: l10n.storyDeleteTitle,
      body: story.sharedWith.isEmpty
          ? l10n.storyDeleteBody
          : l10n.storyDeleteBodyShared,
      action: l10n.deleteAction,
    )) {
      return;
    }
    await _run(() => ref.read(backendProvider)!.deleteMemoryStory(story.id));
    if (mounted && _error == null) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final stories = ref.watch(memoryStoriesProvider);
    final story = stories.value
        ?.where((s) => s.id == widget.storyId)
        .firstOrNull;
    final links = ref.watch(linksProvider).value ?? const <Link>[];

    if (story == null) {
      return AppPage(
        title: l10n.memoryBook,
        children: [
          if (stories.hasValue)
            InfoPanel(icon: Icons.info_outline_rounded, body: l10n.storyGone)
          else if (stories.hasError && !stories.isLoading) ...[
            ErrorPanel(aiErrorText(l10n, stories.error!)),
            const SizedBox(height: AppTokens.gap),
            FilledButton(
              onPressed: () => ref.invalidate(memoryStoriesProvider),
              child: Text(l10n.tryAgain),
            ),
          ] else
            const Center(child: CircularProgressIndicator()),
        ],
      );
    }

    return AppPage(
      title: _editing ? l10n.storyEdit : story.title,
      subtitle: _editing
          ? null
          : '${topicLabel(l10n, story.topic)} · ${storyDate(context, story.createdAt)}',
      children: [
        if (widget.justSaved && !_editing) ...[
          InfoPanel(
            icon: Icons.bookmark_added_rounded,
            body: links.isEmpty ? l10n.storySaved : l10n.storySavedShare,
            tone: BadgeTone.teal,
          ),
          const SizedBox(height: AppTokens.gap),
        ],
        if (_error case final error?) ...[
          ErrorPanel(aiErrorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
        ],
        if (_editing) ...[
          Text(l10n.storyTitleLabel, style: text.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _title,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 12),
          Text(l10n.storyBodyLabel, style: text.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _body,
            minLines: 6,
            maxLines: null,
            maxLength: 6000,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(errorText: _problem, errorMaxLines: 3),
          ),
          const SizedBox(height: AppTokens.gap),
          FilledButton.icon(
            onPressed: _busy ? null : () => _saveEdit(story),
            icon: const Icon(Icons.check_rounded),
            label: Text(_busy ? l10n.saving : l10n.storySaveChanges),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _busy ? null : () => setState(() => _editing = false),
            child: Text(l10n.cancel),
          ),
        ] else ...[
          ReadAloudButton(parts: [story.title, story.body]),
          const SizedBox(height: AppTokens.gap),
          SelectableText(story.body, style: text.bodyLarge),
          if (story.heartsFrom.isNotEmpty) ...[
            const SizedBox(height: AppTokens.gap),
            InfoPanel(
              icon: Icons.favorite_rounded,
              body: l10n.storyHearts(story.heartsFrom.join(', ')),
              tone: BadgeTone.lilac,
            ),
          ],
          const SizedBox(height: AppTokens.gap * 2),
          Semantics(
            header: true,
            child: Text(l10n.storyShareTitle, style: text.titleLarge),
          ),
          const SizedBox(height: 8),
          if (links.isEmpty) ...[
            Text(l10n.storyShareNobody, style: text.bodyLarge),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push('/senior/family'),
              icon: const Icon(Icons.diversity_1_rounded),
              label: Text(l10n.nudgeShowCode),
            ),
          ] else ...[
            Text(l10n.storyShareHint, style: text.bodyLarge),
            const SizedBox(height: 12),
            for (final link in links) ...[
              ChoiceCard(
                label: _sharingWith == link.caregiverId
                    ? l10n.saving
                    : link.otherName,
                selected: story.sharedWith.contains(link.caregiverId),
                onTap: () {
                  if (!_busy) _toggleShare(story, link);
                },
              ),
              const SizedBox(height: 12),
            ],
          ],
          const SizedBox(height: AppTokens.gap * 1.5),
          FilledButton.tonalIcon(
            onPressed: _busy
                ? null
                : () => context.push(
                    Uri(
                      path: '/senior/memories/new',
                      queryParameters: {'story': story.id},
                    ).toString(),
                  ),
            icon: const Icon(Icons.psychology_alt_rounded),
            label: Text(l10n.memoryRemember),
          ),
          const SizedBox(height: AppTokens.gap),
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () {
                    _title.text = story.title;
                    _body.text = story.body;
                    setState(() => _editing = true);
                  },
            icon: const Icon(Icons.edit_rounded),
            label: Text(l10n.storyEdit),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _busy ? null : () => _delete(story),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(l10n.storyDelete),
          ),
        ],
      ],
    );
  }
}
