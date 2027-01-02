import 'package:flutter/rendering.dart';

import 'mascot_regions.dart';

/// The skin as it was drawn. Tones are laid over it by multiplying, which
/// keeps the blush, the shading and the ink.
const Color kDrawnSkin = Color(0xFFFEE4CF);

/// What to multiply the artwork by so that [kDrawnSkin] turns into [tone].
Color skinFilter(Color tone) => Color.from(
  alpha: 1,
  red: (tone.r / kDrawnSkin.r).clamp(0, 1),
  green: (tone.g / kDrawnSkin.g).clamp(0, 1),
  blue: (tone.b / kDrawnSkin.b).clamp(0, 1),
);

/// Parts of the mascot where skin shows.
enum SkinArea {
  /// Face in the hood, and legs.
  hooded,

  /// Neck and legs under a bare head.
  body,
  head,
  paw;

  Path get path => switch (this) {
    hooded => MascotRegion.hoodedSkin,
    body => MascotRegion.bodySkin,
    head => MascotRegion.bareHead,
    paw => MascotRegion.paw,
  };
}

class MascotSkinPainter extends CustomPainter {
  const MascotSkinPainter(this.tone, this.areas);

  final Color tone;
  final List<SkinArea> areas;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    final paint = Paint()
      ..color = skinFilter(tone)
      ..blendMode = BlendMode.multiply;
    for (final area in areas) {
      canvas.drawPath(area.path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MascotSkinPainter old) =>
      old.tone != tone || old.areas.join() != areas.join();
}
