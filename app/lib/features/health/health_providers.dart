import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/health_models.dart';
import '../../core/backend/models.dart';
import '../../core/clock.dart';
import '../../core/reminders/reminders.dart';
import '../../core/settings/settings_controller.dart';
import '../../l10n/gen/app_localizations.dart';
import 'health_format.dart';
import 'health_logic.dart';

/// Medicines, doses, check-ins and any open SOS for one senior, the last
/// 8 days. Reloads by itself when any of it changes on the server, so the
/// caregiver sees "Taken" moments after the senior taps it.
final seniorHealthProvider = FutureProvider.family<SeniorHealth, String>((
  ref,
  seniorId,
) async {
  final backend = ref.watch(backendProvider);
  if (backend == null) {
    throw const BackendException(BackendError.unknown, 'No server');
  }
  final changes = backend
      .healthChanges(seniorId)
      .listen((_) => ref.invalidateSelf());
  ref.onDispose(changes.cancel);
  final today = dateOnly(ref.read(clockProvider)());
  return backend.fetchSeniorHealth(
    seniorId,
    since: today.subtract(const Duration(days: 7)),
  );
});

/// The signed-in senior's own health, or null when signed out or in the
/// preview. A function rather than a derived provider, so the screen watches
/// [seniorHealthProvider] directly.
AsyncValue<SeniorHealth>? watchMyHealth(WidgetRef ref) {
  final id = ref.watch(authUserIdProvider).value;
  if (id == null || ref.watch(backendProvider) == null) return null;
  return ref.watch(seniorHealthProvider(id));
}

/// Reminder words in the app's language (they are shown by the phone, outside
/// any screen, so they cannot use the widget tree's localisations).
final reminderLabelsProvider = Provider<ReminderLabels>((ref) {
  final l10n = lookupAppLocalizations(ref.watch(settingsProvider).locale);
  return ReminderLabels(
    channelName: l10n.reminderChannel,
    alertChannelName: l10n.alertChannel,
    taken: l10n.reminderTaken,
    snooze: l10n.reminderSnooze,
  );
});

/// The phone's medicine reminders for [health]: one per medicine time.
List<ReminderSlot> reminderSlots(AppLocalizations l10n, SeniorHealth health) =>
    [
      for (final medicine in health.medicines)
        for (final time in medicine.times)
          ReminderSlot(
            timeId: time.id,
            minutes: time.minutes,
            days: time.days,
            title: medicine.label,
            body: reminderBody(l10n, medicine),
          ),
    ];
