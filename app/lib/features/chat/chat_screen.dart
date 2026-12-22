import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/chat_models.dart';
import '../../core/clock.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import '../ai/ai_shared.dart';
import 'chat_providers.dart';
import 'report_sheet.dart';

/// One chat: a family chat (senior and linked caregiver) or a group.
///
/// Messages arrive by themselves (Realtime). Every message is a button:
/// tapping it (never holding or swiping) opens its options: copy, remove
/// your own, and in groups report or block the sender. A message being sent
/// says "Sending…"; one that failed says "Not sent. Tap to try again." and
/// keeps its words (G15).
class ChatScreen extends ConsumerWidget {
  /// The family chat with linked family member [otherId]. [draft] starts
  /// the text box (a nudge from the AI friend, or a reply to a story); she
  /// edits it and sends it herself.
  const ChatScreen.family({super.key, required String otherId, this.draft})
    : _otherId = otherId,
      _channelId = null;

  /// A group. Until she has joined it, it says what the group is about and
  /// offers Join; a group that no longer exists says so.
  const ChatScreen.group({super.key, required String channelId})
    : _channelId = channelId,
      _otherId = null,
      draft = null;

  final String? _otherId;
  final String? _channelId;
  final String? draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (_channelId case final channelId?) {
      final channels = ref.watch(channelsProvider);
      final channel = channels.value
          ?.where((c) => c.id == channelId)
          .firstOrNull;
      final language = Localizations.localeOf(context).languageCode;
      if (channel != null && channel.joined) {
        return _Chat(
          conversationId: channelId,
          kind: ConversationKind.channel,
          title: channel.title.of(language),
        );
      }
      return _GroupOutside(channel: channel, channels: channels);
    }
    final otherId = _otherId!;
    final links = ref.watch(linksProvider).value ?? const [];
    final link = links
        .where((l) => l.caregiverId == otherId || l.seniorId == otherId)
        .firstOrNull;
    final id = ref.watch(familyChatIdProvider(otherId));
    final name =
        link?.otherName ??
        ref
            .watch(conversationsProvider)
            .value
            ?.where((c) => c.otherId == otherId)
            .firstOrNull
            ?.otherName ??
        l10n.tileChat;
    if (id.hasValue) {
      return _Chat(
        conversationId: id.value!,
        kind: ConversationKind.direct,
        title: name,
        otherName: name,
        stillLinked: link != null,
        draft: draft,
      );
    }
    return AppPage(
      title: name,
      children: [
        if (id.hasError) ...[
          ErrorPanel(errorText(l10n, id.error)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(familyChatIdProvider(otherId)),
            child: Text(l10n.tryAgain),
          ),
        ] else
          const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}

/// A group she is not in: loading, missing, or "Join this group".
class _GroupOutside extends ConsumerStatefulWidget {
  const _GroupOutside({required this.channel, required this.channels});

  final Channel? channel;
  final AsyncValue<List<Channel>> channels;

  @override
  ConsumerState<_GroupOutside> createState() => _GroupOutsideState();
}

class _GroupOutsideState extends ConsumerState<_GroupOutside> {
  bool _busy = false;
  Object? _error;

  Future<void> _join(Channel c) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(backendProvider)!.joinChannel(c.id);
      ref.invalidate(channelsProvider);
      ref.invalidate(conversationsProvider);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;
    final c = widget.channel;
    final channels = widget.channels;
    return AppPage(
      title: c?.title.of(language) ?? l10n.groupsTitle,
      children: [
        if (_error case final error?) ...[
          ErrorPanel(errorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
        ],
        if (c != null) ...[
          Text(c.description.of(language), style: text.bodyLarge),
          const SizedBox(height: 4),
          Text(l10n.groupMembers(c.members), style: text.bodyMedium),
          const SizedBox(height: AppTokens.gap),
          InfoPanel(
            icon: Icons.shield_outlined,
            tone: BadgeTone.amber,
            body: l10n.groupsSafety,
          ),
          const SizedBox(height: AppTokens.gap),
          FilledButton.icon(
            onPressed: _busy ? null : () => _join(c),
            icon: const Icon(Icons.group_add_rounded),
            label: Text(l10n.groupJoin),
          ),
        ] else if (channels.hasError && !channels.hasValue) ...[
          ErrorPanel(errorText(l10n, channels.error)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(channelsProvider),
            child: Text(l10n.tryAgain),
          ),
        ] else if (!channels.hasValue)
          const Center(child: CircularProgressIndicator())
        else ...[
          InfoPanel(icon: Icons.info_outline_rounded, body: l10n.groupMissing),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => context.go('/senior/groups'),
            child: Text(l10n.groupsSeeAll),
          ),
        ],
      ],
    );
  }
}

/// A message on its way, or one that could not be sent.
class _Outgoing {
  _Outgoing(this.text);

