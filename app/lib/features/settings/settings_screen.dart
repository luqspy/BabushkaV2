import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';

/// Three short sections (G8). Every choice is a large card that says
/// "Selected" in words; there are no switches or radio dots to decode (G16).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  // Language names are shown in their own language so anyone can find theirs.
  static const _languageNames = {'en': 'English', 'ms': 'Bahasa Melayu'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);

    String sizeLabel(TextSize s) => switch (s) {
      TextSize.normal => l10n.textSizeNormal,
      TextSize.large => l10n.textSizeLarge,
      TextSize.extraLarge => l10n.textSizeExtraLarge,
    };

    // The app's text scale is (phone setting × in-app choice). Recover the
    // phone setting so each option can be previewed at its real size.
    final currentScale = MediaQuery.textScalerOf(context).scale(1);
    final osScale = currentScale / settings.textSize.scale;

    return AppPage(
      title: l10n.settings,
      showSettings: false,
      children: [
        _Section(
          title: l10n.textSize,
          hint: l10n.textSizeHint,
          options: [
            for (final size in TextSize.values)
              MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(
                    (osScale * size.scale).clamp(1.0, 2.0),
                  ),
                ),
                child: ChoiceCard(
                  label: sizeLabel(size),
                  selected: settings.textSize == size,
                  onTap: () => controller.setTextSize(size),
                ),
              ),
          ],
        ),
        _Section(
          title: l10n.colours,
          options: [
            ChoiceCard(
              label: l10n.standardColours,
              description: l10n.standardColoursHint,
              selected: !settings.highContrast,
              onTap: () => controller.setHighContrast(false),
            ),
            ChoiceCard(
              label: l10n.highContrast,
              description: l10n.highContrastHint,
              selected: settings.highContrast,
              onTap: () => controller.setHighContrast(true),
            ),
          ],
        ),
        _Section(
          title: l10n.language,
          options: [
            for (final locale in SettingsController.supportedLocales)
              ChoiceCard(
                label: _languageNames[locale.languageCode]!,
                selected: settings.locale.languageCode == locale.languageCode,
                onTap: () => controller.setLocale(locale),
              ),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.options, this.hint});

  final String title;
  final String? hint;
  final List<Widget> options;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.gap * 1.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: text.titleLarge)),
          if (hint != null)
            Text(
              hint!,
              style: text.bodyMedium?.copyWith(
                color: BabushkaColors.of(context).muted,
              ),
            ),
          const SizedBox(height: 12),
          // Chips two to a row, like Grab's picker; one to a row when the
          // user's text size would squeeze them.
          LayoutBuilder(
            builder: (context, c) {
              final scale = MediaQuery.textScalerOf(context).scale(1);
              final perRow = c.maxWidth / scale >= 340 ? 2 : 1;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < options.length; i += perRow) ...[
                    if (i > 0) const SizedBox(height: 12),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var j = i; j < i + perRow; j++) ...[
                            if (j > i) const SizedBox(width: 12),
                            Expanded(
                              child: j < options.length
                                  ? options[j]
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
