import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/ai_models.dart';
import '../../core/backend/backend.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/paused_notice.dart';
import '../../l10n/gen/app_localizations.dart';
import '../learn/learning_format.dart';
import '../learn/read_aloud.dart';
import 'ai_shared.dart';

/// "Is this a scam?": paste or type a message, get a verdict in words with
/// the reasons and what to do. Never a plain "safe". Nothing is saved.
class ScamCheckScreen extends StatelessWidget {
  const ScamCheckScreen({super.key});

  @override
  Widget build(BuildContext context) => AiConsentGate(
    title: AppLocalizations.of(context).tileScamCheck,
    child: const _ScamCheck(),
  );
}

class _ScamCheck extends ConsumerStatefulWidget {
  const _ScamCheck();

  @override
  ConsumerState<_ScamCheck> createState() => _ScamCheckState();
}

class _ScamCheckState extends ConsumerState<_ScamCheck> {
  final _controller = TextEditingController();
  final _resultKey = GlobalKey();
  bool _busy = false;
  String? _problem;
  Object? _error;
  ScamResult? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _showResult() async {
    await WidgetsBinding.instance.endOfFrame;
    final context = _resultKey.currentContext;
    if (context == null || !context.mounted) return;
    await Scrollable.ensureVisible(
      context,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _paste() async {
    final l10n = AppLocalizations.of(context);
    String text;
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      text = data?.text?.trim() ?? '';
    } on Exception {
      // Some browsers refuse to share the clipboard: same as nothing copied.
      text = '';
    }
    if (!mounted) return;
    setState(() {
      if (text.isEmpty) {
        _problem = l10n.pasteEmpty;
      } else {
        _controller.text = text;
        _problem = null;
      }
    });
  }

  Future<void> _check() async {
    final l10n = AppLocalizations.of(context);
    final text = _controller.text.trim();
    if (_busy) return;
    if (text.isEmpty) {
      setState(() => _problem = l10n.messageEmpty);
      return;
    }
    final language = languageOf(context);
    setState(() {
      _busy = true;
      _problem = null;
      _error = null;
      _result = null;
    });
    try {
      final result = await ref
          .read(backendProvider)!
          .checkScam(text, language: language);
      if (!mounted) return;
      setState(() => _result = result);
    } catch (e) {
      if (!mounted) return;
      if (e case AiException(problem: AiProblem.noConsent)) {
        ref.invalidate(aiConsentProvider);
      }
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    _showResult();
  }

  void _again() => setState(() {
    _controller.clear();
    _result = null;
    _error = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final result = _result;

    return AppPage(
      title: l10n.tileScamCheck,
      children: [
        const PausedNotice(),
        Text(l10n.scamIntro, style: text.bodyLarge),
        const SizedBox(height: AppTokens.gap),
        if (result == null) ...[
          Text(l10n.scamMessageLabel, style: text.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            minLines: 5,
            maxLines: 12,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(errorText: _problem, errorMaxLines: 4),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy ? null : _paste,
            icon: const Icon(Icons.content_paste_rounded),
            label: Text(l10n.paste),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _busy ? () {} : _check,
            icon: _busy
                ? SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  )
                : const Icon(Icons.search_rounded),
            label: Text(_busy ? l10n.checking : l10n.checkMessage),
          ),
          if (_error case final error?) ...[
            const SizedBox(height: AppTokens.gap),
            KeyedSubtree(
              key: _resultKey,
              child: ErrorPanel(aiErrorText(l10n, error)),
            ),
          ],
        ] else ...[
          KeyedSubtree(key: _resultKey, child: _Verdict(result)),
          const SizedBox(height: AppTokens.gap),
          if (result.masked) ...[
            const MaskedNote(),
            const SizedBox(height: AppTokens.gap),
          ],
          InfoPanel(
            icon: Icons.account_balance_rounded,
            body: l10n.scamIfLost,
            tone: BadgeTone.amber,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => callNumber('997'),
            icon: const Icon(Icons.call_rounded),
            label: Text(l10n.call997),
          ),
          const SizedBox(height: AppTokens.gap),
          Text(l10n.scamAiNote, style: text.bodyMedium),
          const SizedBox(height: AppTokens.gap),
          FilledButton.icon(
            onPressed: _again,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.checkAnother),
          ),
        ],
      ],
    );
  }
}

/// Icon, word and colour together, then why and what to do.
class _Verdict extends StatelessWidget {
  const _Verdict(this.result);

  final ScamResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme;
    final (title, icon, fill, ink, iconColour) = switch (result.verdict) {
      ScamVerdict.likelyScam => (
        l10n.scamLikely,
        Icons.gpp_bad_rounded,
        scheme.error,
        scheme.onError,
        scheme.onError,
      ),
      ScamVerdict.suspicious => (
        l10n.scamSuspicious,
        Icons.warning_amber_rounded,
        colors.panelFill(BadgeTone.amber),
        scheme.onSurface,
        colors.badgeIcons[BadgeTone.amber]!,
      ),
      ScamVerdict.noClearSigns => (
        l10n.scamNoSigns,
        Icons.info_outline_rounded,
        colors.panelFill(BadgeTone.sky),
        scheme.onSurface,
        colors.badgeIcons[BadgeTone.sky]!,
      ),
    };
    final heading = style.titleMedium?.copyWith(color: ink);
    final body = style.bodyLarge?.copyWith(color: ink);

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppTokens.cardPadding),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppTokens.radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 40, color: iconColour),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: style.titleLarge?.copyWith(color: ink),
                  ),
                ),
              ],
            ),
            if (result.verdict == ScamVerdict.noClearSigns) ...[
              const SizedBox(height: 8),
              Text(l10n.scamNoSignsNote, style: body),
            ],
            if (result.reasons.isNotEmpty) ...[
              const SizedBox(height: AppTokens.gap),
              Text(l10n.scamWhy, style: heading),
              const SizedBox(height: 4),
              for (final r in result.reasons)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•  ', style: body),
                      Expanded(child: Text(r, style: body)),
                    ],
                  ),
                ),
            ],
            if (result.advice.isNotEmpty) ...[
              const SizedBox(height: AppTokens.gap),
              Text(l10n.scamWhatToDo, style: heading),
              const SizedBox(height: 4),
              Text(result.advice, style: body),
            ],
            const SizedBox(height: AppTokens.gap),
            ReadAloudButton(
              parts: [title, ...result.reasons, result.advice],
              explainMissing: false,
            ),
          ],
        ),
      ),
    );
  }
}
