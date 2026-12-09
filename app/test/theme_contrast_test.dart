import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:babushka/core/theme/app_theme.dart';

/// WCAG 2.x contrast ratio.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final hc in [false, true]) {
    final minText = hc ? 7.0 : 4.5;
    group(hc ? 'high-contrast theme' : 'standard theme', () {
      final theme = AppTheme.light(highContrast: hc);
      final s = theme.colorScheme;
      final c = theme.extension<BabushkaColors>()!;
      final bg = theme.scaffoldBackgroundColor;

      // Text and the background it sits on (G14).
      final textPairs = <String, (Color, Color)>{
        'text on background': (s.onSurface, bg),
        'text on surface': (s.onSurface, s.surface),
        'muted text on surface': (c.muted, s.surface),
        'muted text on background': (c.muted, bg),
        'on primary': (s.onPrimary, s.primary),
        'on secondary': (s.onSecondary, s.secondary),
        'on error (SOS)': (s.onError, s.error),
        'primary on background': (s.primary, bg),
        'primary on pressed card': (s.primary, c.pressedFill),
        'secondary on surface': (s.secondary, s.surface),
        'white on success (I\'m OK)': (Colors.white, c.success),
        for (final tone in BadgeTone.values) ...{
          'text on ${tone.name} panel': (s.onSurface, c.panelFill(tone)),
        },
        'white on green button': (s.onPrimary, s.primary),
        if (!hc) ...{
          'title on header band': (Colors.white, AppTokens.band),
          'muted lead on header band': (AppTokens.onBandMuted, AppTokens.band),
        },
      };
      textPairs.forEach((name, pair) {
        test('$name ≥ $minText:1', () {
          expect(contrast(pair.$1, pair.$2), greaterThanOrEqualTo(minText));
        });
      });

      // Boundaries of tappable things and icon badges (WCAG 1.4.11, G13).
      final uiPairs = <String, (Color, Color)>{
        'card border on background': (c.interactiveBorder, bg),
        'card border on surface': (c.interactiveBorder, s.surface),
        for (final tone in BadgeTone.values) ...{
          '${tone.name} card icon on white': (c.badgeIcons[tone]!, s.surface),
          '${tone.name} panel icon': (c.badgeIcons[tone]!, c.panelFill(tone)),
        },
      };
      uiPairs.forEach((name, pair) {
        test('$name ≥ 3:1', () {
          expect(contrast(pair.$1, pair.$2), greaterThanOrEqualTo(3.0));
        });
      });

      test('body text is at least 20sp, nothing below 16sp', () {
        final t = theme.textTheme;
        expect(t.bodyMedium!.fontSize, greaterThanOrEqualTo(20));
        for (final style in [
          t.bodySmall,
          t.labelLarge,
          t.labelMedium,
          t.labelSmall,
        ]) {
          expect(style!.fontSize, greaterThanOrEqualTo(16));
        }
      });
    });
  }
}
