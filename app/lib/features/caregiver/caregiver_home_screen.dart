import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter/services.dart';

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
import '../health/health_format.dart';
import '../health/health_providers.dart';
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
    }

    return switch (links) {
      AsyncData(:final value) when value.isNotEmpty => AppPage(
        title: l10n.caregiverGreeting,
        children: [
          for (final link in value) _SosBanner(link: link),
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
    final status = data == null
        ? (health.hasError ? l10n.statusUnavailable : l10n.loading)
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
