import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/health_models.dart';
import '../../core/backend/models.dart';
import '../../core/clock.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../caregiver/senior_status.dart';
import '../health/health_format.dart';
import '../health/health_logic.dart';
import '../health/health_providers.dart';
import '../location/location_providers.dart';
import '../location/location_section.dart';
import '../ai/shared_stories.dart';
import '../chat/chat_providers.dart';
import '../ai/support_alert.dart';
import 'remove_link_dialog.dart';

/// Finds the caregiver's link to [seniorId] and builds [page] with it, or a
/// page that says it is loading or could not be found.
class _LinkedSeniorPage extends ConsumerWidget {
  const _LinkedSeniorPage({required this.seniorId, required this.page});

  final String seniorId;
  final Widget Function(Link link) page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(linksProvider);
    final link = links.value?.where((l) => l.seniorId == seniorId).firstOrNull;
    if (link != null) return page(link);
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
}

/// The senior's health without an open SOS, so the check-in line says
/// how the check-in went (the SOS has its own card).
SeniorHealth _withoutSos(SeniorHealth health) => health.openSos == null
    ? health
    : SeniorHealth(
        medicines: health.medicines,
        doseLogs: health.doseLogs,
        checkIns: health.checkIns,
        checkInDueBy: health.checkInDueBy,
      );

/// Caregiver: one linked senior, as a short summary. A Call button and an
/// open SOS stay on top; then one card per section (check-in, location,
/// medicines, what they share), each with its status in words, opening
/// that section on its own page. Nothing urgent is hidden: the status line
/// says it before anyone taps.
class CaregiverSeniorScreen extends ConsumerWidget {
  const CaregiverSeniorScreen({super.key, required this.seniorId});