  final String text;
  Object? error;
}

class _Chat extends ConsumerStatefulWidget {
  const _Chat({
    required this.conversationId,
    required this.kind,
    required this.title,
    this.otherName,
    this.stillLinked = true,
    this.draft,
  });

  final String conversationId;
  final ConversationKind kind;
  final String title;
  final String? otherName;
  final bool stillLinked;
  final String? draft;

  @override
  ConsumerState<_Chat> createState() => _ChatState();
}

class _ChatState extends ConsumerState<_Chat> {
  late final _controller = TextEditingController(text: widget.draft);
  final _composerKey = GlobalKey();
  final _outgoing = <_Outgoing>[];
  String? _problem;
  Object? _error;
  String? _readUpTo;
  String? _shownUpTo;

  bool get _isGroup => widget.kind == ConversationKind.channel;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Backend get _backend => ref.read(backendProvider)!;

  /// Keeps the newest message and the text box in view.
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

  /// Marks the chat read whenever a newer message is on screen.
  void _seen(List<Message> messages) {
    final newest = messages.lastOrNull?.id;
    if (newest != _shownUpTo) {
      _shownUpTo = newest;
      _showComposer();
    }
    if (newest == null || newest == _readUpTo) return;
    _readUpTo = newest;
    _backend.markRead(widget.conversationId).catchError((_) {});
  }

