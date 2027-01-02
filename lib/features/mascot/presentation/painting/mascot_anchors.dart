import 'package:flutter/painting.dart';

/// Landmarks of `mascot_cutout.png`, measured on the artwork, in units of a
/// 100 x 100 canvas laid over the image box. Cosmetics are drawn from these, so
/// they scale with the avatar and need no per-size offsets.
abstract final class MascotAnchor {
  /// The vertical middle of the head and body.
  static const double midline = 47.3;

  /// Top of the hood, between the two controller ears.
  static const Offset crown = Offset(midline, 10);
  static const Offset forehead = Offset(midline, 19);
  static const Offset leftEye = Offset(38, 35);
  static const Offset rightEye = Offset(56.6, 34.6);
  static const Offset leftBrow = Offset(39, 23.7);
  static const Offset rightBrow = Offset(55, 23.3);
  static const Offset nose = Offset(midline, 37);
  static const Offset mouth = Offset(47.4, 41.8);
  static const Offset leftCheek = Offset(35.2, 41.9);
  static const Offset rightCheek = Offset(59.2, 41.4);

  /// The point of the hood's collar.
  static const Offset neck = Offset(47.6, 56);

  /// The raised, waving paw.
  static const Offset wavingPaw = Offset(81, 44);
}
