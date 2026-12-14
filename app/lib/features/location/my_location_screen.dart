import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/location_models.dart';
import '../../core/backend/models.dart';
import '../../core/clock.dart';
import '../../core/location/location_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import 'location_format.dart';
import 'location_logic.dart';
import 'location_providers.dart';

/// Senior: who can see where I am, whether the phone is sharing, and the
/// safe places the family is told about. Nothing is ever shared silently
/// (skill §10): this screen, the home card and (on Android) a notification
/// all say so while it is on.
class MyLocationScreen extends ConsumerStatefulWidget {
  const MyLocationScreen({super.key});

  @override
  ConsumerState<MyLocationScreen> createState() => _MyLocationScreenState();
}

class _MyLocationScreenState extends ConsumerState<MyLocationScreen> {
  bool _asking = false;
  bool _stopping = false;
  BackendError? _error;

  Future<void> _allow() async {
    setState(() => _asking = true);
    try {
      final access = await ref.read(locationServiceProvider).requestAccess();
      ref.invalidate(locationAccessProvider);
      if (access == LocationAccess.allowed) {
        try {
          await ref
              .read(backendProvider)!
              .recordConsent(ConsentType.locationSharing, granted: true);
        } on BackendException {
          // Sharing still works; the consent history misses one entry.
        }
      }
    } finally {
      if (mounted) setState(() => _asking = false);
    }
  }

  Future<void> _stopAll(List<Link> sharing) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.stopSharingTitle),
        content: Text(
          l10n.stopSharingBody(sharing.map((l) => l.otherName).join(', ')),
        ),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.stopSharing),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() {
      _stopping = true;
      _error = null;
    });
    final backend = ref.read(backendProvider)!;
    try {
      for (final link in sharing) {
        await backend.updatePermissions(link.copyWith(canViewLocation: false));
      }
      await backend.recordConsent(ConsentType.locationSharing, granted: false);
    } on BackendException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      ref.invalidate(linksProvider);
      if (mounted) setState(() => _stopping = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final links = ref.watch(linksProvider);
    final myId = ref.watch(authUserIdProvider).value;

    if (!links.hasValue) {
      return AppPage(
        title: l10n.myLocation,
        children: [
          if (links.hasError) ...[
            ErrorPanel(errorText(l10n, links.error)),
            const SizedBox(height: AppTokens.gap),
            FilledButton(
              onPressed: () => ref.invalidate(linksProvider),
              child: Text(l10n.tryAgain),
            ),
          ] else
            const Center(child: CircularProgressIndicator()),
        ],
      );
    }

    final sharing = sharingWith(links.value!);
    final names = sharing.map((l) => l.otherName).join(', ');
    final service = ref.watch(locationServiceProvider);
    final access = ref.watch(locationAccessProvider).value;
    final mine = myId == null ? null : ref.watch(seniorLocationProvider(myId));
    final now = ref.watch(clockProvider)();

    return AppPage(
      title: l10n.myLocation,
      children: [
        Semantics(
          liveRegion: true,
          child: sharing.isEmpty
              ? InfoPanel(
                  icon: Icons.location_off_rounded,
                  tone: BadgeTone.neutral,
                  title: l10n.onlyYouSeeLocation,
                  body: l10n.onlyYouSeeLocationBody,
                )
              : InfoPanel(
                  icon: Icons.location_on_rounded,
                  tone: BadgeTone.teal,
                  title: l10n.familySeesLocation(names),
                  body: l10n.familySeesLocationBody,
                ),
        ),
        const SizedBox(height: AppTokens.gap),
        if (sharing.isNotEmpty) ...[
          ..._phoneState(context, access, service, mine?.value?.lastPing, now),
          const SizedBox(height: AppTokens.gap),
        ],
        FilledButton.icon(
          onPressed: () => context.push('/senior/family'),
          icon: const Icon(Icons.diversity_1_rounded),
          label: Text(
            sharing.isEmpty ? l10n.chooseWhoSees : l10n.changeWhoSees,
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppTokens.gap),
          ErrorPanel(backendErrorText(l10n, _error!)),
        ],
        if (sharing.isNotEmpty) ...[
          const SizedBox(height: AppTokens.gap),
          OutlinedButton.icon(
            onPressed: _stopping ? () {} : () => _stopAll(sharing),
            icon: const Icon(Icons.location_off_rounded),
            label: Text(_stopping ? l10n.saving : l10n.stopSharing),
          ),
        ],
        const SizedBox(height: AppTokens.gap * 2),
        Semantics(
          header: true,
          child: Text(l10n.safePlaces, style: text.titleLarge),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.safePlacesSeniorHint,
          style: text.bodyMedium?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: 12),
        ...switch (mine) {
          null => const <Widget>[],
          AsyncValue(:final value?) when value.zones.isEmpty => [
            Text(l10n.noSafePlacesSenior, style: text.bodyLarge),
          ],
          AsyncValue(:final value?) => [
            for (final z in value.zones)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(Icons.home_work_rounded, color: colors.muted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${z.name} · ${zoneSizeText(l10n, z)}',
                        style: text.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          AsyncValue(:final error?) => [ErrorPanel(errorText(l10n, error))],
          _ => [const Center(child: CircularProgressIndicator())],
        },
        const SizedBox(height: AppTokens.gap * 2),
        InfoPanel(
          icon: Icons.emergency_rounded,
          tone: BadgeTone.neutral,
          body: l10n.sosSendsLocation,
        ),
      ],
    );
  }

  /// Whether this phone is actually sending, and what to do if not.
  List<Widget> _phoneState(
    BuildContext context,
    LocationAccess? access,
    LocationService service,
    LocationPing? lastPing,
    DateTime now,
  ) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final text = Theme.of(context).textTheme;
    switch (access) {
      case null:
        return const [Center(child: CircularProgressIndicator())];
      case LocationAccess.allowed:
        final sentAt = lastPing?.recordedAt;
        return [
          Row(
            children: [
              Icon(Icons.check_circle_rounded, color: colors.success),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  sentAt == null
                      ? l10n.sharingOnWaiting
                      : l10n.sharingOnSent(agoText(context, sentAt, now)),
                  style: text.titleMedium?.copyWith(
                    color: colors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            service.sharesInBackground
                ? l10n.sharingBackgroundNote
                : l10n.sharingBrowserNote,
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
        ];
      case LocationAccess.notAllowed:
        return [
          InfoPanel(
            icon: Icons.info_outline_rounded,
            tone: BadgeTone.amber,
            title: l10n.phoneNotSharingTitle,
            body: l10n.allowLocationWhy,
          ),
          const SizedBox(height: 12),
          BusyButton(
            label: l10n.allowLocation,
            busyLabel: l10n.loading,
            busy: _asking,
            icon: Icons.location_on_rounded,
            onPressed: _allow,
          ),
        ];
      case LocationAccess.blocked || LocationAccess.serviceOff:
        return [
          InfoPanel(
            icon: Icons.info_outline_rounded,
            tone: BadgeTone.amber,
            title: l10n.phoneNotSharingTitle,
            body: access == LocationAccess.serviceOff
                ? l10n.locationServiceOff
                : l10n.locationBlocked,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => service.openSettings(access),
            icon: const Icon(Icons.settings_rounded),
            label: Text(l10n.openPhoneSettings),
          ),
        ];
    }
  }
}
