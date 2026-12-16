import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/health/health_logic.dart';
import '../../features/health/health_providers.dart';
import '../../l10n/gen/app_localizations.dart';
import '../models/user_role.dart';
import '../settings/settings_controller.dart';
import '../backend/backend.dart';
import '../backend/models.dart';
import '../clock.dart';
import '../routing/router.dart';
import 'reminders.dart';

/// Keeps the phone's medicine reminders in step with the signed-in senior's
/// medicine list, and acts on taps on Babushka's notifications:
/// - "Taken" on a medicine reminder records the dose, then opens My medicine.
/// - "Remind me in 10 min" rings again in 10 minutes.
/// - Tapping a reminder opens My medicine; tapping an SOS alert opens that
///   senior's page.
class ReminderResponder extends ConsumerStatefulWidget {
  const ReminderResponder({super.key, required this.child});

  final Widget child;

  static const snoozeFor = Duration(minutes: 10);

  @override
  ConsumerState<ReminderResponder> createState() => _ReminderResponderState();
}

class _ReminderResponderState extends ConsumerState<ReminderResponder> {
  StreamSubscription<ReminderTap>? _taps;

  /// What was last handed to the phone, so it is only rescheduled on change.
  String? _scheduled;

  @override
  void initState() {
    super.initState();
    final reminders = ref.read(remindersProvider);
    _taps = reminders.taps.listen(_onTap);
    reminders.start(ref.read(reminderLabelsProvider));
  }

  @override
  void dispose() {
    _taps?.cancel();
    super.dispose();
  }

  Future<void> _onTap(ReminderTap tap) async {
    final router = ref.read(routerProvider);
    switch (tap.kind) {
      case 'dose':
        if (tap.action == ReminderAction.snooze) {
          await ref
              .read(remindersProvider)
              .snooze(
                tap,
                ref.read(reminderLabelsProvider),
                ReminderResponder.snoozeFor,
              );
          return;
        }
        if (tap.action == ReminderAction.taken) {
          final backend = ref.read(backendProvider);
          final minutes = tap.payload['minutes'] as int?;
          final timeId = tap.payload['timeId'] as String?;
          if (backend?.currentUserId != null &&
              minutes != null &&
              timeId != null) {
            final now = ref.read(clockProvider)();
            final at = nearestDoseTime(minutes, now);
            // Outside the dose's window, "Taken" from the notification does
            // nothing; My medicine then shows why. If the medicines are not
            // loaded yet the usual two hours is used, and the database
            // still refuses a dose outside its real window.
            final medicines = ref
                .read(seniorHealthProvider(backend!.currentUserId!))
                .value
                ?.medicines;
            final medicine = medicines
                ?.where((m) => m.times.any((t) => t.id == timeId))
                .firstOrNull;
            final window = medicine == null
                ? takeWindow
                : doseWindow(
                    medicine,
                    medicine.times.firstWhere((t) => t.id == timeId),
                  );
            if (canMarkDose(at, now, window)) {
              try {
                await backend.logDose(timeId, at);
                ref.invalidate(seniorHealthProvider(backend.currentUserId!));
              } on BackendException {
                // My medicine still shows the dose with its "I took it"
                // button, so nothing is lost.
              }
            }
          }
        }
        router.go('/senior/medicine');
      case 'sos' || 'support':
        router.go('/caregiver/senior/${tap.payload['seniorId']}');
      case 'zone':
        router.go('/caregiver/senior/${tap.payload['seniorId']}/map');
      default:
        break;
    }
  }

  /// Reschedules when the medicine list or the language changes. Done here,
  /// above every screen, so it runs whichever screen is open.
  void _syncReminders() {
    final reminders = ref.read(remindersProvider);
    final id = ref.watch(authUserIdProvider).value;
    final role = ref.watch(profileProvider).value?.role;
    if (!reminders.isSupported || id == null || role != UserRole.senior) {
      return;
    }
    final health = ref.watch(seniorHealthProvider(id)).value;
    if (health == null) return;
    final locale = ref.watch(settingsProvider).locale;
    final slots = reminderSlots(lookupAppLocalizations(locale), health);
    final key = [
      locale.languageCode,
      for (final s in slots)
        '${s.timeId}|${s.minutes}|${s.days}|${s.title}|${s.body}',
    ].join(';');
    if (key == _scheduled) return;
    _scheduled = key;
    final labels = ref.read(reminderLabelsProvider);
    scheduleMicrotask(() => reminders.schedule(slots, labels));
  }

  @override
  Widget build(BuildContext context) {
    _syncReminders();
    return widget.child;
  }
}
