import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Kuro's poses (Sprint 5.7). Files are in `assets/mascot/`, with 2.0x and
/// 3.0x versions; see `design/mascot/README.md` for where they come from.
enum MascotPose {
  idle,
  wave,
  listening,
  thinking,
  happy,
  encourage,
  teaching,

  /// Head only, for small sizes (nav bar, next to AI replies).
  avatar;

  String get asset => 'assets/mascot/$name.webp';
}

/// Kuro, the black cat with gold glasses: the face of the AI friend and the
/// courses.
///
/// Decoration only: screen readers skip it, because the words beside it
/// always say what is happening (G10, G23). It never floats over content.
/// Changing [pose] cross-fades in 250 ms, or instantly when the phone asks
/// for less motion. There is no looping animation.
class Mascot extends StatelessWidget {
  const Mascot(
    this.pose, {
    super.key,
    this.size = pageSize,
    this.hideWhenCrowded = false,
  });

  /// Above a page title.
  static const double pageSize = 96;

  /// Beside a panel, e.g. a quiz answer.
  static const double inlineSize = 64;

  final MascotPose pose;
  final double size;

  /// Hide on narrow phones at the largest text, so the words get the room
  /// (G4). Used where the picture would push the task down the screen.
  final bool hideWhenCrowded;

  /// True on a phone narrower than 400dp with text at 1.4× or more.
  static bool crowded(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 400 &&
      MediaQuery.textScalerOf(context).scale(1) >= 1.4;

  @override
  Widget build(BuildContext context) {
    if (hideWhenCrowded && crowded(context)) return const SizedBox.shrink();
    final calm = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: AnimatedSwitcher(
          duration: calm ? Duration.zero : const Duration(milliseconds: 250),
          child: Image.asset(
            pose.asset,
            key: ValueKey(pose),
            width: size,
            height: size,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}

/// Kuro's head on a pale round badge, so the black fur stands out on any
/// surface. Used next to each AI reply.
class MascotAvatar extends StatelessWidget {
  const MascotAvatar({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = BabushkaColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.panelFill(BadgeTone.amber),
          shape: BoxShape.circle,
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          MascotPose.avatar.asset,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
