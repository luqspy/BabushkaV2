import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backend/ai_models.dart';
import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import 'speak_button.dart';

/// Whether the signed-in senior has agreed to the AI notice.
final aiConsentProvider = FutureProvider<bool>((ref) async {
  await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (backend == null) return false;
  return backend.hasConsent(ConsentType.aiChat);
});

/// When the server says she has not agreed to the AI notice (it was withdrawn
/// on another phone, say), checks again so the notice is shown instead of an
/// error (Sprint 5.6).
void recheckAiConsent(WidgetRef ref, Object error) {
  if (error case AiException(problem: AiProblem.noConsent)) {
    ref.invalidate(aiConsentProvider);
  }
}

/// What went wrong with an AI request, in plain words.
String aiErrorText(AppLocalizations l10n, Object error) {
  if (error is AiException) {
    return switch (error.problem) {
      AiProblem.notConfigured => l10n.aiNotConfigured,
      AiProblem.rateLimited
          when (error.retryAfter ?? Duration.zero) <=
              const Duration(minutes: 10) =>
        l10n.aiWaitMinutes(
          math.max(1, ((error.retryAfter?.inSeconds ?? 60) / 60).ceil()),
        ),
      AiProblem.rateLimited => l10n.aiWaitTomorrow,
      AiProblem.tooLong => l10n.aiTooLong(error.maxLength ?? 1000),
      AiProblem.blocked => l10n.aiBlocked,
      AiProblem.tooShort => l10n.memoryTooShort,
      AiProblem.offline => backendErrorText(l10n, BackendError.offline),
      AiProblem.noConsent => l10n.aiNeedsConsent,
      AiProblem.paused => l10n.aiPaused,
      AiProblem.failed => l10n.aiFailed,
    };
  }
  if (error is BackendException) return backendErrorText(l10n, error.error);
  return l10n.errUnknown;
}

/// The phone app for [number] (digits only).
Future<void> callNumber(String number) =>
    launchUrl(Uri(scheme: 'tel', path: number));

/// Shows [child] once the senior has agreed to the AI notice; before that,
/// the notice itself (PDPA: consent before any text leaves for the AI).
class AiConsentGate extends ConsumerStatefulWidget {
  const AiConsentGate({super.key, required this.title, required this.child});

  /// The feature's own title, shown while loading or on error.
  final String title;
  final Widget child;

  @override
  ConsumerState<AiConsentGate> createState() => _AiConsentGateState();
}

class _AiConsentGateState extends ConsumerState<AiConsentGate> {
  bool _busy = false;
  BackendError? _error;

  Future<void> _agree() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(backendProvider)!
          .recordConsent(ConsentType.aiChat, granted: true);
      ref.invalidate(aiConsentProvider);
    } on BackendException catch (e) {
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _notNow() => context.canPop() ? context.pop() : context.go('/senior');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final consent = ref.watch(aiConsentProvider);
    if (consent.value == true) return widget.child;
    if (consent.hasError && !consent.isLoading) {
      final e = consent.error;
      return AppPage(
        title: widget.title,
        children: [
          ErrorPanel(
            e is BackendException
                ? backendErrorText(l10n, e.error)
                : l10n.errUnknown,
          ),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(aiConsentProvider),
            child: Text(l10n.tryAgain),
          ),
        ],
      );
    }
    if (!consent.hasValue) {
      return AppPage(
        title: widget.title,
        children: const [Center(child: CircularProgressIndicator())],
      );
    }

    Widget point(IconData icon, String body) => Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.gap),
      child: InfoPanel(icon: icon, body: body, tone: BadgeTone.neutral),
    );

    return AppPage(
      title: l10n.aiConsentTitle,
      children: [
        Text(l10n.aiConsentLead, style: text.bodyLarge),
        const SizedBox(height: AppTokens.gap),
        point(Icons.smart_toy_outlined, l10n.aiConsentPoint1),
        point(Icons.cloud_upload_outlined, l10n.aiConsentPoint2),
        point(Icons.family_restroom_rounded, l10n.aiConsentPoint3),
        if (_error != null) ...[
          ErrorPanel(backendErrorText(l10n, _error!)),
          const SizedBox(height: AppTokens.gap),
        ],
        const SizedBox(height: AppTokens.gap * 0.5),
        // Same style for both answers, so "agree" is not the easy default.
        OutlinedButton(
          onPressed: _busy ? null : _agree,
          child: Text(_busy ? l10n.saving : l10n.agree),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _busy ? null : _notNow,
          child: Text(l10n.notNow),
        ),
      ],
    );
  }
}

/// "You are not alone": Befrienders and 999 as buttons, and who was told.
class SupportPanel extends StatelessWidget {
  const SupportPanel({super.key, required this.alerted});

  final List<String> alerted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppTokens.cardPadding),
        decoration: BoxDecoration(
          color: colors.panelFill(BadgeTone.amber),
          borderRadius: BorderRadius.circular(AppTokens.radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.volunteer_activism_rounded,
                  size: AppTokens.badgeIconSize,
                  color: colors.badgeIcons[BadgeTone.amber],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l10n.supportTitle, style: text.titleLarge),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l10n.supportBody, style: text.bodyLarge),
            const SizedBox(height: AppTokens.gap),
            FilledButton.icon(
              onPressed: () => callNumber('0376272929'),
              icon: const Icon(Icons.call_rounded),
              label: Text(l10n.callBefrienders),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => callNumber('999'),
              icon: const Icon(Icons.emergency_rounded),
              label: Text(l10n.call999),
            ),
            if (alerted.isNotEmpty) ...[
              const SizedBox(height: AppTokens.gap),
              Text(
                l10n.supportAlerted(alerted.join(', ')),
                style: text.bodyLarge,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Said after an IC or card number was hidden from the AI.
class MaskedNote extends StatelessWidget {
  const MaskedNote({super.key});

  @override
  Widget build(BuildContext context) => InfoPanel(
    icon: Icons.visibility_off_rounded,
    body: AppLocalizations.of(context).maskedNote,
    tone: BadgeTone.amber,
  );
}

/// A big multi-line text box with a label above it and a full-width button
/// under it. Used to write to the companion and the course helper. With
/// [canSpeak], a Speak button sits between them (talk or type, Sprint 5.5).
class Composer extends StatelessWidget {
  const Composer({
    super.key,
    required this.controller,
    required this.label,
    required this.button,
    required this.icon,
    required this.onSubmit,
    this.hint,
    this.busy = false,
    this.busyText,
    this.problem,
    this.canSpeak = false,
  });

  final TextEditingController controller;
  final bool canSpeak;
  final String label;
  final String? hint;
  final String button;
  final IconData icon;
  final VoidCallback onSubmit;
  final bool busy;
  final String? busyText;

  /// Shown under the box, e.g. "Please write a message first."
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: text.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          minLines: 2,
          maxLines: 6,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: hint,
            hintMaxLines: 3,
            errorText: problem,
            errorMaxLines: 4,
          ),
        ),
        const SizedBox(height: 12),
        if (canSpeak) ...[
          SpeakButton(controller: controller, enabled: !busy),
          const SizedBox(height: 12),
        ],
        FilledButton.icon(
          onPressed: busy ? () {} : onSubmit,
          icon: busy
              ? SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                )
              : Icon(icon),
          label: Text(busy ? busyText ?? button : button),
        ),
      ],
    );
  }
}
