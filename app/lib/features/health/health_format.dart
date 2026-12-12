import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/backend/health_models.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import 'health_logic.dart';

/// "8:00 AM" / "8:00 PG", in the app's language, never relative ("2h ago").
String clockText(BuildContext context, DateTime time) =>
    DateFormat.jm(Localizations.localeOf(context).toLanguageTag()).format(time);

String minutesText(BuildContext context, int minutes) =>
    clockText(context, DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));

String pillColourName(AppLocalizations l10n, PillColour colour) =>
    switch (colour) {
      PillColour.white => l10n.pillWhite,
      PillColour.yellow => l10n.pillYellow,
      PillColour.orange => l10n.pillOrange,
      PillColour.pink => l10n.pillPink,
      PillColour.red => l10n.pillRed,
      PillColour.blue => l10n.pillBlue,
      PillColour.green => l10n.pillGreen,
      PillColour.brown => l10n.pillBrown,
      PillColour.purple => l10n.pillPurple,
    };

/// What the picture shows, in words: "White long pill".
String pillLookName(AppLocalizations l10n, PillLook look) => switch (look) {
  PillLook.whiteLong => l10n.pillLookWhiteLong,
  PillLook.whiteRound => l10n.pillLookWhiteRound,
  PillLook.whiteOval => l10n.pillLookWhiteOval,
  PillLook.whiteHexagon => l10n.pillLookWhiteHexagon,
  PillLook.yellowRound => l10n.pillLookYellowRound,
  PillLook.yellowOval => l10n.pillLookYellowOval,
  PillLook.pinkRound => l10n.pillLookPinkRound,
  PillLook.redRound => l10n.pillLookRedRound,
  PillLook.orangeRound => l10n.pillLookOrangeRound,
  PillLook.blueLong => l10n.pillLookBlueLong,
  PillLook.greenLong => l10n.pillLookGreenLong,
  PillLook.purpleOval => l10n.pillLookPurpleOval,
  PillLook.brownRound => l10n.pillLookBrownRound,
  PillLook.redYellowCapsule => l10n.pillLookRedYellowCapsule,
};

/// "White long pill" (picked picture), "White pill" (colour only, from
/// before pictures existed), or null.
String? pillDescription(AppLocalizations l10n, Medicine medicine) =>
    medicine.look != null
    ? pillLookName(l10n, medicine.look!)
    : medicine.colour != null
    ? l10n.pillOfColour(pillColourName(l10n, medicine.colour!))
    : null;

/// "Every day", or "Mon, Wed, Fri".
String daysText(BuildContext context, Set<int> days) {
  final l10n = AppLocalizations.of(context);
  if (days.length == 7) return l10n.everyDay;
  return (days.toList()..sort()).map((d) => weekdayName(context, d)).join(', ');
}

/// Short weekday name for ISO day [day] (1 = Monday).
String weekdayName(BuildContext context, int day) =>
    DateFormat.E(Localizations.localeOf(context).toLanguageTag())
    // 1 Jan 2024 was a Monday.
    .format(DateTime(2024, 1, day));

/// The line under the medicine name on a reminder: "White pill. Take with
/// food." Built without a BuildContext because the phone shows it.
String reminderBody(AppLocalizations l10n, Medicine medicine) {
  final parts = [
    ?pillDescription(l10n, medicine),
    if (medicine.instructions != null) medicine.instructions!,
  ];
  return parts.isEmpty ? l10n.reminderBodyDefault : parts.join('. ');
}

/// The pill: its picture if one was picked ([look]), otherwise a round
/// swatch of its colour with an outline. Decorative: what it shows is
/// always written next to it.
class PillDot extends StatelessWidget {
  const PillDot(this.colour, {super.key, this.look, this.size = 28});

  /// The pill [Medicine] shows: picture first, colour otherwise.
  factory PillDot.of(Medicine medicine, {Key? key, double size = 28}) =>
      PillDot(medicine.colour, key: key, look: medicine.look, size: size);

  final PillColour? colour;
  final PillLook? look;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (look != null) return ExcludeSemantics(child: PillPicture(look!, size));
    final fill = colour == null
        ? BabushkaColors.of(context).panelFill(BadgeTone.neutral)
        : AppTokens.pillColours[colour!.name]!;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(color: AppTokens.ink, width: 1.5),
        ),
        child: colour == null
            ? Icon(Icons.medication_rounded, size: size * 0.6)
            : null,
      ),
    );
  }
}

/// One pill picture on a soft grey disc, with the same soft shadow under
/// every pill. Not announced by screen
/// readers; callers write what it shows.
class PillPicture extends StatelessWidget {
  const PillPicture(this.look, this.size, {super.key});

  final PillLook look;
  final double size;

  @override
  Widget build(BuildContext context) {
    final inner = size * 0.84;
    final image = Image.asset(
      look.asset,
      width: inner,
      height: inner,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      // If the picture can't load, the words next to it still say it all.
      errorBuilder: (_, _, _) => SizedBox.square(dimension: inner),
    );
    // A soft grey disc behind every pill, so white pills stand out on white
    // cards as well as on the cream background.
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        color: BabushkaColors.of(context).panelFill(BadgeTone.neutral),
        shape: BoxShape.circle,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: Offset(size * 0.02, size * 0.05),
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: size * 0.03,
                sigmaY: size * 0.03,
              ),
              child: ColorFiltered(
                colorFilter: const ColorFilter.mode(
                  Color(0x59000000),
                  BlendMode.srcIn,
                ),
                child: image,
              ),
            ),
          ),
          image,
        ],
      ),
    );
  }
}

/// Icon + word, never colour alone ("✓ Taken at 8:05 AM", "⚠ Missed").
class StatusLabel extends StatelessWidget {
  const StatusLabel({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: color,
      fontWeight: FontWeight.w600,
    );
    return Row(
      children: [
        Icon(icon, color: color, size: AppTokens.iconSize),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

/// The status line for one dose.
StatusLabel doseStatus(BuildContext context, PlannedDose dose) {
  final l10n = AppLocalizations.of(context);
  final colors = BabushkaColors.of(context);
  final warn = colors.badgeIcons[BadgeTone.amber]!;
  return switch (dose.state) {
    DoseState.taken => StatusLabel(
      icon: Icons.check_circle_rounded,
      text: l10n.doseTakenAt(clockText(context, dose.log!.loggedAt)),
      color: colors.success,
    ),
    DoseState.upcoming => StatusLabel(
      icon: Icons.schedule_rounded,
      text: l10n.doseUpcoming,
      color: colors.muted,
    ),
    DoseState.due => StatusLabel(
      icon: Icons.notifications_active_rounded,
      text: l10n.doseLate,
      color: warn,
    ),
    DoseState.missed => StatusLabel(
      icon: Icons.warning_amber_rounded,
      text: l10n.doseMissed,
      color: warn,
    ),
  };
}
