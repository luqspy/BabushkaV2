import 'dart:async';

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

/// One chat: a family chat (senior and linked caregiver), a chat between two
/// friends (Sprint 6.1), or a group.
///
/// In one-to-one chats she sees "Aminah is typing…" and, under her latest
/// message, Sent, Delivered or Seen, always as an icon and a word.
///
/// Messages arrive by themselves (Realtime). Every message is a button:
/// tapping it (never holding or swiping) opens its options: copy, remove
/// your own, and in groups report or block the sender. A message being sent
/// says "Sending…"; one that failed says "Not sent. Tap to try again." and
/// keeps its words (G15).
class ChatScreen extends ConsumerWidget {
  /// The chat with linked family member or friend [otherId]. [draft] starts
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
        ref
            .watch(friendsProvider)
            .value
            ?.where((f) => f.id == otherId)
            .firstOrNull
            ?.name ??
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

  // Typing (one-to-one chats only). Never stored anywhere.
  StreamSubscription<ChatSignal>? _signals;
  Timer? _typingTimer;
  bool _otherTyping = false;
  DateTime? _typingSentAt;

  bool get _isGroup => widget.kind == ConversationKind.channel;

  @override
  void initState() {
    super.initState();
    if (!_isGroup) {
      _signals = ref
          .read(backendProvider)
          ?.chatSignals(widget.conversationId)
          .listen(_onSignal, onError: (Object _) {});
      _controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _signals?.cancel();
    _typingTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// "is typing…" shows for 5 seconds after their last signal, and goes as
  /// soon as their message arrives or they close the chat.
  void _onSignal(ChatSignal signal) {
    if (!mounted) return;
    _typingTimer?.cancel();
    setState(() => _otherTyping = signal == ChatSignal.typing);
    if (signal == ChatSignal.typing) {
      _typingTimer = Timer(const Duration(seconds: 5), () {
        if (mounted) setState(() => _otherTyping = false);
      });
    }
  }

  /// Tells the other person she is typing, at most once every 2 seconds.
  void _onTextChanged() {
    if (_controller.text.trim().isEmpty) return;
    final now = DateTime.now();
    final last = _typingSentAt;
    if (last != null && now.difference(last) < const Duration(seconds: 2)) {
      return;
    }
    _typingSentAt = now;
    _backend.sendTyping(widget.conversationId).catchError((_) {});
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
      // Their message arrived: they have stopped typing.
      if (_otherTyping && messages.last.senderId != _backend.currentUserId) {
        _typingTimer?.cancel();
        setState(() => _otherTyping = false);
      }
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

  /// A result she must read stays until she closes it (not a timed toast).
  Future<void> _tell(String words) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(words),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context).done),
        ),
      ],
    ),
  );

  /// A one-to-one chat between two older people: friends, not family.
  bool _isFriendChat(Map<String, ChatPerson> people) {
    if (_isGroup) return false;
    final me = people[_backend.currentUserId];
    final other = people.values
        .where((p) => p.id != _backend.currentUserId)
        .firstOrNull;
    return (me?.isOlder ?? false) && (other?.isOlder ?? false);
  }

  Future<void> _befriend(ChatPerson person) async {
    final l10n = AppLocalizations.of(context);
    try {
      final result = await _backend.requestFriend(person.id);
      ref.invalidate(chatPeopleProvider(widget.conversationId));
      ref.invalidate(friendsProvider);
      if (!mounted) return;
      await _tell(switch (result) {
        FriendRequestResult.sent => l10n.friendSentTo(person.name),
        FriendRequestResult.accepted => l10n.friendNowFriends(person.name),
        FriendRequestResult.refused => l10n.friendRefused(person.name),
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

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

  Future<void> _options(
    Message m,
    ChatPerson? sender, {
    required bool friendChat,
  }) async {
    final l10n = AppLocalizations.of(context);
    final mine = m.senderId == ref.read(backendProvider)?.currentUserId;
    final other = !mine && sender != null;
    // Report and Block are for groups and friends. Family are linked by her
    // own code; removing the link is the way out there.
    final safety = _isGroup || friendChat;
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
              if (_isGroup &&
                  other &&
                  sender.canBefriend &&
                  sender.friendship != FriendState.friend &&
                  sender.friendship != FriendState.outgoing)
                (
                  _Option.befriend,
                  Icons.person_add_alt_1_rounded,
                  l10n.groupAddFriend(sender.name),
                ),
              if (safety && other && !m.removed)
                (_Option.report, Icons.flag_outlined, l10n.messageReport),
              // Moderators keep groups safe, so their posts stay visible.
              if (safety && other && !sender.blocked && !sender.isModerator)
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
      case _Option.befriend:
        await _befriend(sender!);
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

  String? _cannotPostText(
    AppLocalizations l10n,
    Map<String, ChatPerson> people,
  ) {
    final summary = ref
        .watch(conversationsProvider)
        .value
        ?.where((c) => c.id == widget.conversationId)
        .firstOrNull;
    if (summary == null || summary.canPost) return null;
    // Paused by an admin (Sprint 7): groups and friends are closed.
    final paused = ref.watch(profileProvider).value?.isSuspended ?? false;
    if (paused && (_isGroup || _isFriendChat(people))) {
      return l10n.chatCantSendPaused;
    }
    if (_isGroup) return l10n.chatCantSendBanned;
    final other = people.values
        .where((p) => p.id != _backend.currentUserId)
        .firstOrNull;
    if ((other?.blocked ?? false) || widget.stillLinked) {
      return l10n.chatCantSendBlocked;
    }
    // Between two older people it was a friendship (a block ends one too).
    if (_isFriendChat(people)) {
      // Still friends, so the other person's account is paused.
      final stillFriends = (ref.watch(friendsProvider).value ?? const []).any(
        (f) => f.id == other?.id && f.state == FriendState.friend,
      );
      return stillFriends ? l10n.chatClosedForNow : l10n.chatCantSendFriend;
    }
    return l10n.chatCantSendLink;
  }

  /// Sent, Delivered or "Seen 10:42" for her latest message.
  Widget? _status(
    AppLocalizations l10n,
    Message m,
    ChatMarks? marks,
    DateTime now,
  ) {
    if (marks == null) return null;
    final (icon, words, strong) = !marks.readAt.isBefore(m.at)
        ? (
            Icons.done_all_rounded,
            l10n.chatStatusSeen(chatTimeText(context, marks.readAt, now)),
            true,
          )
        : !marks.deliveredAt.isBefore(m.at)
        ? (Icons.done_all_rounded, l10n.chatStatusDelivered, false)
        : (Icons.done_rounded, l10n.chatStatusSent, false);
    return _StatusLine(icon: icon, words: words, strong: strong);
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
    final cannotPost = _cannotPostText(l10n, people);
    final friendChat = _isFriendChat(people);
    final marks = _isGroup
        ? null
        : ref.watch(chatMarksProvider(widget.conversationId)).value;
    // The status shows under her latest message only, as WhatsApp does.
    final latestMine = _outgoing.isNotEmpty
        ? null
        : list.where((m) => m.senderId == me && !m.removed).lastOrNull;
    final otherName =
        widget.otherName ??
        people.values.where((p) => p.id != me).firstOrNull?.name ??
        widget.title;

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
              onTap: () =>
                  _options(m, people[m.senderId], friendChat: friendChat),
            ),
            if (m == latestMine)
              if (_status(l10n, m, marks, now) case final status?) ...[
                const SizedBox(height: 4),
                status,
              ],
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
          if (_otherTyping && cannotPost == null) ...[
            _TypingLine(name: otherName),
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

enum _Option { copy, remove, report, block, befriend }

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

/// "Seen 10:42" under her latest message: a tick icon and the words, right
/// aligned under her bubble. Seen is bold, so it never relies on colour.
class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.icon,
    required this.words,
    required this.strong,
  });

  final IconData icon;
  final String words;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final colors = BabushkaColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = strong ? scheme.primary : colors.muted;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: color,
      fontWeight: strong ? FontWeight.w700 : null,
    );
    return Padding(
      padding: const EdgeInsets.only(left: AppTokens.gap * 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 6),
          Flexible(child: Text(words, style: style)),
        ],
      ),
    );
  }
}

/// "Aminah is typing…" with three dots that fade in turn. The words always
/// show; the dots stay still when the phone asks for less motion.
class _TypingLine extends StatefulWidget {
  const _TypingLine({required this.name});

  final String name;

  @override
  State<_TypingLine> createState() => _TypingLineState();
}

class _TypingLineState extends State<_TypingLine>
    with SingleTickerProviderStateMixin {
  late final _dots = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _dots
        ..stop()
        ..value = 1;
    } else if (!_dots.isAnimating) {
      _dots.repeat();
    }
  }

  @override
  void dispose() {
    _dots.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final words = l10n.chatTyping(widget.name);
    return Semantics(
      container: true,
      liveRegion: true,
      label: words,
      excludeSemantics: true,
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _dots,
            builder: (context, _) => Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Opacity(
                      opacity: _dots.isAnimating
                          ? 0.3 +
                                0.7 *
                                    (1 -
                                        ((_dots.value * 3 - i) % 3).clamp(0, 1))
                          : 1,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colors.muted,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              words,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: colors.muted),
            ),
          ),
        ],
      ),
    );
  }
}
