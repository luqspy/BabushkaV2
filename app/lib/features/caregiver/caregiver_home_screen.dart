import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/health_models.dart';
import '../../core/backend/models.dart';
import '../../core/clock.dart';
import '../../core/reminders/reminders.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../ai/shared_stories.dart';
import '../ai/support_alert.dart';
import '../health/health_format.dart';
import '../health/health_providers.dart';
import '../location/location_format.dart';
import '../location/location_logic.dart';
import '../location/location_providers.dart';
import 'senior_status.dart';

/// Caregiver home: the people you look after. Until someone is linked it
/// shows the empty state: what linking means, the three steps, and one
/// clear action (G6). Loading and errors are shown, never a blank page.
class CaregiverHomeScreen extends ConsumerWidget {
  const CaregiverHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(linksProvider);
    for (final link in links.value ?? const <Link>[]) {
      _alertOnNewSos(context, ref, link);
      _alertOnSupport(context, ref, link);
      _alertOnZoneEvent(context, ref, link);
    }

    return switch (links) {
      AsyncData(:final value) when value.isNotEmpty => AppPage(
        title: l10n.caregiverGreeting,
        children: [
          for (final link in value) _SosBanner(link: link),
          for (final link in value) SupportBanner(link: link),
          for (final link in value) _AwayBanner(link: link),
          for (final link in value) StoryBanner(link: link),
          for (final link in value) ...[
            _SeniorCard(link: link),
            const SizedBox(height: AppTokens.gap),
          ],
          const SizedBox(height: AppTokens.gap * 0.5),
          OutlinedButton.icon(
            onPressed: () => context.push('/caregiver/link'),
            icon: const Icon(Icons.link_rounded),
            label: Text(l10n.linkAnother),
          ),
        ],
      ),
      AsyncError(:final error) => AppPage(
        title: l10n.caregiverGreeting,
        children: [
          ErrorPanel(
            error is BackendException
                ? backendErrorText(l10n, error.error)
                : l10n.errUnknown,
          ),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(linksProvider),
            child: Text(l10n.tryAgain),
          ),
        ],
      ),
      AsyncData() => const _EmptyState(),
      _ => AppPage(
        title: l10n.caregiverGreeting,
        children: const [Center(child: CircularProgressIndicator())],
      ),
    };
  }
}

/// While the app is open, a new SOS also rings the caregiver's phone (sound,
/// vibration and a notification). With the app closed this needs push
/// notifications (Firebase Cloud Messaging), which are not set up yet.
void _alertOnNewSos(BuildContext context, WidgetRef ref, Link link) {
  if (!link.canReceiveAlerts) return;
  ref.listen(seniorHealthProvider(link.seniorId), (before, after) {
    final was = before?.value;
    final sos = after.value?.openSos;
    if (was == null || sos == null || was.openSos?.id == sos.id) return;
    final l10n = AppLocalizations.of(context);
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
    ref
        .read(remindersProvider)
        .showNow(
          title: l10n.sosAlertTitle(link.otherName),
          body: l10n.sosAlertBody(clockText(context, sos.createdAt)),
          payload: {'kind': 'sos', 'seniorId': link.seniorId},
          labels: ref.read(reminderLabelsProvider),
          urgent: true,
        );
  });
}

/// While the app is open, a new "may need support" alert (Sprint 5) also
/// shows a notification, like the SOS (but without the urgent sound).
void _alertOnSupport(BuildContext context, WidgetRef ref, Link link) {
  if (!link.canReceiveAlerts) return;
  ref.listen(seniorHealthProvider(link.seniorId), (before, after) {
    final was = before?.value;
    final alert = after.value?.openSupport;
    if (was == null || alert == null || was.openSupport?.id == alert.id) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    HapticFeedback.heavyImpact();
    ref
        .read(remindersProvider)
        .showNow(
          title: l10n.supportAlertTitle(link.otherName),
          body: l10n.supportAlertBody(clockText(context, alert.createdAt)),
          payload: {'kind': 'support', 'seniorId': link.seniorId},
          labels: ref.read(reminderLabelsProvider),
        );
  });
}

/// While the app is open, arriving at or leaving a safe place also shows a
/// notification (with the app closed this needs push notifications, like
/// the SOS). Only events that arrive after the screen opened, so reopening
/// the app does not repeat old ones.
void _alertOnZoneEvent(BuildContext context, WidgetRef ref, Link link) {
  if (!link.canViewLocation) return;
  ref.listen(seniorLocationProvider(link.seniorId), (before, after) {
    final was = before?.value;
    final now = after.value;
    if (was == null || now == null) return;
    final seen = was.events.firstOrNull?.id ?? 0;
    final event = now.events.firstOrNull;
    if (event == null || event.id <= seen) return;
    final zone = now.zone(event.zoneId);
    if (zone == null) return;
    final l10n = AppLocalizations.of(context);
    if (!event.entered) HapticFeedback.heavyImpact();
    ref
        .read(remindersProvider)
        .showNow(
          title: zoneEventText(
            context,
            name: link.otherName,
            zone: zone.name,
            event: event,
            now: ref.read(clockProvider)(),
          ),
          body: event.entered ? l10n.zoneArrivedHint : l10n.zoneLeftHint,
          payload: {'kind': 'zone', 'seniorId': link.seniorId},
          labels: ref.read(reminderLabelsProvider),
        );
  });
}

