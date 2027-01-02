import 'package:flutter/material.dart';

import '../painting/gesture_art.dart';
import '../painting/skin_art.dart';

const String kMascotArmLowAsset = 'assets/mascot/mascot_arm_low.png';
const String kMascotArmHighAsset = 'assets/mascot/mascot_arm_high.png';
const String kMascotPawAsset = 'assets/mascot/mascot_paw.png';

/// One posed arm: paw, sleeve and the sleeve's cloth, moved as one piece.
class MascotArm extends StatelessWidget {
  const MascotArm({
    super.key,
    required this.arm,
    required this.left,
    required this.size,
    required this.skin,
    required this.art,
    this.cloth = const [],
  });

  final ArmPose arm;
  final bool left;

  /// Side of the square the mascot is drawn in.
  final double size;
  final Color? skin;

  /// Draws a sheet of the artwork in the colours of the mascot's base.
  final Widget Function(String asset) art;

  /// The worn outfit, already cut to this sleeve.
  final List<Widget> cloth;

  /// Art units to pixels, for a matrix without perspective.
  Matrix4 _scaled(Matrix4 m) {
    final k = size / 100;
    return m.clone()
      ..setTranslationRaw(m.storage[12] * k, m.storage[13] * k, 0);
  }

  @override
  Widget build(BuildContext context) => Transform(
    transform: _scaled(arm.matrix(left: left)),
    child: Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        if (arm.hand == HandPose.open)
          Transform(
            transform: _scaled(arm.paw),
            child: Stack(
              fit: StackFit.expand,
              children: [
                art(kMascotPawAsset),
                if (skin case final tone?)
                  CustomPaint(
                    painter: MascotSkinPainter(tone, const [SkinArea.paw]),
                  ),
              ],
            ),
          )
        else
          CustomPaint(painter: _HandPainter(arm, skin ?? kDrawnSkin)),
        art(arm.art == ArmArt.low ? kMascotArmLowAsset : kMascotArmHighAsset),
        ...cloth,
      ],
    ),
  );
}

class _HandPainter extends CustomPainter {
  const _HandPainter(this.arm, this.skin);

  final ArmPose arm;
  final Color skin;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    paintHand(canvas, arm, skin);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HandPainter old) => old.arm != arm || old.skin != skin;
}

/// What a gesture adds under ([halo]) or over the mascot.
class MascotPosePainter extends CustomPainter {
  const MascotPosePainter(this.pose, {this.halo = false});

  final MascotPose pose;
  final bool halo;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    halo ? paintArmHalo(canvas, pose) : paintHeldHeart(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(MascotPosePainter old) =>
      old.pose != pose || old.halo != halo;
}