  Future<void> _send([_Outgoing? retry]) async {
    final l10n = AppLocalizations.of(context);
    final text = retry?.text ?? _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _problem = l10n.messageEmpty);
      return;
    }
    final item = retry ?? _Outgoing(text);
    setState(() {
      _problem = null;
      _error = null;
      item.error = null;
      if (retry == null) {
        _outgoing.add(item);
        _controller.clear();
      }
    });
    _showComposer();
    try {
      await _backend.sendMessage(widget.conversationId, text);
      ref.invalidate(messagesProvider(widget.conversationId));
      await ref
          .read(messagesProvider(widget.conversationId).future)
          .catchError((_) => const <Message>[]);
      if (!mounted) return;
      setState(() => _outgoing.remove(item));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        item.error = e;
        _error = e;
      });
    }
  }

  Future<bool> _confirm(String title, String body, String action) async =>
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

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    try {
      await action();
      if (done != null && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(done)));
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _options(Message m, ChatPerson? sender) async {
    final l10n = AppLocalizations.of(context);
    final mine = m.senderId == ref.read(backendProvider)?.currentUserId;
    final other = !mine && sender != null;
    final choice = await showModalBottomSheet<_Option>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.pagePadding,
          0,
          AppTokens.pagePadding,
          AppTokens.pagePadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.messageOptions,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: AppTokens.gap),
            for (final (option, icon, label) in [
              if (!m.removed)
                (_Option.copy, Icons.copy_rounded, l10n.messageCopy),
              if (mine && !m.removed)
                (
                  _Option.remove,
                  Icons.delete_outline_rounded,
                  l10n.messageRemove,
                ),
              if (_isGroup && other && !m.removed)
                (_Option.report, Icons.flag_outlined, l10n.messageReport),
              // Moderators keep groups safe, so their posts stay visible.
              if (_isGroup && other && !sender.blocked && !sender.isModerator)
                (
                  _Option.block,
                  Icons.block_rounded,
                  l10n.blockPerson(sender.name),
                ),
            ]) ...[
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, option),
                icon: Icon(icon),
                label: Text(label),
              ),
              const SizedBox(height: 12),
            ],
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case _Option.copy:
        await Clipboard.setData(ClipboardData(text: m.body));
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.messageCopied)));
        }
      case _Option.remove:
        if (await _confirm(
          l10n.messageRemoveTitle,
          l10n.messageRemoveBody,
          l10n.messageRemoveAction,
        )) {
          await _run(() => _backend.removeMessage(m.id));
        }
      case _Option.report:
        final sent = await showReportSheet(
          context,
          name: sender!.name,
          onSend: (category, note) => _backend.report(
            messageId: m.id,
            userId: sender.id,
            conversationId: widget.conversationId,
            category: category,
            note: note,
          ),
        );
        if (sent && mounted) {
          await _offerBlock(sender, l10n.reportSent);
        }
      case _Option.block:
        await _block(sender!);
    }
  }

  /// After a report: "Thank you" and, unless already blocked, Block.
  Future<void> _offerBlock(ChatPerson sender, String thanks) async {
    final l10n = AppLocalizations.of(context);
    final block = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(thanks),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          if (!sender.blocked && !sender.isModerator)
            OutlinedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.blockPerson(sender.name)),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
    if (block == true && mounted) await _block(sender);
  }

  Future<void> _block(ChatPerson person) async {
    final l10n = AppLocalizations.of(context);
    if (!await _confirm(
      l10n.blockTitle(person.name),
      l10n.blockBody(person.name),
      l10n.blockAction,
    )) {
      return;
    }
    await _run(
      () => _backend.block(person.id),
      done: l10n.blockDone(person.name),
    );
    ref.invalidate(chatPeopleProvider(widget.conversationId));
  }

  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context);
    if (!await _confirm(
      l10n.groupLeaveTitle(widget.title),
      l10n.groupLeaveBody,
      l10n.groupLeaveAction,
    )) {
      return;
    }
    try {
      await _backend.leaveChannel(widget.conversationId);
      ref.invalidate(channelsProvider);
      ref.invalidate(conversationsProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  String? _cannotPostText(AppLocalizations l10n) {
    final summary = ref
        .watch(conversationsProvider)
        .value
        ?.where((c) => c.id == widget.conversationId)
        .firstOrNull;
    if (summary == null || summary.canPost) return null;
    if (_isGroup) return l10n.chatCantSendBanned;
    return widget.stillLinked
        ? l10n.chatCantSendBlocked
        : l10n.chatCantSendLink;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final me = ref.watch(backendProvider)?.currentUserId;
    final messages = ref.watch(messagesProvider(widget.conversationId));
    final people = {
      for (final p
          in ref.watch(chatPeopleProvider(widget.conversationId)).value ??
              const <ChatPerson>[])
        p.id: p,
    };
    final list = messages.value ?? const <Message>[];
    if (messages.hasValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _seen(list);
      });
    }
    final cannotPost = _cannotPostText(l10n);

    return AppPage(
      title: widget.title,
      children: [
        if (_isGroup)
          InfoPanel(
            icon: Icons.shield_outlined,
            tone: BadgeTone.amber,
            body: l10n.groupsSafety,
          )
        else
          InfoPanel(
            icon: Icons.notifications_off_outlined,
            body: l10n.chatNoAlerts(widget.otherName ?? widget.title),
          ),
        const SizedBox(height: AppTokens.gap * 1.5),
        if (messages.hasError && !messages.hasValue) ...[
          ErrorPanel(errorText(l10n, messages.error)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () =>
                ref.invalidate(messagesProvider(widget.conversationId)),
            child: Text(l10n.tryAgain),
          ),
        ] else if (!messages.hasValue)
          const Center(child: CircularProgressIndicator())
        else ...[
          if (list.isEmpty && _outgoing.isEmpty) ...[
            Text(
              l10n.chatNoMessages,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppTokens.gap),
          ],
          for (final m in list) ...[
            _Bubble(
              mine: m.senderId == me,
              who: m.senderId == me
                  ? l10n.chatYou
                  : people[m.senderId]?.name ?? widget.otherName ?? '',
              when: chatTimeText(context, m.at, now),
              text: m.removed ? l10n.chatRemoved : m.body,
              removed: m.removed,
              onTap: () => _options(m, people[m.senderId]),
            ),
            const SizedBox(height: 12),
          ],
          for (final o in _outgoing) ...[
            _Bubble(
              mine: true,
              who: l10n.chatYou,
              when: o.error == null ? l10n.chatSending : l10n.chatNotSent,
              text: o.text,
              failed: o.error != null,
              onTap: o.error == null ? null : () => _send(o),
            ),
            const SizedBox(height: 12),
          ],
        ],
        if (_error case final error?) ...[
          const SizedBox(height: 4),
          ErrorPanel(errorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
        ],
        if (cannotPost != null)
          InfoPanel(icon: Icons.block_rounded, body: cannotPost)
        else
          Composer(
            key: _composerKey,
            controller: _controller,
            label: _isGroup ? l10n.groupWriteHint : l10n.messageLabel,
            button: l10n.send,
            icon: Icons.send_rounded,
            problem: _problem,
            onSubmit: _send,
            canSpeak: true,
          ),
        if (_isGroup) ...[
          const SizedBox(height: AppTokens.gap * 2),
          OutlinedButton.icon(
            onPressed: _leave,
            icon: const Icon(Icons.logout_rounded),
            label: Text(l10n.groupLeave),
          ),
        ],
      ],
    );
  }
}

