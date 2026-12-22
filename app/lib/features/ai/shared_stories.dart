import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/ai_models.dart';
import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../learn/read_aloud.dart';
import 'memory_book.dart';

// Family side of the memory book (Sprint 5.5): only the stories the senior
// chose to share with this family member, newest first. They can read or
// listen, send a heart, or reply in Family chat (Sprint 6).

/// Stories [seniorId] shared with the signed-in family member.
final sharedStoriesProvider = FutureProvider.family<List<SharedStory>, String>((
  ref,
  seniorId,
) async {
  await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (backend == null) {
    throw const BackendException(BackendError.unknown, 'No server');
  }
  final changes = backend.storyChanges().listen((_) => ref.invalidateSelf());
  ref.onDispose(changes.cancel);
  return backend.fetchSharedStories(seniorId: seniorId);
});

String _errorText(AppLocalizations l10n, Object e) =>
    e is BackendException ? backendErrorText(l10n, e.error) : l10n.errUnknown;

/// Caregiver home: "Mak Siti shared a story with you" while one is unread.
class StoryBanner extends ConsumerWidget {
  const StoryBanner({super.key, required this.link});

  final Link link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = [
      for (final s
          in ref.watch(sharedStoriesProvider(link.seniorId)).value ??
              const <SharedStory>[])
        if (!s.seen) s,
    ];
    if (unread.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final base = '/caregiver/senior/${link.seniorId}/stories';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.gap),
      child: ActionCard(
        icon: Icons.auto_stories_rounded,
        tone: BadgeTone.lilac,
        title: l10n.storyBanner(link.otherName),
        description: unread.length == 1
            ? unread.first.title
            : l10n.storyNewCount(unread.length),
        onTap: () => context.push(
          unread.length == 1 ? '$base/${unread.first.id}' : base,
        ),
      ),
    );
  }
}

/// The status line for the Stories card on the senior's page.
String storiesStatus(AppLocalizations l10n, AsyncValue<List<SharedStory>> s) =>
    switch (s) {
      AsyncValue(:final value?) when value.isEmpty => l10n.storiesNone,
      AsyncValue(:final value?) when value.any((x) => !x.seen) =>
        l10n.storyNewCount(value.where((x) => !x.seen).length),
      AsyncValue(:final value?) => l10n.storiesCount(value.length),
      AsyncValue(hasError: true) => l10n.statusUnavailable,
      _ => l10n.loading,
    };

/// All the stories one senior shared with this family member.
class SharedStoriesScreen extends ConsumerWidget {
  const SharedStoriesScreen({super.key, required this.seniorId});

  final String seniorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(linksProvider).value ?? const <Link>[];
    final name =
        links.where((l) => l.seniorId == seniorId).firstOrNull?.otherName ?? '';
    final stories = ref.watch(sharedStoriesProvider(seniorId));
    return AppPage(
      title: l10n.storiesTitle(name),
      children: [
        switch (stories) {
          AsyncValue(:final value?) when value.isEmpty => InfoPanel(
            icon: Icons.auto_stories_rounded,
            body: l10n.storiesEmpty(name),
            tone: BadgeTone.lilac,
          ),
          AsyncValue(:final value?) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final s in value) ...[
                ActionCard(
                  icon: topicIcon(s.topic),
                  tone: BadgeTone.lilac,
                  topLine: storyDate(context, s.sharedAt),
                  title: s.title,
                  description: topicLabel(l10n, s.topic),
                  status: s.seen
                      ? null
                      : StatusLabel(
                          icon: Icons.fiber_new_rounded,
                          text: l10n.storyNew,
                          color: BabushkaColors.of(
                            context,
                          ).badgeIcons[BadgeTone.lilac]!,
                        ),
                  onTap: () => context.push(
                    '/caregiver/senior/$seniorId/stories/${s.id}',
                  ),
                ),
                const SizedBox(height: AppTokens.gap),
              ],
            ],
          ),
          AsyncValue(:final error?) when !stories.isLoading => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErrorPanel(_errorText(l10n, error)),
              const SizedBox(height: AppTokens.gap),
              FilledButton(
                onPressed: () =>
                    ref.invalidate(sharedStoriesProvider(seniorId)),
                child: Text(l10n.tryAgain),
              ),
            ],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}