  final String seniorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _LinkedSeniorPage(
    seniorId: seniorId,
    page: (link) => _Summary(link: link),
  );
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.link});

  final Link link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final now = ref.watch(clockProvider)();
    final base = '/caregiver/senior/${link.seniorId}';
    final health = ref.watch(seniorHealthProvider(link.seniorId));
    // While an SOS is open its card has the Call button; don't show two.
    final sosOpen = health.value?.openSos != null;

    StatusLabel muted(IconData icon, String text) =>
        StatusLabel(icon: icon, text: text, color: colors.muted);
    final notShared = muted(
      Icons.visibility_off_rounded,
      l10n.notSharedWithYou,
    );
    StatusLabel fromHealth(StatusLabel Function(SeniorHealth h) status) =>
        switch (health) {
          AsyncValue(:final value?) => status(value),
          AsyncValue(hasError: true) => muted(
            Icons.error_outline_rounded,
            l10n.statusUnavailable,
          ),
          _ => muted(Icons.hourglass_empty_rounded, l10n.loading),
        };

    final checkIn = link.canReceiveAlerts
        ? fromHealth(
            (h) => seniorTodayStatus(
              context,
              link: link,
              health: _withoutSos(h),
              now: now,
            ),
          )
        : notShared;

    final StatusLabel where;
    if (!link.canViewLocation) {
      where = notShared;
    } else {
      where = switch (ref.watch(seniorLocationProvider(link.seniorId))) {
        AsyncValue(:final value?) => whereStatus(
          context,
          link: link,
          location: value,
          now: now,
        ),
        AsyncValue(hasError: true) => muted(
          Icons.error_outline_rounded,
          l10n.statusUnavailable,
        ),
        _ => muted(Icons.hourglass_empty_rounded, l10n.loading),
      };
    }

    final medicines = link.canViewHealth
        ? fromHealth((h) {
            if (h.medicines.isEmpty) {
              return muted(
                Icons.medication_outlined,
                l10n.noMedicinesTheirs(link.otherName).split('. ').first,
              );
            }
            final missed = dosesOn(
              dateOnly(now),
              h,
              now,
            ).where((d) => d.state == DoseState.missed).length;
            if (missed > 0) {
              return StatusLabel(
                icon: Icons.warning_amber_rounded,
                text: l10n.dosesMissedToday(missed),
                color: colors.badgeIcons[BadgeTone.amber]!,
              );
            }
            final week = weekAdherence(h, now);
            return muted(
              Icons.check_circle_outline_rounded,
              week.counted == 0
                  ? l10n.adherenceNone
                  : l10n.adherenceWeek(week.taken, week.counted),
            );
          })
        : notShared;

    final shared = [
      if (link.canViewHealth) l10n.permHealth,
      if (link.canViewLocation) l10n.permLocation,
      if (link.canReceiveAlerts) l10n.permAlerts,
    ];
    final sharing = muted(
      shared.isEmpty ? Icons.visibility_off_rounded : Icons.lock_open_rounded,
      shared.isEmpty ? l10n.sharesNothing : l10n.sharesList(shared.join(', ')),
    );

    // Family chat with her (Sprint 6): new messages, else the last one.
    final chat = ref
        .watch(conversationsProvider)
        .value
        ?.where((c) => c.otherId == link.seniorId)
        .firstOrNull;
    final chatStatus = (chat?.unread ?? 0) > 0
        ? StatusLabel(
            icon: Icons.mark_chat_unread_rounded,
            text: l10n.chatUnread(chat!.unread),
            color: Theme.of(context).colorScheme.primary,
          )
        : muted(
            Icons.chat_bubble_outline_rounded,
            chat == null ? l10n.chatNoMessages : chatPreview(l10n, chat),
          );

    Widget section(
      IconData icon,
      BadgeTone tone,
      String title,
      StatusLabel status,
      String path,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.gap),
      child: ActionCard(
        icon: icon,
        tone: tone,
        title: title,
        status: status,
        semanticLabel: '$title. ${status.text}',
        onTap: () => context.push('$base/$path'),
      ),
    );

    return AppPage(
      lead: link.relationship,
      title: link.otherName,
      children: [
        if (link.otherPhone != null && !sosOpen) ...[
          FilledButton.icon(
            onPressed: () =>
                launchUrl(Uri(scheme: 'tel', path: link.otherPhone)),
            icon: const Icon(Icons.call_rounded),
            label: Text(l10n.callPerson(link.otherName)),
          ),
          const SizedBox(height: AppTokens.gap * 1.5),
        ],
        if (health.value?.openSos case final sos?) ...[
          _SosCard(link: link, sos: sos),
          const SizedBox(height: AppTokens.gap * 1.5),
        ],
        if (link.canReceiveAlerts)
          if (health.value?.openSupport case final alert?) ...[
            SupportAlertCard(link: link, alert: alert),
            const SizedBox(height: AppTokens.gap * 1.5),
          ],
        section(
          Icons.chat_rounded,
          BadgeTone.teal,
          l10n.chatWithName(link.otherName),
          chatStatus,
          'chat',
        ),
        section(
          Icons.waving_hand_rounded,
          BadgeTone.amber,
          l10n.checkInSection,
          checkIn,
          'checkin',
        ),
        section(
          Icons.place_rounded,
          BadgeTone.teal,
          l10n.locationTitle,
          where,
          'map',
        ),
        section(
          Icons.medication_rounded,
          BadgeTone.sky,
          l10n.medicineSection,
          medicines,
          'medicine',
        ),
        section(
          Icons.auto_stories_rounded,
          BadgeTone.lilac,
          l10n.storiesTitle(link.otherName),
          muted(
            Icons.auto_stories_outlined,
            storiesStatus(
              l10n,
              ref.watch(sharedStoriesProvider(link.seniorId)),
            ),
          ),
          'stories',
        ),
        section(
          Icons.lock_person_rounded,
          BadgeTone.lilac,
          l10n.sharesWithYou(link.otherName),
          sharing,
          'sharing',
        ),
      ],
    );
  }
}

/// A section page that needs the senior's health: loading, error with
/// Try again, or [body].
class _HealthPage extends ConsumerWidget {
  const _HealthPage({
    required this.link,
    required this.title,
    required this.body,
  });

  final Link link;
  final String title;
  final Widget Function(SeniorHealth health) body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final health = ref.watch(seniorHealthProvider(link.seniorId));
    return AppPage(
      lead: link.otherName,
      title: title,
      children: switch (health) {
        AsyncValue(:final value?) => [body(value)],
        AsyncValue(:final error?) => [
          ErrorPanel(errorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () =>
                ref.invalidate(seniorHealthProvider(link.seniorId)),
            child: Text(l10n.tryAgain),
          ),
        ],
        _ => [const Center(child: CircularProgressIndicator())],
      },
    );
  }
}

/// Caregiver: the senior's daily check-in, with mood, note and the time.
class CaregiverCheckInScreen extends StatelessWidget {
  const CaregiverCheckInScreen({super.key, required this.seniorId});

  final String seniorId;

  @override
  Widget build(BuildContext context) => _LinkedSeniorPage(
    seniorId: seniorId,
    page: (link) => _HealthPage(
      link: link,
      title: AppLocalizations.of(context).checkInSection,
      body: (health) => _CheckInSection(link: link, health: health),
    ),
  );
}

