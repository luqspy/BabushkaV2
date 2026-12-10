import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/code_input.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/illustration.dart';
import '../../l10n/gen/app_localizations.dart';

/// Caregiver: type the senior's 6-digit code (or scan their QR code on a
/// phone), optionally say how you are related, then "Link". On success the
/// same screen says who you are now linked to.
class CaregiverLinkScreen extends ConsumerStatefulWidget {
  const CaregiverLinkScreen({super.key});

  @override
  ConsumerState<CaregiverLinkScreen> createState() =>
      _CaregiverLinkScreenState();
}

class _CaregiverLinkScreenState extends ConsumerState<CaregiverLinkScreen> {
  final _code = TextEditingController();
  final _relationship = TextEditingController();
  var _busy = false;
  BackendError? _error;
  String? _linkedName;

  @override
  void dispose() {
    _code.dispose();
    _relationship.dispose();
    super.dispose();
  }

  Future<void> _link() async {
    if (_busy || _code.text.length != CodeInput.length) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final relationship = _relationship.text.trim();
      final name = await ref
          .read(backendProvider)!
          .redeemPairingCode(
            _code.text,
            relationship: relationship.isEmpty ? null : relationship,
          );
      ref.invalidate(linksProvider);
      if (mounted) setState(() => _linkedName = name);
    } on BackendException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scan() async {
    final code = await context.push<String>('/caregiver/link/scan');
    if (code != null && mounted) _code.text = code;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    final name = _linkedName;
    if (name != null) {
      return AppPage(
        hero: const ClayIcon(Illustration.oyen, size: 132),
        title: l10n.linkedTo(name),
        children: [
          Text(l10n.linkedToBody(name), style: text.bodyLarge),
          const SizedBox(height: AppTokens.gap * 1.5),
          FilledButton(
            onPressed: () => context.go('/caregiver'),
            child: Text(l10n.done),
          ),
        ],
      );
    }

    return AppPage(
      title: l10n.enterCodeTitle,
      children: [
        Text(l10n.enterCodeHelp, style: text.bodyLarge),
        const SizedBox(height: AppTokens.gap),
        CodeInput(
          controller: _code,
          label: l10n.codeLabel,
          onCompleted: (_) => setState(() => _error = null),
        ),
        // Camera scanning is for phones; the web console types the code.
        if (!kIsWeb) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _scan,
            icon: const Icon(Icons.qr_code_scanner_rounded),
            label: Text(l10n.scanQr),
          ),
        ],
        const SizedBox(height: AppTokens.gap * 1.5),
        TextField(
          controller: _relationship,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.relationshipLabel,
            hintText: l10n.relationshipHint,
            counterText: '',
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppTokens.gap),
          ErrorPanel(backendErrorText(l10n, _error!)),
        ],
        const SizedBox(height: AppTokens.gap * 1.5),
        BusyButton(
          label: l10n.link,
          busyLabel: l10n.linking,
          busy: _busy,
          icon: Icons.link_rounded,
          onPressed: _link,
        ),
      ],
    );
  }
}
