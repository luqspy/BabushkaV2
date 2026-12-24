import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/chat_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/paused_notice.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import 'chat_providers.dart';
import 'initial_avatar.dart';
import 'report_sheet.dart';

/// Friends & requests (Sprint 6.1). Three lists in a fixed order: people
/// asking to be her friend (Accept, Decline), her friends (Message, More),
/// and requests she is waiting on (Cancel). Below them she can ask someone
/// by their full phone number, and choose who may ask her.
///
/// There is no name search on purpose: a list of older people's names would
/// help scammers. People are found in a group they share, or by a number
/// they gave her.
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  final _phone = TextEditingController();
  String? _busy;
  String? _phoneProblem;
  Object? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Backend get _backend => ref.read(backendProvider)!;

  void _refresh() {
    ref.invalidate(friendsProvider);
    ref.invalidate(conversationsProvider);
  }

  /// Runs [action] for [key] (a person, or 'phone'), showing a spinner on
  /// that one button and any problem at the top.
  Future<T?> _run<T>(String key, Future<T> Function() action) async {
    setState(() {
      _busy = key;
      _error = null;
    });
    try {
      final result = await action();
      _refresh();
      return result;
    } catch (e) {
      if (mounted) setState(() => _error = e);
      return null;
    } finally {
      if (mounted) setState(() => _busy = null);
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

  Future<void> _askByPhone() async {
    final l10n = AppLocalizations.of(context);
    final number = _phone.text.trim();
    if (number.isEmpty) {
      setState(() => _phoneProblem = l10n.friendPhoneEmpty);
      return;
    }
    setState(() => _phoneProblem = null);
    final result = await _run(
      'phone',
      () => _backend.requestFriendByPhone(number),
    );
    if (result == null || !mounted) return;
    if (result != FriendRequestResult.refused) _phone.clear();
    await _tell(switch (result) {
      FriendRequestResult.sent => l10n.friendSentPhone,
      FriendRequestResult.accepted => l10n.friendNowFriendsPhone,
      FriendRequestResult.refused => l10n.friendRefusedPhone,
    });
  }

  Future<void> _answer(Friend f, {required bool accept}) async {
    final l10n = AppLocalizations.of(context);
    if (!accept &&
        !await _confirm(
          l10n.friendDeclineTitle(f.name),
          l10n.friendDeclineBody(f.name),
          l10n.friendDecline,
        )) {
      return;
    }
    await _run(f.id, () => _backend.answerFriendRequest(f.id, accept: accept));
  }

  Future<void> _more(Friend f) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showModalBottomSheet<_More>(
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
                f.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: AppTokens.gap),
            for (final (option, icon, label) in [
              (_More.remove, Icons.person_remove_rounded, l10n.friendRemove),
              (_More.block, Icons.block_rounded, l10n.blockPerson(f.name)),
              (_More.report, Icons.flag_outlined, l10n.friendReport(f.name)),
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
      case _More.remove:
        if (await _confirm(
          l10n.friendRemoveTitle(f.name),
          l10n.friendRemoveBody,
          l10n.friendRemove,
        )) {
          await _run(f.id, () => _backend.removeFriend(f.id));
        }
      case _More.block:
        if (await _confirm(
          l10n.blockTitle(f.name),
          l10n.blockBody(f.name),
          l10n.blockAction,
        )) {
          await _run(f.id, () => _backend.block(f.id));
          ref.invalidate(blockedProvider);
        }
      case _More.report:
        final sent = await showReportSheet(
          context,
          name: f.name,
          title: l10n.friendReport(f.name),
          onSend: (category, note) =>
              _backend.report(userId: f.id, category: category, note: note),
        );
        if (sent && mounted) await _tell(l10n.reportSent);
    }
  }

  Future<void> _setByPhone(bool allow) async {
    await _run('setting', () => _backend.setFriendRequestsByPhone(allow));
    ref.invalidate(friendRequestsByPhoneProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;
    final friends = ref.watch(friendsProvider);
    final byPhone = ref.watch(friendRequestsByPhoneProvider).value;
    final all = friends.value ?? const <Friend>[];
    List<Friend> withState(FriendState s) =>
        all.where((f) => f.state == s).toList();
    final incoming = withState(FriendState.incoming);
    final mine = withState(FriendState.friend);
    final waiting = withState(FriendState.outgoing);

    Widget header(String words) =>
        Semantics(header: true, child: Text(words, style: text.titleLarge));
    String? shared(Friend f) => f.sharedChannel == null
        ? null
        : l10n.friendsShared(f.sharedChannel!.of(language));

    return AppPage(
      title: l10n.friendsTitle,
      children: [
        const PausedNotice(),
        InfoPanel(
          icon: Icons.shield_outlined,
          tone: BadgeTone.amber,
          body: l10n.friendsSafety,
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        if (_error case final error?) ...[
          ErrorPanel(errorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
        ],
        if (friends.hasError && !friends.hasValue) ...[
          ErrorPanel(errorText(l10n, friends.error)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(friendsProvider),
            child: Text(l10n.tryAgain),
          ),
        ] else if (!friends.hasValue)
          const Center(child: CircularProgressIndicator())
        else ...[
          header(l10n.friendsIncomingHeader(incoming.length)),
          const SizedBox(height: 12),
          if (incoming.isEmpty)
            Text(l10n.friendsNoIncoming, style: text.bodyLarge)
          else
            for (final f in incoming) ...[
              _PersonCard(
                name: f.name,
                detail: shared(f),
                children: [
                  FilledButton.icon(
                    onPressed: _busy == null
                        ? () => _answer(f, accept: true)
                        : null,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.friendAccept),
                  ),
                  const SizedBox(height: AppTokens.gap),
                  OutlinedButton.icon(
                    onPressed: _busy == null
                        ? () => _answer(f, accept: false)
                        : null,
                    icon: const Icon(Icons.close_rounded),
                    label: Text(l10n.friendDecline),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.gap),
            ],
          const SizedBox(height: AppTokens.gap * 1.5),
          header(l10n.friendsListHeader(mine.length)),
          const SizedBox(height: 12),
          if (mine.isEmpty)
            Text(l10n.friendsNoFriends, style: text.bodyLarge)
          else
            for (final f in mine) ...[
              _PersonCard(
                name: f.name,
                detail: shared(f),
                children: [
                  FilledButton.icon(
                    onPressed: () => context.push('/senior/chat/${f.id}'),
                    icon: const Icon(Icons.chat_rounded),
                    label: Text(l10n.friendMessage),
                  ),
                  const SizedBox(height: AppTokens.gap),
                  OutlinedButton.icon(
                    onPressed: _busy == null ? () => _more(f) : null,
                    icon: const Icon(Icons.more_horiz_rounded),
                    label: Text(l10n.friendMore),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.gap),
            ],
          const SizedBox(height: AppTokens.gap * 1.5),
          header(l10n.friendsOutgoingHeader(waiting.length)),
          const SizedBox(height: 12),
          if (waiting.isEmpty)
            Text(l10n.friendsNoOutgoing, style: text.bodyLarge)
          else
            for (final f in waiting) ...[
              _PersonCard(
                name: f.name,
                detail: shared(f),
                children: [
                  OutlinedButton.icon(
                    onPressed: _busy == null
                        ? () => _run(
                            f.id,
                            () => _backend.cancelFriendRequest(f.id),
                          )
                        : null,
                    icon: const Icon(Icons.undo_rounded),
                    label: Text(l10n.friendCancel),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.gap),
            ],
        ],
        const SizedBox(height: AppTokens.gap * 1.5),
        header(l10n.friendAddHeader),
        const SizedBox(height: 8),
        Text(l10n.friendAddBody, style: text.bodyLarge),
        const SizedBox(height: AppTokens.gap),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          decoration: InputDecoration(
            labelText: l10n.friendPhoneLabel,
            errorText: _phoneProblem,
            errorMaxLines: 3,
          ),
          onSubmitted: (_) => _askByPhone(),
        ),
        const SizedBox(height: AppTokens.gap),
        FilledButton.icon(
          onPressed: _busy == null ? _askByPhone : null,
          icon: _busy == 'phone'
              ? SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                )
              : const Icon(Icons.person_add_alt_1_rounded),
          label: Text(l10n.friendSend),
        ),
        const SizedBox(height: AppTokens.gap * 2),
        header(l10n.friendWhoHeader),
        const SizedBox(height: 12),
        ChoiceCard(
          label: l10n.friendWhoPhone,
          selected: byPhone == true,
          onTap: () => _setByPhone(true),
        ),
        const SizedBox(height: 12),
        ChoiceCard(
          label: l10n.friendWhoGroups,
          selected: byPhone == false,
          onTap: () => _setByPhone(false),
        ),
      ],
    );
  }
}

enum _More { remove, block, report }

/// A person: initial, name, what they share, then full-width buttons
/// stacked with room between them (G7, no near-misses).
class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.name, required this.children, this.detail});

  final String name;
  final String? detail;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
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
          Row(
            children: [
              InitialAvatar(name),
              const SizedBox(width: AppTokens.gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: text.titleLarge),
                    if (detail != null)
                      Text(
                        detail!,
                        style: text.bodyMedium?.copyWith(color: colors.muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.gap),
          ...children,
        ],
      ),
    );
  }
}
