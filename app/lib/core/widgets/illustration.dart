import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Babushka's clay-style icons and Oyen, the kampung-cat mascot.
///
/// Original artwork drawn as SVG for this project (assets/illustrations/):
/// soft gradients, a highlight and a ground shadow give a 3D "clay" look
/// while staying sharp at any size. Concrete, familiar objects (G9, G11).
enum Illustration {
  medicine('medicine'),
  learn('learn'),
  familyChat('family_chat'),
  aiFriend('oyen_head'),
  scamCheck('scam_check'),
  oyen('oyen');

  const Illustration(this.file);

  final String file;

  String get asset => 'assets/illustrations/$file.svg';
}

/// Draws an [Illustration]. Decorative: the text beside it says what it is.
class ClayIcon extends StatelessWidget {
  const ClayIcon(this.illustration, {super.key, this.size = 64});

  final Illustration illustration;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.asset(
        illustration.asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}
