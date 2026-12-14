import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/location_models.dart';
import '../../core/backend/models.dart';
import '../../core/clock.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../health/health_providers.dart';
import 'location_format.dart';
import 'location_providers.dart';
import 'location_section.dart';
import 'zone_map.dart';

/// Kuala Lumpur, for a map with nothing on it yet.
const _malaysia = GeoPoint(3.1390, 101.6869);

/// Caregiver: the senior on a map with their safe places, and everything the
/// map shows also in words below it (last seen, battery, which place they
/// are in, recent arrivals and departures). Directions open Google Maps,
/// which needs no key.
class SeniorMapScreen extends ConsumerWidget {
  const SeniorMapScreen({super.key, required this.seniorId});

  final String seniorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final link = ref
        .watch(linksProvider)
        .value
        ?.where((l) => l.seniorId == seniorId)
        .firstOrNull;
    if (link == null) {
      return AppPage(
        title: l10n.locationTitle,
        children: const [Center(child: CircularProgressIndicator())],
      );
    }
    if (!link.canViewLocation) {
      return AppPage(
        title: l10n.whereIs(link.otherName),
        children: [
          InfoPanel(
            icon: Icons.visibility_off_rounded,
            tone: BadgeTone.neutral,
            body: l10n.locationNotShared(link.otherName),
          ),
        ],
      );
    }

    final location = ref.watch(seniorLocationProvider(seniorId));
    final sos = link.canReceiveAlerts
        ? ref.watch(seniorHealthProvider(seniorId)).value?.openSos
        : null;
    final now = ref.watch(clockProvider)();

    return AppPage(
      title: l10n.whereIs(link.otherName),
      children: switch (location) {
        AsyncValue(:final value?) => _content(
          context,
          link,
          value,
          sos?.location == null ? null : (sos!.location!, sos.createdAt),
          now,
        ),
        AsyncValue(:final error?) => [
          ErrorPanel(errorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(seniorLocationProvider(seniorId)),
            child: Text(l10n.tryAgain),
          ),
        ],
        _ => [const Center(child: CircularProgressIndicator())],
      },
    );
  }

  List<Widget> _content(
    BuildContext context,
    Link link,
    SeniorLocation location,
    (GeoPoint, DateTime)? sos,
    DateTime now,
  ) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final ping = location.lastPing;
    final target = sos?.$1 ?? ping?.point;
    final focus = target ?? location.zones.firstOrNull?.center ?? _malaysia;
    final where = whereNowText(l10n, location);

    return [
      if (sos != null) ...[
        StatusLabel(
          icon: Icons.emergency_rounded,
          text: l10n.sosSentFromHere(clockText(context, sos.$2)),
          color: scheme.error,
        ),
        const SizedBox(height: AppTokens.gap),
      ],
      ZoneMap(
        focus: focus,
        description: [
          where,
          if (ping != null) lastSeenText(context, ping, now),
        ].join('. '),
        zones: location.zones,
        pins: [
          if (ping != null)
            MapPin(
              'senior',
              ping.point,
              '${link.otherName} · ${agoText(context, ping.recordedAt, now)}',
            ),
          if (sos != null) MapPin('sos', sos.$1, l10n.sosButton, urgent: true),
        ],
      ),
      const SizedBox(height: AppTokens.gap),
      whereStatus(context, link: link, location: location, now: now),
      const SizedBox(height: 4),
      if (ping != null) ...[
        Text(lastSeenText(context, ping, now), style: text.bodyLarge),
        if (ping.accuracyM != null)
          Text(
            l10n.accurateTo(distanceText(l10n, ping.accuracyM!)),
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
      ] else
        Text(l10n.noLocationYetBody(link.otherName), style: text.bodyLarge),
      const SizedBox(height: AppTokens.gap),
      if (target != null) ...[
        FilledButton.icon(
          onPressed: () => launchUrl(
            Uri.https('www.google.com', '/maps/dir/', {
              'api': '1',
              'destination': '${target.latitude},${target.longitude}',
            }),
            mode: LaunchMode.externalApplication,
          ),
          icon: const Icon(Icons.directions_rounded),
          label: Text(l10n.getDirections),
        ),
        const SizedBox(height: 12),
      ],
      if (link.otherPhone != null)
        OutlinedButton.icon(
          onPressed: () => launchUrl(Uri(scheme: 'tel', path: link.otherPhone)),
          icon: const Icon(Icons.call_rounded),
          label: Text(l10n.callPerson(link.otherName)),
        ),
      const SizedBox(height: AppTokens.gap * 2),
      Semantics(
        header: true,
        child: Text(l10n.safePlaces, style: text.titleLarge),
      ),
      const SizedBox(height: 8),
      if (location.zones.isEmpty)
        Text(l10n.noSafePlaces(link.otherName), style: text.bodyLarge)
      else
        for (final z in location.zones)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: _ZoneRow(zone: z, inside: location.inside[z.id]),
          ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: () =>
            context.push('/caregiver/senior/${link.seniorId}/zones'),
        icon: const Icon(Icons.edit_location_alt_rounded),
        label: Text(l10n.changeSafePlaces),
      ),
      const SizedBox(height: AppTokens.gap * 2),
      Semantics(
        header: true,
        child: Text(l10n.recentMovements, style: text.titleLarge),
      ),
      const SizedBox(height: 8),
      if (location.events.isEmpty)
        Text(l10n.noRecentMovements, style: text.bodyLarge)
      else
        for (final e in location.events.take(10))
          if (location.zone(e.zoneId) case final zone?)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    e.entered ? Icons.login_rounded : Icons.logout_rounded,
                    color: colors.muted,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      zoneEventText(
                        context,
                        name: link.otherName,
                        zone: zone.name,
                        event: e,
                        now: now,
                      ),
                      style: text.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
      const SizedBox(height: AppTokens.gap),
      Text(
        l10n.locationKeptFor,
        style: text.bodyMedium?.copyWith(color: colors.muted),
      ),
    ];
  }
}

/// "Home · Medium (300 m)" and whether the senior is there now.
class _ZoneRow extends StatelessWidget {
  const _ZoneRow({required this.zone, required this.inside});

  final SafeZone zone;
  final bool? inside;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final (icon, word, colour) = switch (inside) {
      true => (Icons.check_circle_rounded, l10n.hereNow, colors.success),
      false => (
        Icons.radio_button_unchecked_rounded,
        l10n.notHere,
        colors.muted,
      ),
      null => (Icons.help_outline_rounded, l10n.notKnownYet, colors.muted),
    };
    return Semantics(
      container: true,
      child: Row(
        children: [
          Icon(icon, color: colour),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(zone.name, style: text.titleMedium),
                Text(
                  '${zoneSizeText(l10n, zone)} · $word',
                  style: text.bodyMedium?.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