/// Caregiver: the senior's medicines, adherence and today's doses.
class CaregiverMedicineScreen extends StatelessWidget {
  const CaregiverMedicineScreen({super.key, required this.seniorId});

  final String seniorId;

  @override
  Widget build(BuildContext context) => _LinkedSeniorPage(
    seniorId: seniorId,
    page: (link) => _HealthPage(
      link: link,
      title: AppLocalizations.of(context).medicineSection,
      body: (health) => _MedicineSection(link: link, health: health),
    ),
  );
}

/// Caregiver: what the senior shares (they change it, not the caregiver),
/// and the way to unlink.
class CaregiverSharingScreen extends ConsumerWidget {
  const CaregiverSharingScreen({super.key, required this.seniorId});

  final String seniorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _LinkedSeniorPage(
    seniorId: seniorId,
    page: (link) => _Sharing(link: link),
  );
}

class _Sharing extends ConsumerWidget {
  const _Sharing({required this.link});

  final Link link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final scheme = Theme.of(context).colorScheme;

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
      title: l10n.sharesWithYou(link.otherName),
      children: [
        row(Icons.favorite_rounded, l10n.permHealth, link.canViewHealth),
        row(Icons.place_rounded, l10n.permLocation, link.canViewLocation),
        row(
          Icons.notifications_rounded,
          l10n.permAlerts,
          link.canReceiveAlerts,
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

/// An open SOS: when, Call, and "Mark as dealt with" (confirmed).
class _SosCard extends ConsumerStatefulWidget {
  const _SosCard({required this.link, required this.sos});

  final Link link;
  final SosEvent sos;

  @override
  ConsumerState<_SosCard> createState() => _SosCardState();
}

class _SosCardState extends ConsumerState<_SosCard> {
  bool _busy = false;
  BackendError? _error;

  Future<void> _resolve() async {
    final l10n = AppLocalizations.of(context);
    final name = widget.link.otherName;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.sosResolveTitle(name)),
        content: Text(l10n.sosResolveBody(name)),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.sosResolve),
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
      await ref.read(backendProvider)!.resolveSos(widget.sos.id);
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
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final name = widget.link.otherName;
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(AppTokens.radius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.emergency_rounded,
                    color: scheme.onError,
                    size: 40,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.sosAlertTitle(name),
                      style: text.titleLarge?.copyWith(color: scheme.onError),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                [
                  l10n.sosAlertBody(clockText(context, widget.sos.createdAt)),
                  widget.sos.location == null
                      ? l10n.sosNoLocationForCaregiver
                      : l10n.sosHasLocation,
                ].join('\n'),
                style: text.bodyLarge?.copyWith(color: scheme.onError),
              ),
              const SizedBox(height: AppTokens.gap),
              if (widget.link.otherPhone != null) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTokens.surface,
                    foregroundColor: AppTokens.ink,
                  ),
                  onPressed: () => launchUrl(
                    Uri(scheme: 'tel', path: widget.link.otherPhone),
                  ),
                  icon: const Icon(Icons.call_rounded),
                  label: Text(l10n.callPerson(name)),
                ),
                const SizedBox(height: 12),
              ],
              // The SOS position goes to everyone alerted (the senior's
              // screen says so). Without location access there is no live
              // map, so it opens in Google Maps instead.
              if (widget.sos.location case final at?) ...[
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                    side: BorderSide(color: scheme.onError, width: 2),
                  ),
                  onPressed: () => widget.link.canViewLocation
                      ? context.push(
                          '/caregiver/senior/${widget.link.seniorId}/map',
                        )
                      : launchUrl(
                          Uri.https('www.google.com', '/maps/search/', {
                            'api': '1',
                            'query': '${at.latitude},${at.longitude}',
                          }),
                          mode: LaunchMode.externalApplication,
                        ),
                  icon: const Icon(Icons.map_rounded),
                  label: Text(l10n.seeOnMap),
                ),
                const SizedBox(height: 12),
              ],
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  // The theme fills outlined buttons white; on the red card
                  // it stays red with a white outline.
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                  side: BorderSide(color: scheme.onError, width: 2),
                ),
                onPressed: _busy ? () {} : _resolve,
                icon: const Icon(Icons.check_rounded),
                label: Text(_busy ? l10n.saving : l10n.sosResolve),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                ErrorPanel(backendErrorText(l10n, _error!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Today's "I'm OK", the mood and note if given, and the time by which the
/// caregiver expects it (which they may change).
class _CheckInSection extends ConsumerStatefulWidget {
  const _CheckInSection({required this.link, required this.health});

  final Link link;
  final SeniorHealth health;

  @override
  ConsumerState<_CheckInSection> createState() => _CheckInSectionState();
}

class _CheckInSectionState extends ConsumerState<_CheckInSection> {
  bool _busy = false;
  BackendError? _error;

  Future<void> _changeTime() async {
    final l10n = AppLocalizations.of(context);
    final current = widget.health.checkInDueBy;
    final picked = await showTimePicker(
      context: context,
      helpText: l10n.checkInTimePickerTitle,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    final minutes = (picked.hour * 60 + picked.minute).clamp(6 * 60, 22 * 60);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(backendProvider)!
          .setCheckInDueBy(widget.link.seniorId, minutes);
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
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final now = ref.watch(clockProvider)();
    final link = widget.link;
    final health = widget.health;

    if (!link.canReceiveAlerts) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoPanel(
            icon: Icons.visibility_off_rounded,
            tone: BadgeTone.neutral,
            body: l10n.notSharedAlerts(link.otherName),
          ),
        ],
      );
    }

    final today = checkInToday(health, now);
    final checkIn = today.checkIn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: seniorTodayStatus(
            context,
            link: link,
            health: _withoutSos(health),
            now: now,
          ),
        ),
        if (checkIn?.mood != null) ...[
          const SizedBox(height: 8),
          Text(
            l10n.moodToday(moodText(l10n, checkIn!.mood!)),
            style: text.bodyLarge,
          ),
        ],
        if (checkIn?.note != null) ...[
          const SizedBox(height: 8),
          Text(l10n.noteToday(checkIn!.note!), style: text.bodyLarge),
        ],
        if (today.state == CheckInState.missed && link.otherPhone != null) ...[
          const SizedBox(height: 8),
          Text(
            l10n.checkInMissedHelp(link.otherName),
            style: text.bodyLarge?.copyWith(color: colors.muted),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          l10n.checkInDueBy(minutesText(context, health.checkInDueBy)),
          style: text.bodyLarge?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? () {} : _changeTime,
          icon: const Icon(Icons.schedule_rounded),
          label: Text(_busy ? l10n.saving : l10n.changeCheckInTime),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          ErrorPanel(backendErrorText(l10n, _error!)),
        ],
      ],
    );
  }
}