enum _Option { copy, remove, report, block }

/// One message. Hers on the right in green, others' on the left in white,
/// each with who and when in words. The whole bubble is one button.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.mine,
    required this.who,
    required this.when,
    required this.text,
    this.removed = false,
    this.failed = false,
    this.onTap,
  });

  final bool mine;
  final String who;
  final String when;
  final String text;
  final bool removed;
  final bool failed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppTokens.radius);
    final fill = mine ? colors.panelFill(BadgeTone.teal) : scheme.surface;

    return Padding(
      padding: EdgeInsets.only(
        left: mine ? AppTokens.gap * 2 : 0,
        right: mine ? 0 : AppTokens.gap * 2,
      ),
      child: Semantics(
        container: true,
        button: onTap != null,
        label: l10n.chatMessageSemantics(who, when, text),
        onTapHint: onTap == null
            ? null
            : (failed ? l10n.tryAgain : l10n.messageOptions),
        excludeSemantics: true,
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: failed
                ? BorderSide(color: scheme.error, width: AppTokens.borderWidth)
                : mine
                ? BorderSide.none
                : BorderSide(
                    color: colors.divider,
                    width: AppTokens.borderWidth,
                  ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppTokens.minSecondaryTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.gap),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (failed) ...[
                          Icon(
                            Icons.error_outline_rounded,
                            color: scheme.error,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(
                            '$who · $when',
                            style: style.bodyMedium?.copyWith(
                              color: failed ? scheme.error : colors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (removed)
                      Row(
                        children: [
                          Icon(Icons.block_rounded, color: colors.muted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              text,
                              style: style.bodyLarge?.copyWith(
                                color: colors.muted,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Text(text, style: style.bodyLarge),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
