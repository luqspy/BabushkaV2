import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import 'remove_link_dialog.dart';

/// Caregiver: one linked senior. Shows what they chose to share (read-only;
/// only the senior can change it), a Call button, and the way to unlink.
/// Health, check-ins and alerts themselves arrive in Sprint 2.
class CaregiverSeniorScreen extends ConsumerWidget {
  const CaregiverSeniorScreen({super.key, required this.seniorId});

  final String seniorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final links = ref.watch(linksProvider);
    final link = links.value?.where((l) => l.seniorId == seniorId).firstOrNull;

    if (link == null) {
      return AppPage(
        title: l10n.caregiverGreeting,
        children: [
          if (links.isLoading)
            const Center(child: CircularProgressIndicator())
          else
            ErrorPanel(l10n.errUnknown),
        ],
      );
    }

    Widget row(IconData icon, String label, bool on) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: on ? scheme.primary : colors.muted),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: text.titleMedium)),
          Text(
            on ? l10n.permOn : l10n.permOff,
            style: text.labelLarge
                ?.weighted(FontWeight.w600)
                .copyWith(color: on ? scheme.primary : colors.muted),
          ),
        ],
      ),
    );

    Future<void> remove() async {
      final confirmed = await confirmRemoveLink(
        context,
        title: l10n.removeLinkTitle(link.otherName),
        body: l10n.removeLinkBody(link.otherName),
      );
      if (!confirmed) return;
      try {
        await ref.read(backendProvider)!.removeLink(link);
        ref.invalidate(linksProvider);
        if (context.mounted) context.go('/caregiver');
      } on BackendException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(backendErrorText(l10n, e.error))),
          );
        }
      }
    }

    return AppPage(
      lead: link.relationship,
      title: link.otherName,
      children: [
        if (link.otherPhone != null) ...[
          FilledButton.icon(
            onPressed: () =>
                launchUrl(Uri(scheme: 'tel', path: link.otherPhone)),
            icon: const Icon(Icons.call_rounded),
            label: Text(l10n.callPerson(link.otherName)),
          ),
          const SizedBox(height: AppTokens.gap * 1.5),
        ],
        Semantics(
          header: true,
          child: Text(
            l10n.sharesWithYou(link.otherName),
            style: text.titleLarge,
          ),
        ),
        const SizedBox(height: 4),
        row(Icons.favorite_rounded, l10n.permHealth, link.canViewHealth),
        row(Icons.place_rounded, l10n.permLocation, link.canViewLocation),
        row(
          Icons.notifications_rounded,
          l10n.permAlerts,
          link.canReceiveAlerts,
        ),
        const SizedBox(height: AppTokens.gap),
        InfoPanel(
          icon: Icons.construction_rounded,
          tone: BadgeTone.amber,
          body: l10n.seniorDetailPlanned,
        ),
        const SizedBox(height: AppTokens.gap * 2),
        RemoveLinkButton(
          label: l10n.removeLinkWith(link.otherName),
          onPressed: remove,
        ),
      ],
    );
  }
}
