import 'package:flutter/material.dart';

/// Senior-friendly design tokens. The reasons behind each value are in
/// `.claude/skills/babushka-senior-ux/references/tokens.md` and
/// `docs/design/DESIGN_DECISIONS.md` (guidelines G1–G25).
///
/// Enforced by test/theme_contrast_test.dart: text ≥ 4.5:1 (≥ 7:1 in high
/// contrast), interactive borders ≥ 3:1.
class AppTokens {
  const AppTokens._();

  // Size and spacing (dp)
  static const double minTouchTarget = 64;
  static const double minSecondaryTarget = 48;
  static const double gap = 16;
  static const double pagePadding = 20;

  /// Cards, panels and SOS. Buttons are fully rounded (stadium).
  static const double radius = 24;
  static const double cardPadding = 20;
  static const double borderWidth = 2;
  static const double activeBorderWidth = 3;
  static const double badgeSize = 56;
  static const double readingWidth = 640;

  // Two icon sizes only: controls and rows, and icon badges.
  static const double iconSize = 28;
  static const double badgeIconSize = 32;

  /// Designed by the Braille Institute for readers with low vision; letters
  /// that are easy to confuse (I l 1, O 0, rn m) are drawn to differ.
  static const fontFamily = 'AtkinsonHyperlegibleNext';

  // Standard palette
  /// Grab-style green, darkened from #00B14F (2.6:1 on white) so white text
  /// on it and it as text on white both pass 4.5:1.
  static const primary = Color(0xFF007A3C);

  /// Dark green header band on the senior home.
  static const band = Color(0xFF0B5A3A);
  static const onBandMuted = Color(0xFFD3EBDD);
  static const secondary = Color(0xFF5B4BA8);

  /// Warm paper, like a page of the tear-off wall calendar.
  static const background = Color(0xFFF6F4EF);

  /// Soft two-layer neutral card shadow: a tight contact edge and a wide,
  /// faint lift.
  static const cardShadow = [
    BoxShadow(color: Color(0x14172220), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0F172220), blurRadius: 16, offset: Offset(0, 6)),
  ];
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF172220);
  static const muted = Color(0xFF465552);
  static const interactiveBorder = Color(0xFF758783);
  static const divider = Color(0xFFC4D3D0);
  static const danger = Color(0xFFB3261E);
  static const success = Color(0xFF007A3C);

  static const tintNeutral = Color(0xFFE7EEEC);

  static const tintTeal = Color(0xFFE3F5EA);
  static const tintSky = Color(0xFFDBEEFF);
  static const tintLilac = Color(0xFFEAE4FF);
  static const tintAmber = Color(0xFFFFEDCF);
  static const iconSky = Color(0xFF1F5F8B);
  static const iconAmber = Color(0xFF8A5A00);

  /// Pill swatches on the medicine screens. Always shown with the colour's
  /// name, and with an [ink] outline so a white pill shows on white.
  static const pillColours = {
    'white': Color(0xFFFFFFFF),
    'yellow': Color(0xFFF5D547),
    'orange': Color(0xFFF08A24),
    'pink': Color(0xFFF2A7C3),
    'red': Color(0xFFC8342B),
    'blue': Color(0xFF3B7DD8),
    'green': Color(0xFF3E9B57),
    'brown': Color(0xFF8B5A2B),
    'purple': Color(0xFF9B82D1),
  };

  // High-contrast palette
  static const hcPrimary = Color(0xFF00401F);
  static const hcSecondary = Color(0xFF2E2273);
  static const hcBackground = Color(0xFFFFFFFF);
  static const hcInk = Color(0xFF000000);
  static const hcMuted = Color(0xFF1F2A28);
  static const hcDanger = Color(0xFF8C0000);
  static const hcSuccess = Color(0xFF0B3F1F);
}

/// The tint + icon colour pair of an icon badge.
///
/// Badges on cards are [neutral]. A colour is used only when it means
/// something: [amber] for warnings (scams, not ready yet).
enum BadgeTone { neutral, teal, sky, lilac, amber }

