import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/clock.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/calendar_leaf.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/service_tile.dart';
import '../../core/widgets/sos_button.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../planned/planned_feature.dart';
import 'senior_nav_bar.dart';

/// Senior home: one short list in order of importance (G1, G4, G8).
///
/// 1. "I'm OK today" — the only filled card, because it is the daily task
///    (G6). It carries today's date on a calendar leaf, the app's signature.
/// 2. Everyday features, one per row, each with a line saying what it does.
/// 3. The scam checker: the only other coloured badge, because it warns.
/// SOS is pinned below the list, away from the screen edge (G7).
class SeniorHomeScreen extends ConsumerWidget {
  const SeniorHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(clockProvider)();
    final locale = Localizations.localeOf(context).toLanguageTag();
    void open(PlannedFeature f) => context.push(f.path);

    final entries = [
      (
        PlannedFeature.medicine,
        Illustration.medicine,
        l10n.tileMedicine,
        l10n.tileMedicineHint,
      ),
      (
        PlannedFeature.learn,
        Illustration.learn,
        l10n.tileLearn,
        l10n.tileLearnHint,
      ),
      (
        PlannedFeature.familyChat,
        Illustration.familyChat,
        l10n.tileChat,
        l10n.tileChatHint,
      ),
      (
        PlannedFeature.companion,
        Illustration.aiFriend,
        l10n.tileCompanion,
        l10n.tileCompanionHint,
      ),
    ];

    return AppPage(
      band: true,
      lead: l10n.seniorGreeting,
      title: l10n.seniorSubtitle,
      actions: [
        (
          icon: PlannedFeature.reminders.icon,
          label: l10n.reminders,
          onPressed: () => open(PlannedFeature.reminders),
        ),
      ],
      bottom: SosButton(
        onTriggered: () => context.push(PlannedFeature.sos.path),
      ),
      bottomBar: SeniorNavBar(
        onMedicine: () => open(PlannedFeature.medicine),
        onAiFriend: () => open(PlannedFeature.companion),
      ),
      children: [
        ActionCard(
          icon: PlannedFeature.checkIn.icon,
          leading: CalendarLeaf(date: today),
          // The leaf shows the date; the line above the title names the day.
          topLine: DateFormat.EEEE(locale).format(today),
          semanticLabel: [
            DateFormat('EEEE, d MMMM', locale).format(today),
            l10n.tileImOk,
            l10n.tileImOkHint,
          ].join('. '),
          title: l10n.tileImOk,
          description: l10n.tileImOkHint,
          fillColor: BabushkaColors.of(context).success,
          onTap: () => open(PlannedFeature.checkIn),
        ),
        const SizedBox(height: AppTokens.gap),
        // Grab-style service tiles: 2 per row, 1 per row (as wide cards)
        // when the user's text size would squeeze them.
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final twoColumns = constraints.maxWidth / scale >= 300;
            if (!twoColumns) {
              return Column(
                children: [
                  for (final (feature, art, title, hint) in entries) ...[
                    ActionCard(
                      icon: feature.icon,
                      leading: IllustrationTile(art),
                      title: title,
                      description: hint,
                      onTap: () => open(feature),
                    ),
                    const SizedBox(height: AppTokens.gap),
                  ],
                ],
              );
            }
            return Column(
              children: [
                for (var i = 0; i < entries.length; i += 2) ...[
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final j in [i, i + 1]) ...[
                          if (j > i) const SizedBox(width: AppTokens.gap),
                          Expanded(
                            child: ServiceTile(
                              illustration: entries[j].$2,
                              title: entries[j].$3,
                              description: entries[j].$4,
                              onTap: () => open(entries[j].$1),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.gap),
                ],
              ],
            );
          },
        ),
        ActionCard(
          icon: Icons.diversity_1_rounded,
          title: l10n.myFamily,
          description: l10n.myFamilyHint,
          onTap: () => context.push('/senior/family'),
        ),
        const SizedBox(height: AppTokens.gap),
        // A wider gap: the scam checker is a different kind of task.
        const SizedBox(height: AppTokens.gap * 0.5),
        ActionCard(
          icon: PlannedFeature.scamCheck.icon,
          leading: const IllustrationTile(
            Illustration.scamCheck,
            tone: BadgeTone.amber,
          ),
          title: l10n.tileScamCheck,
          description: l10n.tileScamCheckHint,
          onTap: () => open(PlannedFeature.scamCheck),
        ),
      ],
    );
  }
}