/// One shared story: read or listen, a heart, and a reply in Family chat.
/// Opening it marks it read.
class SharedStoryScreen extends ConsumerStatefulWidget {
  const SharedStoryScreen({
    super.key,
    required this.seniorId,
    required this.storyId,
  });

  final String seniorId;
  final String storyId;

  @override
  ConsumerState<SharedStoryScreen> createState() => _SharedStoryScreenState();
}

class _SharedStoryScreenState extends ConsumerState<SharedStoryScreen> {
  bool _marked = false;
  bool _busy = false;
  BackendError? _error;

  void _markSeen(SharedStory story) {
    if (_marked || story.seen) return;
    _marked = true;
    ref
        .read(backendProvider)!
        .markStorySeen(story.id)
        .then((_) => ref.invalidate(sharedStoriesProvider(widget.seniorId)))
        .catchError((_) {});
  }

  Future<void> _heart(SharedStory story) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(backendProvider)!
          .setStoryHeart(story.id, hearted: !story.hearted);
      ref.invalidate(sharedStoriesProvider(widget.seniorId));
      await ref.read(sharedStoriesProvider(widget.seniorId).future);
    } on BackendException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final stories = ref.watch(sharedStoriesProvider(widget.seniorId));
    final story = stories.value
        ?.where((s) => s.id == widget.storyId)
        .firstOrNull;
    final links = ref.watch(linksProvider).value ?? const <Link>[];
    final name =
        links
            .where((l) => l.seniorId == widget.seniorId)
            .firstOrNull
            ?.otherName ??
        '';

    if (story == null) {
      return AppPage(
        title: l10n.storiesTitle(name),
        children: [
          if (stories.hasValue)
            InfoPanel(
              icon: Icons.info_outline_rounded,
              body: l10n.storyNoLongerShared(name),
            )
          else if (stories.hasError && !stories.isLoading)
            ErrorPanel(_errorText(l10n, stories.error!))
          else
            const Center(child: CircularProgressIndicator()),
        ],
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _markSeen(story));

    return AppPage(
      lead: l10n.storyBy(name),
      title: story.title,
      subtitle:
          '${topicLabel(l10n, story.topic)} · ${storyDate(context, story.sharedAt)}',
      children: [
        ReadAloudButton(parts: [story.title, story.body]),
        const SizedBox(height: AppTokens.gap),
        SelectableText(story.body, style: text.bodyLarge),
        const SizedBox(height: AppTokens.gap * 2),
        if (_error != null) ...[
          ErrorPanel(backendErrorText(l10n, _error!)),
          const SizedBox(height: AppTokens.gap),
        ],
        if (story.hearted) ...[
          InfoPanel(
            icon: Icons.favorite_rounded,
            body: l10n.heartSent(name),
            tone: BadgeTone.lilac,
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _busy ? null : () => _heart(story),
            child: Text(l10n.heartTakeBack),
          ),
        ] else
          FilledButton.icon(
            onPressed: _busy ? null : () => _heart(story),
            icon: const Icon(Icons.favorite_rounded),
            label: Text(_busy ? l10n.saving : l10n.heartSend(name)),
          ),
        const SizedBox(height: 12),
        // A reply goes to Family chat with the story's title, so she knows
        // what it is about. The caregiver writes the rest and sends it.
        OutlinedButton.icon(
          onPressed: () => context.push(
            Uri(
              path: '/caregiver/senior/${widget.seniorId}/chat',
              queryParameters: {'draft': l10n.storyReplyDraft(story.title)},
            ).toString(),
          ),
          icon: const Icon(Icons.chat_rounded),
          label: Text(l10n.storyReply),
        ),
      ],
    );
  }
}