/// Adherence in words ("6 of 7 doses taken in the last 7 days"), then
/// today's doses with their status, and the way to manage the list.
class _MedicineSection extends ConsumerWidget {
  const _MedicineSection({required this.link, required this.health});

  final Link link;
  final SeniorHealth health;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final now = ref.watch(clockProvider)();

    if (!link.canViewHealth) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoPanel(
            icon: Icons.visibility_off_rounded,
            tone: BadgeTone.neutral,
            body: l10n.notSharedHealth(link.otherName),
          ),
        ],
      );
    }

    final manage = OutlinedButton.icon(
      onPressed: () =>
          context.push('/caregiver/senior/${link.seniorId}/medicines'),
      icon: const Icon(Icons.edit_rounded),
      label: Text(l10n.manageMedicines),
    );

    if (health.medicines.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.noMedicinesTheirs(link.otherName),
            style: text.bodyLarge?.copyWith(color: colors.muted),
          ),
          const SizedBox(height: AppTokens.gap),
          manage,
        ],
      );
    }

    final week = weekAdherence(health, now);
    final doses = dosesOn(dateOnly(now), health, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          week.counted == 0
              ? l10n.adherenceNone
              : l10n.adherenceWeek(week.taken, week.counted),
          style: text.titleMedium,
        ),
        const SizedBox(height: AppTokens.gap),
        Text(l10n.today, style: text.titleMedium),
        const SizedBox(height: 4),
        if (doses.isEmpty)
          Text(
            l10n.noDosesToday,
            style: text.bodyLarge?.copyWith(color: colors.muted),
          ),
        for (final dose in doses)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PillDot.of(
                        dose.medicine,
                        size: dose.medicine.look == null ? 20 : 40,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${clockText(context, dose.at)}  '
                          '${dose.medicine.label}',
                          style: text.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  doseStatus(context, dose),
                ],
              ),
            ),
          ),
        const SizedBox(height: AppTokens.gap),
        manage,
      ],
    );
  }
}
