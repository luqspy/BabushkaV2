import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/location/location_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../location/location_providers.dart';
import '../../l10n/gen/app_localizations.dart';
import 'remove_link_dialog.dart';

/// Senior: what one family member may see. One card per permission with a
/// plain sentence, a large switch and the word "On" or "Off" (skill §5).
/// Changes save at once and can be undone; location starts off.
class LinkPermissionsScreen extends ConsumerStatefulWidget {
  const LinkPermissionsScreen({super.key, required this.caregiverId});

  final String caregiverId;

  @override
  ConsumerState<LinkPermissionsScreen> createState() =>
      _LinkPermissionsScreenState();
}

class _LinkPermissionsScreenState extends ConsumerState<LinkPermissionsScreen> {
  /// What is on screen while a change saves (shown before the server agrees).
  Link? _pending;
  BackendError? _error;

  Future<void> _save(Link before, Link after) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _pending = after;
      _error = null;
    });
    try {
      await ref.read(backendProvider)!.updatePermissions(after);
      ref.invalidate(linksProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.permSaved),
          duration: const Duration(seconds: 2),
        ),
      );
    } on BackendException catch (e) {
      // Put the switch back where it was and say why.
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  Future<void> _remove(Link link) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmRemoveLink(
      context,
      title: l10n.removePersonTitle(link.otherName),
      body: l10n.removePersonBody(link.otherName),
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(backendProvider)!.removeLink(link);
      ref.invalidate(linksProvider);
      if (mounted) context.pop();
    } on BackendException catch (e) {
      if (mounted) setState(() => _error = e.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(linksProvider);
    final saved = links.value
        ?.where((l) => l.caregiverId == widget.caregiverId)
        .firstOrNull;

    if (saved == null) {
      return AppPage(
        title: l10n.myFamily,
        children: [
          if (links.isLoading)
            const Center(child: CircularProgressIndicator())
          else
            ErrorPanel(l10n.errUnknown),
        ],
      );
    }

    final link = _pending ?? saved;
    final busy = _pending != null;

    return AppPage(
      lead: link.relationship,
      title: l10n.whatTheySee(link.otherName),
      children: [
        _PermissionCard(
          title: l10n.permHealth,
          description: l10n.permHealthDesc,
          value: link.canViewHealth,
          onChanged: busy
              ? null
              : (v) => _save(saved, link.copyWith(canViewHealth: v)),
        ),
        const SizedBox(height: AppTokens.gap),
        _PermissionCard(
          title: l10n.permLocation,
          description: l10n.permLocationDesc,
          value: link.canViewLocation,
          onChanged: busy
              ? null
              : (v) => _save(saved, link.copyWith(canViewLocation: v)),
        ),
        // On for this person, but the phone itself does not allow it yet:
        // say so here, where it was switched on, instead of failing quietly.
        if (link.canViewLocation &&
            switch (ref.watch(locationAccessProvider).value) {
              null || LocationAccess.allowed => false,
              _ => true,
            }) ...[
          const SizedBox(height: 12),
          InfoPanel(
            icon: Icons.info_outline_rounded,
            tone: BadgeTone.amber,
            title: l10n.phoneNotSharingTitle,
            body: l10n.phoneNotSharingBody(link.otherName),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => context.push('/senior/location'),
            icon: const Icon(Icons.location_on_rounded),
            label: Text(l10n.allowLocation),
          ),
        ],
        const SizedBox(height: AppTokens.gap),
        _PermissionCard(
          title: l10n.permAlerts,
          description: l10n.permAlertsDesc,
          value: link.canReceiveAlerts,
          onChanged: busy
              ? null
              : (v) => _save(saved, link.copyWith(canReceiveAlerts: v)),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppTokens.gap),
          ErrorPanel(backendErrorText(l10n, _error!)),
        ],
        const SizedBox(height: AppTokens.gap * 2),
        RemoveLinkButton(
          label: l10n.removePerson(link.otherName),
          onPressed: () => _remove(saved),
        ),
      ],
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radius),
        side: BorderSide(
          color: value ? scheme.primary : colors.interactiveBorder,
          width: value ? AppTokens.activeBorderWidth : AppTokens.borderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.cardPadding,
          vertical: 12,
        ),
        title: Text(title, style: text.titleLarge),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              description,
              style: text.bodyMedium?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: 8),
            // The state in words, not only the switch position (G16).
            Text(
              value ? l10n.permOn : l10n.permOff,
              style: text.labelLarge
                  ?.weighted(FontWeight.w600)
                  .copyWith(color: value ? scheme.primary : scheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}
