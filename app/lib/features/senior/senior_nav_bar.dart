import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/illustration.dart';
import '../../l10n/gen/app_localizations.dart';

/// Senior bottom bar, after Grab's: flat and full width, every item an icon
/// with its word underneath (G10, G16), the current one in green on a mint
/// pill. The AI friend item shows Oyen, the mascot.
class SeniorNavBar extends StatelessWidget {
  const SeniorNavBar({
    super.key,
    required this.onMedicine,
    required this.onAiFriend,
  });

  final VoidCallback onMedicine;
  final VoidCallback onAiFriend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    return Semantics(
      container: true,
      label: l10n.seniorNavLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTokens.surface,
          border: Border(
            top: BorderSide(
              color: colors.highContrast
                  ? colors.interactiveBorder
                  : colors.divider,
              width: colors.highContrast ? 2 : 1,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _NavItem(
                    icon: const Icon(Icons.home_rounded),
                    label: l10n.navHome,
                    selected: true,
                    onTap: () {},
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: const Icon(Icons.medication_rounded),
                    label: l10n.navMedicine,
                    selected: false,
                    onTap: onMedicine,
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: const ClayIcon(Illustration.aiFriend, size: 32),
                    label: l10n.navAiFriend,
                    selected: false,
                    onTap: onAiFriend,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = BabushkaColors.of(context);
    final text = Theme.of(context).textTheme;
    final colour = selected ? scheme.primary : scheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radius),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppTokens.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 36,
                  decoration: BoxDecoration(
                    color: selected ? colors.pressedFill : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    border: selected && colors.highContrast
                        ? Border.all(color: scheme.primary, width: 2)
                        : null,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: colour,
                      size: AppTokens.iconSize,
                    ),
                    child: Center(child: icon),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style:
                      (selected
                              ? text.labelMedium?.weighted(FontWeight.w600)
                              : text.labelMedium)
                          ?.copyWith(color: colour),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
