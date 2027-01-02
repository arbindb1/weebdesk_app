import 'package:flutter/painting.dart';

/// Landmarks of `mascot_cutout.png`, in units of a 100 x 100 canvas laid over
/// the image box. Cosmetics are drawn from these, so they scale with the avatar
/// and need no per-size offsets.
abstract final class MascotAnchor {
  /// Top of the hood, between the two controller ears.
  static const Offset crown = Offset(49, 13);
  static const Offset forehead = Offset(49, 21);
  static const Offset leftEye = Offset(38.8, 33.8);
  static const Offset rightEye = Offset(59, 33.8);
  static const Offset nose = Offset(49, 38);
  static const Offset leftCheek = Offset(35, 40.6);
  static const Offset rightCheek = Offset(63, 40.6);
  static const Offset neck = Offset(49, 50);

  /// The raised, waving paw.
  static const Offset wavingPaw = Offset(80, 44);

  /// The hoodie below the chin, arms excluded.
  static Path torso() => Path()
    ..moveTo(36, 50)
    ..quadraticBezierTo(49, 56, 62, 50)
    ..quadraticBezierTo(68, 55, 68, 66)
    ..lineTo(69.5, 82)
    ..quadraticBezierTo(49, 87, 28.5, 82)
    ..lineTo(30, 66)
    ..quadraticBezierTo(30, 55, 36, 50)
    ..close();
}
