import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Information that is read, not tapped. Tinted and borderless so it can
/// never be mistaken for a button (G13); short by design (G17).
class InfoPanel extends StatelessWidget {
  const InfoPanel({
    super.key,
    required this.icon,
    required this.body,
    this.title,
    this.tone = BadgeTone.sky,
  });

  final IconData icon;
  final String? title;
  final String body;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = BabushkaColors.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.gap),
      decoration: BoxDecoration(
        color: colors.panelFill(tone),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppTokens.iconSize, color: colors.badgeIcons[tone]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Semantics(
                    header: true,
                    child: Text(title!, style: text.titleLarge),
                  ),
                Text(body, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
