import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/health_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../health/health_providers.dart';

/// Every medicine a senior takes, with its times. The senior and any
/// caregiver with health access use the same screen ([basePath] differs);
/// tapping one opens the form to change or stop it.
class MedicineListScreen extends ConsumerWidget {
  const MedicineListScreen({
    super.key,
    required this.seniorId,
    required this.basePath,
    this.forCaregiver = false,
  });

  final String seniorId;

  /// '/senior/medicine' or '/caregiver/senior/ID/medicines'.
  final String basePath;

  /// A caregiver is looking: the title becomes "Mak Siti's medicines".
  final bool forCaregiver;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final health = ref.watch(seniorHealthProvider(seniorId));
    final seniorName = forCaregiver
        ? ref
              .watch(linksProvider)
              .value
              ?.where((l) => l.seniorId == seniorId)
              .firstOrNull
              ?.otherName
        : null;
    final title = seniorName == null
        ? l10n.myMedicines
        : l10n.theirMedicines(seniorName);

    final addButton = FilledButton.icon(
      onPressed: () => context.push('$basePath/add'),
      icon: const Icon(Icons.add_rounded),
      label: Text(l10n.addMedicine),
    );

    return switch (health) {
      AsyncValue(:final value?) => AppPage(
        title: title,
        children: [
          if (value.medicines.isEmpty) ...[
            Text(
              seniorName == null
                  ? l10n.noMedicinesBody
                  : l10n.noMedicinesTheirs(seniorName),
              style: text.bodyLarge?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: AppTokens.gap * 1.5),
          ],
          for (final medicine in value.medicines) ...[
            _MedicineCard(
              medicine: medicine,
              onTap: () => context.push('$basePath/${medicine.id}'),
            ),
            const SizedBox(height: AppTokens.gap),
          ],
          addButton,
        ],
      ),
      AsyncValue(:final error?) => AppPage(
        title: title,
        children: [
          ErrorPanel(errorText(l10n, error)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(seniorHealthProvider(seniorId)),
            child: Text(l10n.tryAgain),
          ),
        ],
      ),
      _ => AppPage(
        title: title,
        children: const [Center(child: CircularProgressIndicator())],
      ),
    };
  }
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({required this.medicine, required this.onTap});

  final Medicine medicine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final times = medicine.times
        .map((t) => minutesText(context, t.minutes))
        .join(', ');
    final days = medicine.times.isEmpty
        ? ''
        : daysText(context, medicine.times.first.days);
    final colour = pillDescription(l10n, medicine);
    return ActionCard(
      icon: Icons.edit_rounded,
      leading: PillDot.of(medicine, size: medicine.look == null ? 40 : 56),
      title: medicine.label,
      description: [?colour, '$times · $days'].join('\n'),
      semanticLabel: [
        medicine.label,
        ?colour,
        times,
        days,
        l10n.change,
      ].join('. '),
      onTap: onTap,
    );
  }
}