/// "Mak Siti left Home at 3:10 PM", with Call and See on map. It stays until
/// they arrive at a safe place (never on a timer).
class _AwayBanner extends ConsumerWidget {
  const _AwayBanner({required this.link});

  final Link link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = link.canViewLocation
        ? ref.watch(seniorLocationProvider(link.seniorId)).value
        : null;
    final away = location == null ? null : awayFrom(location);
    if (away == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final now = ref.watch(clockProvider)();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.gap),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.badgeBackgrounds[BadgeTone.amber],
            borderRadius: BorderRadius.circular(AppTokens.radius),
            border: Border.all(color: colors.interactiveBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.directions_walk_rounded,
                      color: colors.badgeIcons[BadgeTone.amber],
                      size: AppTokens.iconSize,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        zoneEventText(
                          context,
                          name: link.otherName,
                          zone: location!.zone(away.zoneId)!.name,
                          event: away,
                          now: now,
                        ),
                        style: text.titleLarge,
                      ),
                    ),
                  ],
                ),
                if (location.lastPing case final ping?) ...[
                  const SizedBox(height: 4),
                  Text(
                    lastSeenText(context, ping, now),
                    style: text.bodyMedium,
                  ),
                ],
                const SizedBox(height: AppTokens.gap),
                FilledButton.icon(
                  onPressed: () =>
                      context.push('/caregiver/senior/${link.seniorId}/map'),
                  icon: const Icon(Icons.map_rounded),
                  label: Text(l10n.seeOnMap),
                ),
                if (link.otherPhone != null) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () =>
                        launchUrl(Uri(scheme: 'tel', path: link.otherPhone)),
                    icon: const Icon(Icons.call_rounded),
                    label: Text(l10n.callPerson(link.otherName)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A red banner at the top for each senior with an open SOS.
class _SosBanner extends ConsumerWidget {
  const _SosBanner({required this.link});

  final Link link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sos = link.canReceiveAlerts
        ? ref.watch(seniorHealthProvider(link.seniorId)).value?.openSos
        : null;
    if (sos == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.gap),
      child: Semantics(
        liveRegion: true,
        child: ActionCard(
          icon: Icons.emergency_rounded,
          fillColor: scheme.error,
          title: l10n.sosAlertTitle(link.otherName),
          description: l10n.sosAlertBody(clockText(context, sos.createdAt)),
          onTap: () => context.push('/caregiver/senior/${link.seniorId}'),
        ),
      ),
    );
  }
}

/// One senior: name, relationship and today's most important status.
class _SeniorCard extends ConsumerWidget {
  const _SeniorCard({required this.link});

  final Link link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final health = ref.watch(seniorHealthProvider(link.seniorId));
    final now = ref.watch(clockProvider)();
    final SeniorHealth? data = health.value;
    final location = link.canViewLocation
        ? ref.watch(seniorLocationProvider(link.seniorId)).value
        : null;
    final away = location == null ? null : awayFrom(location);
    // An SOS first, then having left a safe place, then the check-in.
    final status = data == null
        ? (health.hasError ? l10n.statusUnavailable : l10n.loading)
        : data.openSos == null && away != null
        ? zoneEventText(
            context,
            name: link.otherName,
            zone: location!.zone(away.zoneId)!.name,
            event: away,
            now: now,
          )
        : seniorTodayStatus(context, link: link, health: data, now: now).text;
    return ActionCard(
      icon: Icons.person_rounded,
      topLine: link.relationship,
      title: link.otherName,
      description: status,
      onTap: () => context.push('/caregiver/senior/${link.seniorId}'),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    return AppPage(
      title: l10n.caregiverGreeting,
      hero: const ClayIcon(Illustration.oyen, size: 132),
      children: [
        Semantics(
          header: true,
          child: Text(l10n.caregiverEmptyTitle, style: text.titleLarge),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.caregiverEmpty,
          style: text.bodyLarge?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppTokens.gap),
        InfoPanel(
          icon: Icons.smartphone_rounded,
          tone: BadgeTone.teal,
          title: l10n.caregiverStepsTitle,
          body: l10n.caregiverSteps,
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        FilledButton.icon(
          onPressed: () => context.push('/caregiver/link'),
          icon: const Icon(Icons.link_rounded),
          label: Text(l10n.addSenior),
        ),
      ],
    );
  }
}
