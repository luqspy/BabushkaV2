import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/ai_models.dart';
import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../health/health_providers.dart';
import 'ai_shared.dart';

/// Caregiver home: "Mak Siti may need support", for caregivers who receive
/// alerts. Opens her page, where they can call and mark it as checked.
class SupportBanner extends ConsumerWidget {
  const SupportBanner({super.key, required this.link});

  final Link link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alert = link.canReceiveAlerts
        ? ref.watch(seniorHealthProvider(link.seniorId)).value?.openSupport
        : null;
    if (alert == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.gap),
      child: Semantics(
        liveRegion: true,
        child: ActionCard(
          icon: Icons.volunteer_activism_rounded,
          tone: BadgeTone.amber,
          title: l10n.supportAlertTitle(link.otherName),
          description: l10n.supportAlertBody(
            clockText(context, alert.createdAt),
          ),
          onTap: () => context.push('/caregiver/senior/${link.seniorId}'),
        ),
      ),
    );
  }
}

/// On the senior's page: when, that the chat itself stays private, Call, and
/// "I have checked on Mak Siti" (confirmed).
class SupportAlertCard extends ConsumerStatefulWidget {
  const SupportAlertCard({super.key, required this.link, required this.alert});

  final Link link;
  final SupportAlert alert;

  @override
  ConsumerState<SupportAlertCard> createState() => _SupportAlertCardState();
}

class _SupportAlertCardState extends ConsumerState<SupportAlertCard> {
  bool _busy = false;
  BackendError? _error;

  Future<void> _resolve() async {
    final l10n = AppLocalizations.of(context);
    final name = widget.link.otherName;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.supportResolveTitle(name)),
        content: Text(l10n.supportResolveBody),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.supportResolveConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(backendProvider)!.resolveSupportAlert(widget.alert.id);
      ref.invalidate(seniorHealthProvider(widget.link.seniorId));
    } on BackendException catch (e) {
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final text = Theme.of(context).textTheme;
    final name = widget.link.otherName;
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
                  size: 40,
                  color: colors.badgeIcons[BadgeTone.amber],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.supportAlertTitle(name),
                    style: text.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              [
                l10n.supportAlertBody(
                  clockText(context, widget.alert.createdAt),
                ),
                l10n.supportPrivate(name),
              ].join('\n'),
              style: text.bodyLarge,
            ),
            const SizedBox(height: AppTokens.gap),
            if (widget.link.otherPhone case final phone?) ...[
              FilledButton.icon(
                onPressed: () => callNumber(phone),
                icon: const Icon(Icons.call_rounded),
                label: Text(l10n.callPerson(name)),
              ),
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              onPressed: _busy ? () {} : _resolve,
              icon: const Icon(Icons.check_rounded),
              label: Text(_busy ? l10n.saving : l10n.supportResolve(name)),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              ErrorPanel(backendErrorText(l10n, _error!)),
            ],
          ],
        ),
      ),
    );
  }
}
