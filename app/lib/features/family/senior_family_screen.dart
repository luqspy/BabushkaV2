import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/clock.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import 'pairing.dart';

/// Senior: "My family". Shows a fresh 6-digit code (as "482 913" and as a
/// QR code) with its time left in words, a WhatsApp share button, and the
/// family already linked (skill §5). The list updates live when someone
/// links, and the used code is cleared.
class SeniorFamilyScreen extends ConsumerStatefulWidget {
  const SeniorFamilyScreen({super.key});

  @override
  ConsumerState<SeniorFamilyScreen> createState() => _SeniorFamilyScreenState();
}

class _SeniorFamilyScreenState extends ConsumerState<SeniorFamilyScreen> {
  PairingCode? _code;
  var _loading = true;
  BackendError? _error;
  Timer? _tick;
  int? _linkedCount;

  @override
  void initState() {
    super.initState();
    _newCode();
    // Redraw "Valid for N more minutes" as time passes.
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _newCode() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final code = await ref.read(backendProvider)!.createPairingCode();
      if (mounted) setState(() => _code = code);
    } on BackendException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _share(AppLocalizations l10n, PairingCode code) async {
    final message = l10n.whatsAppMessage(code.grouped);
    await launchUrl(
      Uri.parse('https://wa.me/?text=${Uri.encodeComponent(message)}'),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(linksProvider);

    // Someone new linked: their code is used up, so clear it.
    ref.listen(linksProvider, (_, next) {
      final count = next.value?.length;
      if (count == null) return;
      if (_linkedCount != null && count > _linkedCount!) {
        setState(() => _code = null);
      }
      _linkedCount = count;
    });

    return AppPage(
      title: l10n.myFamily,
      children: [
        _CodeCard(
          code: _code,
          loading: _loading,
          error: _error,
          now: ref.watch(clockProvider)(),
          onNewCode: _newCode,
          onShare: (code) => _share(l10n, code),
        ),
        const SizedBox(height: AppTokens.gap * 2),
        Semantics(
          header: true,
          child: Text(
            l10n.linkedFamily,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 12),
        ...switch (links) {
          AsyncData(:final value) when value.isEmpty => [
            Text(
              l10n.noFamilyYet,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
          AsyncData(:final value) => [
            for (final link in value) ...[
              ActionCard(
                icon: Icons.person_rounded,
                topLine: link.relationship,
                title: link.otherName,
                description: l10n.tapToChange,
                onTap: () => context.push('/senior/family/${link.caregiverId}'),
              ),
              const SizedBox(height: AppTokens.gap),
            ],
          ],
          AsyncError(:final error) => [
            ErrorPanel(
              error is BackendException
                  ? backendErrorText(l10n, error.error)
                  : l10n.errUnknown,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => ref.invalidate(linksProvider),
              child: Text(l10n.tryAgain),
            ),
          ],
          _ => [const Center(child: CircularProgressIndicator())],
        },
      ],
    );
  }
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({
    required this.code,
    required this.loading,
    required this.error,
    required this.now,
    required this.onNewCode,
    required this.onShare,
  });

  final PairingCode? code;
  final bool loading;
  final BackendError? error;
  final DateTime now;
  final VoidCallback onNewCode;
  final ValueChanged<PairingCode> onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final scheme = Theme.of(context).colorScheme;

    final code = this.code;
    final minutesLeft = code == null
        ? 0
        : (code.expiresAt.difference(now).inSeconds / 60).ceil();
    final live = code != null && minutesLeft > 0;

    final List<Widget> body;
    if (loading) {
      body = [const Center(child: CircularProgressIndicator())];
    } else if (error != null) {
      body = [
        ErrorPanel(backendErrorText(l10n, error!)),
        const SizedBox(height: AppTokens.gap),
        FilledButton(onPressed: onNewCode, child: Text(l10n.tryAgain)),
      ];
    } else if (!live) {
      body = [
        if (code != null) Text(l10n.codeExpired, style: text.bodyLarge),
        const SizedBox(height: AppTokens.gap),
        FilledButton(onPressed: onNewCode, child: Text(l10n.newCode)),
      ];
    } else {
      body = [
        Text(l10n.codeHowTo, style: text.bodyLarge),
        const SizedBox(height: AppTokens.gap),
        Semantics(
          label: '${l10n.yourCode}: ${code.code.split('').join(' ')}',
          excludeSemantics: true,
          child: Center(
            child: FittedBox(
              child: Text(
                code.grouped,
                style: text.headlineMedium?.copyWith(
                  fontSize: 48,
                  letterSpacing: 4,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
        Center(
          child: Text(
            l10n.codeValidFor(minutesLeft),
            style: text.bodyLarge?.copyWith(color: colors.muted),
          ),
        ),
        const SizedBox(height: AppTokens.gap),
        Center(
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: QrImageView(
              data: pairingQrData(code.code),
              size: 200,
              semanticsLabel: l10n.qrLabel(code.grouped),
            ),
          ),
        ),
        const SizedBox(height: AppTokens.gap),
        FilledButton.icon(
          onPressed: () => onShare(code),
          icon: const Icon(Icons.share_rounded),
          label: Text(l10n.shareWhatsApp),
        ),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: onNewCode, child: Text(l10n.newCode)),
      ];
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius),
        border: Border.all(color: colors.divider, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.yourCode, style: text.titleLarge),
            ),
            const SizedBox(height: 8),
            ...body,
          ],
        ),
      ),
    );
  }
}
