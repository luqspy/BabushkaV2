import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/backend/ai_models.dart';
import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/clock.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/speech/speaker.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/paused_notice.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../learn/learning_format.dart';
import '../learn/read_aloud.dart';
import 'ai_shared.dart';
import 'nudge_card.dart';

/// The senior's companion chat, oldest message first.
final companionChatProvider = FutureProvider<List<ChatMessage>>((ref) async {
  await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (backend == null) {
    throw const BackendException(BackendError.unknown, 'No server');
  }
  return backend.fetchCompanionChat();
});

/// "AI friend": a warm chat to ease loneliness. It says plainly that it is a
/// program; crisis words bring up Befrienders and 999 and tell the family
/// that she may need support (never what she wrote).
class CompanionScreen extends StatelessWidget {
  const CompanionScreen({super.key});

  @override
  Widget build(BuildContext context) => AiConsentGate(
    title: AppLocalizations.of(context).navAiFriend,
    child: const _Companion(),
  );
}

class _Companion extends ConsumerStatefulWidget {
  const _Companion();

  @override
  ConsumerState<_Companion> createState() => _CompanionState();
}

class _CompanionState extends ConsumerState<_Companion> {
  final _controller = TextEditingController();
  final _composerKey = GlobalKey();

  /// Sent, waiting for the reply.
  String? _pending;
  Object? _error;
  String? _problem;
  AiReply? _lastReply;
  Nudge? _nudge;
  bool _scrolledOnOpen = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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

