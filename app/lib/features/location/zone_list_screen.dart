import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import 'location_format.dart';
import 'location_providers.dart';

/// Caregiver: a senior's safe places. Tap one to change it, or add one.
/// The family is told when the senior arrives at or leaves any of them.
class ZoneListScreen extends ConsumerWidget {
  const ZoneListScreen({super.key, required this.seniorId});

  final String seniorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final name =
        ref
            .watch(linksProvider)
            .value
            ?.where((l) => l.seniorId == seniorId)
            .firstOrNull
            ?.otherName ??
        '';
    final location = ref.watch(seniorLocationProvider(seniorId));
    final base = '/caregiver/senior/$seniorId/zones';

    return AppPage(
      title: l10n.safePlacesFor(name),
      children: [
        Text(
          l10n.safePlacesCaregiverHint(name),
          style: text.bodyLarge?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppTokens.gap),
        ...switch (location) {
          AsyncValue(:final value?) when value.zones.isEmpty => [
            InfoPanel(
              icon: Icons.home_work_rounded,
              tone: BadgeTone.teal,
              title: l10n.noSafePlacesTitle,
              body: l10n.noSafePlaces(name),
            ),
            const SizedBox(height: AppTokens.gap),
          ],
          AsyncValue(:final value?) => [
            for (final z in value.zones) ...[
              ActionCard(
                icon: Icons.home_work_rounded,
                title: z.name,
                description: [
                  zoneSizeText(l10n, z),
                  switch (value.inside[z.id]) {
                    true => l10n.hereNow,
                    false => l10n.notHere,
                    null => l10n.notKnownYet,
                  },
                ].join(' · '),
                onTap: () => context.push('$base/${z.id}'),
              ),
              const SizedBox(height: AppTokens.gap),
            ],
          ],
          AsyncValue(:final error?) => [
            ErrorPanel(errorText(l10n, error)),
            const SizedBox(height: AppTokens.gap),
            FilledButton(
              onPressed: () => ref.invalidate(seniorLocationProvider(seniorId)),
              child: Text(l10n.tryAgain),
            ),
            const SizedBox(height: AppTokens.gap),
          ],
          _ => [
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: AppTokens.gap),
          ],
        },
        FilledButton.icon(
          onPressed: () => context.push('$base/add'),
          icon: const Icon(Icons.add_location_alt_rounded),
          label: Text(l10n.addSafePlace),
        ),
      ],
    );
  }
}
