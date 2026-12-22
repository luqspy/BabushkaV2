import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// A plain circle with the first letter of a name. There are no profile
/// photos yet (Sprint 6.1). Screen readers skip it: the name is beside it.
class InitialAvatar extends StatelessWidget {
  const InitialAvatar(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = BabushkaColors.of(context);
    final trimmed = name.trim();
    final letter = trimmed.isEmpty
        ? '?'
        : String.fromCharCodes(trimmed.runes.take(1)).toUpperCase();
    return ExcludeSemantics(
      child: Container(
        width: AppTokens.badgeSize,
        height: AppTokens.badgeSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.panelFill(BadgeTone.sky),
          shape: BoxShape.circle,
        ),
        child: Text(
          letter,
          // Fixed size: it is a picture, and the name beside it grows.
          textScaler: TextScaler.noScaling,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 26,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
