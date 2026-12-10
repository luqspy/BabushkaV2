import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../l10n/gen/app_localizations.dart';

/// The PDPA notice, shown once after sign-up (and again if it was declined).
///
/// Three plain points, the full text behind "Read the full notice", and
/// "I agree" / "Not now" with equal weight so nobody is steered into
/// agreeing (skill §6). Both answers are kept in the consent history.
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  var _showFull = false;
  var _busy = false;
  BackendError? _error;

  Future<void> _answer({required bool agree}) async {
    final backend = ref.read(backendProvider)!;
    final messenger = ScaffoldMessenger.of(context);
    final declined = AppLocalizations.of(context).consentDeclined;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await backend.recordConsent(ConsentType.terms, granted: agree);
      if (agree) {
        ref.invalidate(termsAcceptedProvider);
      } else {
        await backend.signOut();
        messenger.showSnackBar(SnackBar(content: Text(declined)));
      }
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
    final scheme = Theme.of(context).colorScheme;

    Widget point(String body) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_rounded, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(body, style: text.bodyLarge)),
        ],
      ),
    );

    return AppPage(
      lead: l10n.consentLead,
      title: l10n.consentTitle,
      children: [
        point(l10n.consentPoint1),
        point(l10n.consentPoint2),
        point(l10n.consentPoint3),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => setState(() => _showFull = !_showFull),
            icon: Icon(
              _showFull ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            ),
            label: Text(
              _showFull ? l10n.consentHideFull : l10n.consentReadMore,
            ),
          ),
        ),
        if (_showFull) ...[
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppTokens.surface,
              borderRadius: BorderRadius.circular(AppTokens.radius),
              border: Border.all(
                color: BabushkaColors.of(context).divider,
                width: 2,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.cardPadding),
              child: Text(l10n.consentFull, style: text.bodyMedium),
            ),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: AppTokens.gap),
          ErrorPanel(backendErrorText(l10n, _error!)),
        ],
        const SizedBox(height: AppTokens.gap * 1.5),
        // Same style for both answers, so "agree" is not the easy default.
        OutlinedButton(
          onPressed: _busy ? null : () => _answer(agree: true),
          child: Text(l10n.agree),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _busy ? null : () => _answer(agree: false),
          child: Text(l10n.notNow),
        ),
      ],
    );
  }
}