/// Colours Material's ColorScheme has no slot for.
@immutable
class BabushkaColors extends ThemeExtension<BabushkaColors> {
  const BabushkaColors({
    required this.highContrast,
    required this.success,
    required this.muted,
    required this.interactiveBorder,
    required this.divider,
    required this.pressedFill,
    required this.badgeBackgrounds,
    required this.badgeIcons,
  });

  final bool highContrast;
  final Color success;
  final Color muted;
  final Color interactiveBorder;
  final Color divider;
  final Color pressedFill;
  final Map<BadgeTone, Color> badgeBackgrounds;
  final Map<BadgeTone, Color> badgeIcons;

  /// Background of non-interactive information panels: tinted, borderless,
  /// so they never look like buttons (G13).
  Color panelFill(BadgeTone tone) =>
      highContrast ? const Color(0xFFEBEBEB) : badgeBackgrounds[tone]!;

  static BabushkaColors of(BuildContext context) =>
      Theme.of(context).extension<BabushkaColors>()!;

  static const standard = BabushkaColors(
    highContrast: false,
    success: AppTokens.success,
    muted: AppTokens.muted,
    interactiveBorder: AppTokens.interactiveBorder,
    divider: AppTokens.divider,
    pressedFill: AppTokens.tintTeal,
    badgeBackgrounds: {
      BadgeTone.neutral: AppTokens.tintNeutral,
      BadgeTone.teal: AppTokens.tintTeal,
      BadgeTone.sky: AppTokens.tintSky,
      BadgeTone.lilac: AppTokens.tintLilac,
      BadgeTone.amber: AppTokens.tintAmber,
    },
    badgeIcons: {
      BadgeTone.neutral: AppTokens.ink,
      BadgeTone.teal: AppTokens.primary,
      BadgeTone.sky: AppTokens.iconSky,
      BadgeTone.lilac: AppTokens.secondary,
      BadgeTone.amber: AppTokens.iconAmber,
    },
  );

  static const highContrastColors = BabushkaColors(
    highContrast: true,
    success: AppTokens.hcSuccess,
    muted: AppTokens.hcMuted,
    interactiveBorder: AppTokens.hcInk,
    divider: AppTokens.hcInk,
    pressedFill: Color(0xFFE0E0E0),
    badgeBackgrounds: {
      BadgeTone.neutral: AppTokens.hcBackground,
      BadgeTone.teal: AppTokens.hcBackground,
      BadgeTone.sky: AppTokens.hcBackground,
      BadgeTone.lilac: AppTokens.hcBackground,
      BadgeTone.amber: AppTokens.hcBackground,
    },
    badgeIcons: {
      BadgeTone.neutral: AppTokens.hcInk,
      BadgeTone.teal: AppTokens.hcInk,
      BadgeTone.sky: AppTokens.hcInk,
      BadgeTone.lilac: AppTokens.hcInk,
      BadgeTone.amber: AppTokens.hcInk,
    },
  );

  @override
  BabushkaColors copyWith() => this;

  @override
  BabushkaColors lerp(BabushkaColors? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}

class AppTheme {
  const AppTheme._();

  static ThemeData light({bool highContrast = false}) {
    final hc = highContrast;
    final colors = hc
        ? BabushkaColors.highContrastColors
        : BabushkaColors.standard;
    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: hc ? AppTokens.hcPrimary : AppTokens.primary,
      onPrimary: Colors.white,
      secondary: hc ? AppTokens.hcSecondary : AppTokens.secondary,
      onSecondary: Colors.white,
      error: hc ? AppTokens.hcDanger : AppTokens.danger,
      onError: Colors.white,
      surface: AppTokens.surface,
      onSurface: hc ? AppTokens.hcInk : AppTokens.ink,
      onSurfaceVariant: colors.muted,
      outline: colors.interactiveBorder,
      outlineVariant: colors.divider,
    );
    final background = hc ? AppTokens.hcBackground : AppTokens.background;
    final text = _textTheme(scheme.onSurface);