  Future<void> _send([String? starter]) async {
    final l10n = AppLocalizations.of(context);
    final text = (starter ?? _controller.text).trim();
    if (_pending != null) return;
    if (text.isEmpty) {
      setState(() => _problem = l10n.messageEmpty);
      return;
    }
    final language = languageOf(context);
    setState(() {
      _pending = text;
      _problem = null;
      _error = null;
      _lastReply = null;
      _nudge = null;
      _controller.clear();
    });
    _showComposer();
    try {
      final reply = await ref
          .read(backendProvider)!
          .sendToCompanion(text, language: language);
      ref.invalidate(companionChatProvider);
      await ref
          .read(companionChatProvider.future)
          .catchError((_) => const <ChatMessage>[]);
      if (!mounted) return;
      setState(() {
        _pending = null;
        _lastReply = reply;
        _nudge = reply.nudge;
      });
      // Talk or type (Sprint 5.5): read the reply aloud by itself when she
      // chose that in Settings, so a whole conversation can be spoken.
      if (ref.read(settingsProvider).readRepliesAloud) {
        final speaker = ref.read(speakerProvider);
        if (await speaker.canSpeak(language) && mounted) {
          speaker.speak(reply.text, languageCode: language);
        }
      }
    } catch (e) {
      if (!mounted) return;
      if (e case AiException(problem: AiProblem.noConsent)) {
        ref.invalidate(aiConsentProvider);
      }
      setState(() {
        _pending = null;
        _error = e;
        if (starter == null) _controller.text = text;
      });
    }
    _showComposer();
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

  Future<void> _deleteChat() async {
    final l10n = AppLocalizations.of(context);
    if (!await _confirm(
      l10n.deleteChatTitle,
      l10n.deleteChatBody,
      l10n.deleteAction,
    )) {
      return;
    }
    try {
      await ref.read(backendProvider)!.clearCompanionChat();
      ref.invalidate(companionChatProvider);
      setState(() {
        _lastReply = null;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = e);
    }
  }

  Future<void> _turnOff() async {
    final l10n = AppLocalizations.of(context);
    if (!await _confirm(
      l10n.aiTurnOffTitle,
      l10n.aiTurnOffBody,
      l10n.aiTurnOffConfirm,
    )) {
      return;
    }
    try {
      await ref
          .read(backendProvider)!
          .recordConsent(ConsentType.aiChat, granted: false);
      if (!mounted) return;
      context.go('/senior');
      ref.invalidate(aiConsentProvider);
    } catch (e) {
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final chat = ref.watch(companionChatProvider);
    final messages = chat.value ?? const <ChatMessage>[];
    if (chat.hasValue && !_scrolledOnOpen && messages.isNotEmpty) {
      _scrolledOnOpen = true;
      _showComposer();
    }
    final lastAi = messages.lastWhereOrNull((m) => !m.fromSenior);

    // Kuro waves until the first message, then sits by quietly (Sprint 5.7).
    final empty = chat.hasValue && messages.isEmpty && _pending == null;

    return AppPage(
      title: l10n.navAiFriend,
      hero: Mascot(
        empty ? MascotPose.wave : MascotPose.idle,
        hideWhenCrowded: true,
      ),
      children: [
        const PausedNotice(),
        InfoPanel(icon: Icons.smart_toy_outlined, body: l10n.aiNotice),
        const SizedBox(height: AppTokens.gap),
        ActionCard(
          icon: Icons.auto_stories_rounded,
          tone: BadgeTone.lilac,
          title: l10n.memoryBook,
          description: l10n.memoryBookHint,
          onTap: () => context.push('/senior/memories'),
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        if (!chat.hasValue && chat.hasError) ...[
          ErrorPanel(aiErrorText(l10n, chat.error!)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(companionChatProvider),
            child: Text(l10n.tryAgain),
          ),
        ] else if (!chat.hasValue)
          const Center(child: CircularProgressIndicator())
        else ...[
          for (final m in messages) ...[
            _Bubble(
              fromSenior: m.fromSenior,
              text: m.text,
              at: m.at,
              readAloud: m == lastAi && _pending == null,
            ),
            const SizedBox(height: 12),
          ],
          if (_pending case final pending?) ...[
            _Bubble(
              fromSenior: true,
              text: pending,
              at: ref.watch(clockProvider)(),
            ),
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
                  Expanded(child: Text(l10n.aiWriting, style: text.bodyLarge)),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.gap),
          ],
          if (_lastReply case final reply? when reply.support) ...[
            SupportPanel(alerted: reply.alerted),
            const SizedBox(height: AppTokens.gap),
          ],
          if (_nudge case final nudge?) ...[
            NudgeCard(
              nudge: nudge,
              onClose: () => setState(() => _nudge = null),
            ),
            const SizedBox(height: AppTokens.gap),
          ],
          if (_lastReply?.masked ?? false) ...[
            const MaskedNote(),
            const SizedBox(height: AppTokens.gap),
          ],
          if (_error case final error?) ...[
            ErrorPanel(aiErrorText(l10n, error)),
            const SizedBox(height: AppTokens.gap),
          ],
          if (messages.isEmpty && _pending == null) ...[
            Text(l10n.companionStarters, style: text.titleMedium),
            const SizedBox(height: 12),
            for (final starter in [
              l10n.starterLonely,
              l10n.starterCheerful,
              l10n.starterPlan,
              l10n.starterMemories,
            ]) ...[
              OutlinedButton(
                onPressed: () => _send(starter),
                child: Text(starter),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: AppTokens.gap),
          ],
          Composer(
            key: _composerKey,
            controller: _controller,
            label: l10n.messageLabel,
            button: l10n.send,
            icon: Icons.send_rounded,
            busy: _pending != null,
            busyText: l10n.aiWriting,
            problem: _problem,
            onSubmit: _send,
            canSpeak: true,
          ),
          const SizedBox(height: AppTokens.gap * 1.5),
          if (messages.isNotEmpty) ...[
            OutlinedButton.icon(
              onPressed: _pending == null ? _deleteChat : null,
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(l10n.deleteChat),
            ),
            const SizedBox(height: 12),
          ],
          TextButton.icon(
            onPressed: _pending == null ? _turnOff : null,
            icon: const Icon(Icons.toggle_off_outlined),
            label: Text(l10n.aiTurnOff),
          ),
        ],
      ],
    );
  }
}

/// One message: the senior's on the right in green, the AI's on the left in
/// white, each with who and when in words, and Read aloud on the newest reply.
/// The AI's replies start with Kuro's head, so it is clear who is talking.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.fromSenior,
    required this.text,
    required this.at,
    this.readAloud = false,
  });

  final bool fromSenior;
  final String text;
  final DateTime at;
  final bool readAloud;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final style = Theme.of(context).textTheme;
    final now = DateTime.now();
    final sameDay =
        now.year == at.year && now.month == at.month && now.day == at.day;
    final when = sameDay
        ? clockText(context, at)
        : '${DateFormat.MMMd(Localizations.localeOf(context).toString()).format(at)}, ${clockText(context, at)}';
    final who = fromSenior ? l10n.chatYou : l10n.navAiFriend;

    return Padding(
      padding: EdgeInsets.only(
        left: fromSenior ? AppTokens.gap * 2 : 0,
        right: fromSenior ? 0 : AppTokens.gap * 2,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppTokens.gap),
        decoration: BoxDecoration(
          color: fromSenior
              ? colors.panelFill(BadgeTone.teal)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppTokens.radius),
          border: fromSenior
              ? null
              : Border.all(color: colors.divider, width: AppTokens.borderWidth),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              container: true,
              label: '$who, $when. $text',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (!fromSenior) ...[
                        const MascotAvatar(),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          '$who · $when',
                          style: style.bodyMedium?.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(text, style: style.bodyLarge),
                ],
              ),
            ),
            if (readAloud) ...[
              const SizedBox(height: 12),
              ReadAloudButton(parts: [text], explainMissing: false),
            ],
          ],
        ),
      ),
    );
  }
}

extension<T> on List<T> {
  T? lastWhereOrNull(bool Function(T) test) {
    for (var i = length - 1; i >= 0; i--) {
      if (test(this[i])) return this[i];
    }
    return null;
  }
}
