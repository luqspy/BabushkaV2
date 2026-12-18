import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/ai_models.dart';
import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import 'ai_shared.dart';

// Memory notes (Sprint 5.6): what she often talks about with the AI friend,
// and the life events she mentioned, found by fixed word rules on the server
// (not by the AI). Kept only while she has said yes; only she sees them. Each
// note can start a story ("Tell this story") or be removed.

/// Has she said yes to memory notes?
final memoryNotesConsentProvider = FutureProvider<bool>((ref) async {
  await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (backend == null) return false;
  return backend.hasConsent(ConsentType.memoryNotes);
});

/// Her notes; reloads when a new one is noted, and each time the memory book
/// opens (notes are added while she talks to the AI friend on another screen).
final memoryNotesProvider = FutureProvider.autoDispose<MemoryNotes>((
  ref,
) async {
  await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (backend == null) return MemoryNotes.empty;
  final changes = backend.noteChanges().listen((_) => ref.invalidateSelf());
  ref.onDispose(changes.cancel);
  return backend.fetchMemoryNotes();
});

/// What a topic note is called on screen: themes translated, everything else
/// in her own words.
String noteLabel(AppLocalizations l10n, TopicNote note) {
  if (note.kind != NoteKind.theme) return note.label;
  return switch (note.key.split(':').last) {
    'cooking' => l10n.noteThemeCooking,
    'faith' => l10n.noteThemeFaith,
    'work' => l10n.noteThemeWork,
    'school' => l10n.noteThemeSchool,
    'festivals' => l10n.noteThemeFestivals,
    'health' => l10n.noteThemeHealth,
    'garden' => l10n.noteThemeGarden,
    'travel' => l10n.noteThemeTravel,
    'family' => l10n.noteThemeFamily,
    'music' => l10n.noteThemeMusic,
    _ => note.label,
  };
}

/// The memory book topic a story about a theme belongs to.
MemoryTopic noteTopic(TopicNote note) => switch (note.key) {
  'theme:cooking' => MemoryTopic.food,
  'theme:work' => MemoryTopic.work,
  'theme:school' => MemoryTopic.school,
  'theme:festivals' => MemoryTopic.festivals,
  _ => MemoryTopic.other,
};

IconData noteIcon(NoteKind kind) => switch (kind) {
  NoteKind.person => Icons.person_rounded,
  NoteKind.place => Icons.place_rounded,
  NoteKind.theme => Icons.interests_rounded,
  NoteKind.phrase => Icons.chat_bubble_outline_rounded,
};

String eventLabel(AppLocalizations l10n, LifeEventType type) => switch (type) {
  LifeEventType.marriage => l10n.eventMarriage,
  LifeEventType.birth => l10n.eventBirth,
  LifeEventType.moved => l10n.eventMoved,
  LifeEventType.work => l10n.eventWork,
  LifeEventType.retired => l10n.eventRetired,
  LifeEventType.school => l10n.eventSchool,
  LifeEventType.loss => l10n.eventLoss,
  LifeEventType.festival => l10n.eventFestival,
};

IconData eventIcon(LifeEventType type) => switch (type) {
  LifeEventType.marriage => Icons.favorite_rounded,
  LifeEventType.birth => Icons.child_care_rounded,
  LifeEventType.moved => Icons.home_rounded,
  LifeEventType.work => Icons.work_rounded,
  LifeEventType.retired => Icons.weekend_rounded,
  LifeEventType.school => Icons.school_rounded,
  LifeEventType.loss => Icons.local_florist_rounded,
  LifeEventType.festival => Icons.celebration_rounded,
};

/// The route that starts a story about [about] under [topic].
String tellStoryRoute(MemoryTopic topic, String about) => Uri(
  path: '/senior/memories/new',
  queryParameters: {'topic': topic.name, 'about': about},
).toString();

/// The notes part of "My memory book": the switch, then the two lists.
class MemoryNotesSection extends ConsumerStatefulWidget {
  const MemoryNotesSection({super.key, this.now});

  /// For tests; otherwise the current time.
  final DateTime? now;

  @override
  ConsumerState<MemoryNotesSection> createState() => _MemoryNotesSectionState();
}

