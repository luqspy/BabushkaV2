import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/clock.dart';
import '../../core/reminders/reminders.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../health/health_logic.dart';
import '../health/health_providers.dart';

/// Whether the phone lets Babushka show reminders.
final reminderPermissionProvider = FutureProvider<bool>(
  (ref) => ref.watch(remindersProvider).hasPermission(),
);

/// Senior: today's medicines in time order, each with one "I took it" button
/// and, for 5 seconds after, a visible Undo (screen-patterns §3).
class MedicineTodayScreen extends ConsumerStatefulWidget {
  const MedicineTodayScreen({super.key});

  /// How long the Undo button stays after "I took it".
  static const undoWindow = Duration(seconds: 5);

  @override
  ConsumerState<MedicineTodayScreen> createState() =>
      _MedicineTodayScreenState();
}

class _MedicineTodayScreenState extends ConsumerState<MedicineTodayScreen> {
  final _busy = <String>{};
  final _undoable = <String>{};
  final _timers = <Timer>[];
  BackendError? _error;

  static String _key(PlannedDose d) =>
      '${d.time.id}@${d.at.millisecondsSinceEpoch}';

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  Future<void> _run(PlannedDose dose, {required bool undo}) async {
    final key = _key(dose);
    setState(() {
      _busy.add(key);
      _error = null;
    });
    final backend = ref.read(backendProvider)!;
    try {
      if (undo) {
        await backend.undoDose(dose.time.id, dose.at);
        _undoable.remove(key);
      } else {
        await backend.logDose(dose.time.id, dose.at);
        HapticFeedback.mediumImpact();
        _undoable.add(key);
        _timers.add(
          Timer(MedicineTodayScreen.undoWindow, () {
            if (mounted) setState(() => _undoable.remove(key));
          }),
        );
      }
      ref.invalidate(seniorHealthProvider(backend.currentUserId!));
    } on BackendException catch (e) {
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy.remove(key));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final now = ref.watch(clockProvider)();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final health = watchMyHealth(ref);
    final reminders = ref.watch(remindersProvider);
    final permission = ref.watch(reminderPermissionProvider).value;

    AppPage page(List<Widget> children) => AppPage(
      lead: DateFormat('EEEE, d MMMM', locale).format(now),
      title: l10n.tileMedicine,
      actions: [
        (
          icon: Icons.notifications_rounded,
          label: l10n.reminders,
          onPressed: () => context.push('/senior/reminders'),
        ),
      ],
      children: children,
    );

    if (health == null || health.isLoading && !health.hasValue) {
      return page(const [Center(child: CircularProgressIndicator())]);
    }
    if (health.hasError && !health.hasValue) {
      return page([
        ErrorPanel(errorText(l10n, health.error)),
        const SizedBox(height: AppTokens.gap),
        FilledButton(
          onPressed: () => ref.invalidate(seniorHealthProvider),
          child: Text(l10n.tryAgain),
        ),
      ]);
    }

    final data = health.requireValue;
    if (data.medicines.isEmpty) {
      return page([
        Semantics(
          header: true,
          child: Text(l10n.noMedicinesTitle, style: text.titleLarge),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.noMedicinesBody,
          style: text.bodyLarge?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        FilledButton.icon(
          onPressed: () => context.push('/senior/medicine/add'),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.addMedicine),
        ),
      ]);
    }

    final doses = dosesForNow(data, now);
    return page([
      if (reminders.isSupported && permission == false) ...[
        InfoPanel(
          icon: Icons.notifications_off_rounded,
          tone: BadgeTone.amber,
          title: l10n.remindersOffTitle,
          body: l10n.remindersOffBody,
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push('/senior/reminders'),
          icon: const Icon(Icons.notifications_rounded),
          label: Text(l10n.turnOnReminders),
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
      ],
      Semantics(header: true, child: Text(l10n.today, style: text.titleLarge)),
      const SizedBox(height: 12),
      if (doses.isEmpty)
        Text(
          l10n.noDosesToday,
          style: text.bodyLarge?.copyWith(color: colors.muted),
        ),
      for (final dose in doses) ...[
        _DoseCard(
          dose: dose,
          busy: _busy.contains(_key(dose)),
          canUndo: _undoable.contains(_key(dose)),
          onTake: () => _run(dose, undo: false),
          onUndo: () => _run(dose, undo: true),
        ),
        const SizedBox(height: AppTokens.gap),
      ],
      if (_error != null) ...[
        ErrorPanel(backendErrorText(l10n, _error!)),
        const SizedBox(height: AppTokens.gap),
      ],
      const SizedBox(height: AppTokens.gap * 0.5),
      OutlinedButton.icon(
        onPressed: () => context.push('/senior/medicine/list'),
        icon: const Icon(Icons.edit_rounded),
        label: Text(l10n.changeMyMedicines),
      ),
    ]);
  }
}

/// One dose: the time in large type, the pill, its status in words, and one
/// button. Not tappable as a whole, so a near-miss does nothing.
class _DoseCard extends StatelessWidget {
  const _DoseCard({
    required this.dose,
    required this.busy,
    required this.canUndo,
    required this.onTake,
    required this.onUndo,
  });

  final PlannedDose dose;
  final bool busy;
  final bool canUndo;
  final VoidCallback onTake;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final medicine = dose.medicine;
    final details = [
      ?pillDescription(l10n, medicine),
      if (medicine.instructions != null) medicine.instructions!,
    ].join('. ');

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius),
        border: Border.all(
          color: colors.highContrast
              ? colors.interactiveBorder
              : colors.divider,
          width: colors.highContrast ? 2 : 1,
        ),
        boxShadow: colors.highContrast ? null : AppTokens.cardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(clockText(context, dose.at), style: text.headlineSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                PillDot.of(medicine, size: medicine.look == null ? 28 : 64),
                const SizedBox(width: 12),
                Expanded(child: Text(medicine.label, style: text.titleLarge)),
              ],
            ),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                details,
                style: text.bodyLarge?.copyWith(color: colors.muted),
              ),
            ],
            const SizedBox(height: 12),
            Semantics(liveRegion: true, child: doseStatus(context, dose)),
            const SizedBox(height: 12),
            // "I took it" only inside the dose's window (usually two hours
            // either side of its time); otherwise a plain sentence says when, instead of a
            // button that does nothing.
            if (dose.state == DoseState.upcoming)
              Text(
                l10n.doseOpensAt(clockText(context, dose.opensAt)),
                style: text.bodyLarge?.copyWith(color: colors.muted),
              )
            else if (dose.state == DoseState.missed)
              Text(
                l10n.doseClosedAt(clockText(context, dose.closesAt)),
                style: text.bodyLarge?.copyWith(color: colors.muted),
              )
            else if (dose.state == DoseState.due) ...[
              Text(
                l10n.doseOpenUntil(clockText(context, dose.closesAt)),
                style: text.bodyLarge?.copyWith(color: colors.muted),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: busy ? () {} : onTake,
                icon: busy
                    ? const SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(
                  busy ? l10n.saving : l10n.iTookIt,
                  textAlign: TextAlign.center,
                ),
              ),
            ] else if (canUndo)
              OutlinedButton.icon(
                onPressed: busy ? () {} : onUndo,
                icon: const Icon(Icons.undo_rounded),
                label: Text(l10n.undo),
              ),
          ],
        ),
      ),
    );
  }
}
