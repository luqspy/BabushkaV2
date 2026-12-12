import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/reminders/reminders.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../health/health_providers.dart';
import '../medicine/medicine_today_screen.dart';

/// Senior: are reminders on, and when will the phone ring? Asks for the
/// notification permission here, after saying why (just-in-time, §6).
class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  bool _asked = false;
  bool _testSent = false;

  Future<void> _turnOn() async {
    final granted = await ref.read(remindersProvider).requestPermission();
    ref.invalidate(reminderPermissionProvider);
    setState(() => _asked = !granted);
  }

  Future<void> _test() async {
    final l10n = AppLocalizations.of(context);
    await ref
        .read(remindersProvider)
        .showNow(
          title: l10n.testReminderTitle,
          body: l10n.testReminderBody,
          payload: const {'kind': 'test'},
          labels: ref.read(reminderLabelsProvider),
        );
    setState(() => _testSent = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final reminders = ref.watch(remindersProvider);
    final permission = ref.watch(reminderPermissionProvider);
    final health = watchMyHealth(ref);

    final status = <Widget>[
      if (!reminders.isSupported)
        InfoPanel(
          icon: Icons.phone_android_rounded,
          tone: BadgeTone.amber,
          title: l10n.remindersWebTitle,
          body: l10n.remindersWebBody,
        )
      else if (permission.isLoading)
        const Center(child: CircularProgressIndicator())
      else if (permission.value == true) ...[
        InfoPanel(
          icon: Icons.notifications_active_rounded,
          tone: BadgeTone.teal,
          title: l10n.remindersOnTitle,
          body: l10n.remindersOnBody,
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _test,
          icon: const Icon(Icons.notifications_rounded),
          label: Text(l10n.sendTestReminder),
        ),
        if (_testSent) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(l10n.testReminderSent, style: text.bodyLarge),
          ),
        ],
      ] else ...[
        InfoPanel(
          icon: Icons.notifications_off_rounded,
          tone: BadgeTone.amber,
          title: l10n.remindersOffTitle,
          body: _asked ? l10n.remindersDenied : l10n.remindersWhy,
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _turnOn,
          icon: const Icon(Icons.notifications_rounded),
          label: Text(l10n.turnOnReminders),
        ),
      ],
    ];

    final times = <Widget>[];
    final data = health?.value;
    if (health != null && data == null) {
      times.add(
        health.hasError
            ? ErrorPanel(errorText(l10n, health.error))
            : const Center(child: CircularProgressIndicator()),
      );
    } else if (data != null) {
      final slots = [
        for (final m in data.medicines)
          for (final t in m.times) (medicine: m, time: t),
      ]..sort((a, b) => a.time.minutes.compareTo(b.time.minutes));
      if (slots.isEmpty) {
        times.addAll([
          Text(
            l10n.noMedicinesBody,
            style: text.bodyLarge?.copyWith(color: colors.muted),
          ),
          const SizedBox(height: AppTokens.gap),
          FilledButton.icon(
            onPressed: () => context.push('/senior/medicine/add'),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.addMedicine),
          ),
        ]);
      }
      for (final s in slots) {
        times.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 112),
                    child: Text(
                      minutesText(context, s.time.minutes),
                      style: text.titleLarge,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            PillDot.of(
                              s.medicine,
                              size: s.medicine.look == null ? 20 : 40,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.medicine.label,
                                style: text.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          daysText(context, s.time.days),
                          style: text.bodyLarge?.copyWith(color: colors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }

    return AppPage(
      title: l10n.reminders,
      children: [
        ...status,
        const SizedBox(height: AppTokens.gap * 1.5),
        Semantics(
          header: true,
          child: Text(l10n.reminderTimes, style: text.titleLarge),
        ),
        const SizedBox(height: 8),
        ...times,
      ],
    );
  }
}