    const controlShape = StadiumBorder();
    const buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 16);
    const primarySize = Size(
      AppTokens.minTouchTarget * 2,
      AppTokens.minTouchTarget,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: AppTokens.fontFamily,
      textTheme: text,
      hoverColor: colors.pressedFill,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: AppTokens.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        shape: Border(bottom: BorderSide(color: colors.divider)),
      ),
      iconTheme: IconThemeData(
        size: AppTokens.iconSize,
        color: scheme.onSurface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        // Main actions are solid green with white text, as in Grab.
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: primarySize,
          iconSize: AppTokens.iconSize,
          textStyle: text.titleLarge,
          shape: controlShape,
          padding: buttonPadding,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: primarySize,
          iconSize: AppTokens.iconSize,
          textStyle: text.titleMedium,
          foregroundColor: scheme.onSurface,
          backgroundColor: AppTokens.surface,
          side: BorderSide(
            color: scheme.onSurface,
            width: AppTokens.borderWidth,
          ),
          shape: controlShape,
          padding: buttonPadding,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(
            AppTokens.minSecondaryTarget,
            AppTokens.minSecondaryTarget,
          ),
          foregroundColor: scheme.primary,
          iconSize: AppTokens.iconSize,
          textStyle: text.titleMedium,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
      dividerTheme: DividerThemeData(color: colors.divider, thickness: 1),
      // Text fields: white, 2px border (≥ 3:1), label kept above the field
      // rather than vanishing placeholder text, errors in words (G15, G18).
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.surface,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: text.titleMedium,
        floatingLabelStyle: text.titleMedium,
        hintStyle: text.bodyLarge?.copyWith(color: colors.muted),
        helperStyle: text.bodyMedium?.copyWith(color: colors.muted),
        errorStyle: text.bodyMedium?.copyWith(color: scheme.error),
        errorMaxLines: 4,
        helperMaxLines: 3,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 20,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.interactiveBorder, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.interactiveBorder, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 3),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 3),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppTokens.surface,
        indicatorColor: scheme.primary,
        selectedIconTheme: IconThemeData(color: scheme.onPrimary),
        unselectedIconTheme: IconThemeData(color: scheme.onSurface),
        selectedLabelTextStyle: text.labelLarge
            ?.weighted(FontWeight.w600)
            .copyWith(color: scheme.primary),
        unselectedLabelTextStyle: text.labelLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppTokens.surface,
        // Only the admin console (a desktop surface) uses a NavigationBar;
        // 16sp keeps four labels on one line each on a narrow window.
        labelTextStyle: WidgetStatePropertyAll(text.labelSmall),
        indicatorColor: scheme.primary,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
      ),
    );
  }

  static TextTheme _textTheme(Color color) {
    TextStyle s(double size, FontWeight weight, [double height = 1.3]) =>
        TextStyle(
          fontFamily: AppTokens.fontFamily,
          fontSize: size,
          height: height,
          color: color,
        ).weighted(weight);
    // Hierarchy comes from size; weight stays between 400 and 600.
    // Material widgets use the small styles for captions and helper text, so
    // they are raised too: nothing renders below 16sp.
    return TextTheme(
      headlineMedium: s(32, FontWeight.w600, 1.2),
      headlineSmall: s(28, FontWeight.w600, 1.2),
      titleLarge: s(24, FontWeight.w600),
      titleMedium: s(22, FontWeight.w500),
      titleSmall: s(20, FontWeight.w500),
      bodyLarge: s(22, FontWeight.w400, 1.45),
      bodyMedium: s(20, FontWeight.w400, 1.45),
      bodySmall: s(18, FontWeight.w400, 1.4),
      labelLarge: s(20, FontWeight.w500),
      labelMedium: s(18, FontWeight.w500),
      labelSmall: s(16, FontWeight.w500),
    );
  }
}

extension WeightedTextStyle on TextStyle {
  /// Sets the weight on a variable font. `fontWeight` alone picks a static
  /// face, so the matching 'wght' axis value is set as well.
  TextStyle weighted(FontWeight weight) => copyWith(
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
  );
}
