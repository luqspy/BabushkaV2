import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Babushka's clay-style icons, plus Kuro's head for the AI friend.
///
/// The icons are original artwork drawn as SVG for this project
/// (assets/illustrations/): soft gradients, a highlight and a ground shadow
/// give a 3D "clay" look while staying sharp at any size. Concrete, familiar
/// objects (G9, G11). The AI friend uses Kuro, the mascot (Sprint 5.7; it
/// replaced Oyen), drawn as a picture rather than SVG.
enum Illustration {
  medicine('medicine'),
  learn('learn'),
  familyChat('family_chat'),
  aiFriend('mascot/avatar.webp'),
  scamCheck('scam_check');

  const Illustration(this.file);

  final String file;

  String get asset =>
      file.contains('/') ? 'assets/$file' : 'assets/illustrations/$file.svg';
}

/// Draws an [Illustration]. Decorative: the text beside it says what it is.
class ClayIcon extends StatelessWidget {
  const ClayIcon(this.illustration, {super.key, this.size = 64});

  final Illustration illustration;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: illustration.asset.endsWith('.svg')
          ? SvgPicture.asset(
              illustration.asset,
              width: size,
              height: size,
              fit: BoxFit.contain,
            )
          : Image.asset(
              illustration.asset,
              width: size,
              height: size,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
    );
  }
}