class _MemoryNotesSectionState extends ConsumerState<MemoryNotesSection> {
  bool _busy = false;
  Object? _error;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirm({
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

  Future<void> _setConsent(bool on) async {
    final l10n = AppLocalizations.of(context);
    if (!on &&
        !await _confirm(
          title: l10n.memoryNotesOffConfirmTitle,
          body: l10n.memoryNotesOffConfirmBody,
          action: l10n.memoryNotesTurnOff,
        )) {
      return;
    }
    await _run(() async {
      await ref
          .read(backendProvider)!
          .recordConsent(ConsentType.memoryNotes, granted: on);
      ref
        ..invalidate(memoryNotesConsentProvider)
        ..invalidate(memoryNotesProvider);
    });
  }

  Future<void> _remove(Future<void> Function(Backend b) remove) async {
    final l10n = AppLocalizations.of(context);
    if (!await _confirm(
      title: l10n.memoryNoteRemoveTitle,
      body: l10n.memoryNoteRemoveBody,
      action: l10n.memoryNoteRemove,
    )) {
      return;
    }
    await _run(() async {
      await remove(ref.read(backendProvider)!);
      ref.invalidate(memoryNotesProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final consent = ref.watch(memoryNotesConsentProvider);
    final error = [
      if (_error case final e?) ...[
        ErrorPanel(aiErrorText(l10n, e)),
        const SizedBox(height: AppTokens.gap),
      ],
    ];

    if (consent.value != true) {
      if (!consent.hasValue) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoPanel(
            icon: Icons.edit_note_rounded,
            title: l10n.memoryNotesOffTitle,
            body: l10n.memoryNotesOffBody,
            tone: BadgeTone.lilac,
          ),
          const SizedBox(height: AppTokens.gap),
          ...error,
          FilledButton.tonalIcon(
            onPressed: _busy ? null : () => _setConsent(true),
            icon: const Icon(Icons.edit_note_rounded),
            label: Text(_busy ? l10n.saving : l10n.memoryNotesTurnOn),
          ),
        ],
      );
    }

    final notes = ref.watch(memoryNotesProvider);
    final now = widget.now ?? DateTime.now();
    final topics = notes.value?.shownTopics(now) ?? const <TopicNote>[];
    final events = notes.value?.shownEvents ?? const <LifeEventNote>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...error,
        if (notes.hasError && !notes.isLoading) ...[
          ErrorPanel(aiErrorText(l10n, notes.error!)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(memoryNotesProvider),
            child: Text(l10n.tryAgain),
          ),
        ] else if (!notes.hasValue)
          const Center(child: CircularProgressIndicator())
        else if (topics.isEmpty && events.isEmpty)
          InfoPanel(
            icon: Icons.edit_note_rounded,
            body: l10n.memoryNotesEmpty,
            tone: BadgeTone.lilac,
          )
        else ...[
          if (topics.isNotEmpty) ...[
            Semantics(
              header: true,
              child: Text(l10n.memoryNotesTitle, style: text.titleLarge),
            ),
            const SizedBox(height: 12),
            for (final t in topics) ...[
              NoteCard(
                icon: noteIcon(t.kind),
                title: noteLabel(l10n, t),
                description: l10n.memoryNotesMentions(t.mentions),
                busy: _busy,
                onTell: () => context.push(
                  tellStoryRoute(noteTopic(t), noteLabel(l10n, t)),
                ),
                onRemove: () => _remove((b) => b.removeTopicNote(t.id)),
              ),
              const SizedBox(height: AppTokens.gap),
            ],
          ],
          if (events.isNotEmpty) ...[
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(l10n.memoryEventsTitle, style: text.titleLarge),
            ),
            const SizedBox(height: 12),
            for (final e in events) ...[
              NoteCard(
                icon: eventIcon(e.type),
                title: eventLabel(l10n, e.type),
                topLine: [
                  if (e.year case final y?) l10n.eventYear(y),
                  if (e.age case final a?) l10n.eventAge(a),
                ].join(' · '),
                description: l10n.eventQuote(e.quote),
                busy: _busy,
                onTell: () => context.push(
                  tellStoryRoute(
                    e.type.topic,
                    [
                      eventLabel(l10n, e.type),
                      if (e.year case final y?) '$y',
                    ].join(' '),
                  ),
                ),
                onRemove: () => _remove((b) => b.removeEventNote(e.id)),
              ),
              const SizedBox(height: AppTokens.gap),
            ],
          ],
          Text(l10n.memoryNotesHow, style: text.bodyLarge),
        ],
        const SizedBox(height: AppTokens.gap),
        TextButton.icon(
          onPressed: _busy ? null : () => _setConsent(false),
          icon: const Icon(Icons.edit_off_rounded),
          label: Text(l10n.memoryNotesTurnOff),
        ),
      ],
    );
  }
}

/// One note: what it is, then "Tell this story" and "Remove" as two clear
/// buttons (no swipe or long press).
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTell,
    required this.onRemove,
    this.topLine = '',
    this.busy = false,
  });

  final IconData icon;
  final String title;
  final String topLine;
  final String description;
  final VoidCallback onTell;
  final VoidCallback onRemove;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius),
        border: Border.all(color: colors.divider, width: AppTokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: AppTokens.iconSize, color: colors.muted),
                    const SizedBox(width: 12),
                    Expanded(child: Text(title, style: text.titleMedium)),
                  ],
                ),
                if (topLine.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    topLine,
                    style: text.bodyLarge?.copyWith(color: colors.muted),
                  ),
                ],
                const SizedBox(height: 4),
                Text(description, style: text.bodyLarge),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.gap),
          OutlinedButton.icon(
            onPressed: busy ? null : onTell,
            icon: const Icon(Icons.auto_stories_rounded),
            label: Text(l10n.memoryTellThis),
          ),
          const SizedBox(height: AppTokens.gap),
          TextButton.icon(
            onPressed: busy ? null : onRemove,
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(l10n.memoryNoteRemove),
          ),
        ],
      ),
    );
  }
}
