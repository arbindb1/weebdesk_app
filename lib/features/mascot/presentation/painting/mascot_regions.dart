import 'package:flutter/painting.dart';

import 'mascot_outlines.dart';

/// Real parts of the mascot artwork as paths on the 100 x 100 art canvas.
/// Clothes, hair and held items are clipped to these, so they follow the
/// drawing instead of floating over it.
abstract final class MascotRegion {
  static final Path hood = _path(kHoodOutline);
  static final Path hoodPlain = _path(kHoodPlainOutline);
  static final Path torso = _path(kTorsoOutline);
  static final Path sleeves = _path([
    ...kSleeveLeftOutline,
    ...kSleeveRightOutline,
  ]);

  /// The garment without any hood.
  static final Path bodyCloth = Path()
    ..addPath(torso, Offset.zero)
    ..addPath(sleeves, Offset.zero);

  /// The bare head of `mascot_head_bare.png`, and the same with its hair.
  static final Path head = _egg(20.1);
  static final Path headAndHair = _egg(24);

  static Path _egg(double w) => Path()
    ..moveTo(47.5 - w, 31)
    ..cubicTo(47.5 - w, 1, 47.5 + w, 1, 47.5 + w, 31)
    ..cubicTo(47.5 + w, 56, 47.5 - w, 56, 47.5 - w, 31)
    ..close();

  /// The opening of the hood.
  static final Path face = _path(kFaceOutline);

  static final Path _pads = _path([...kPadLeftOutline, ...kPadRightOutline]);

  /// Everywhere but the controller ears: hats tuck in behind them.
  static final Path outsidePads = _outside(_pads);

  /// Everywhere but the waving paw: what it holds goes behind the fingers.
  static final Path outsidePaw = _outside(_path(kPawOutline));

  static Path _outside(Path hole) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(const Rect.fromLTRB(-50, -50, 150, 150))
    ..addPath(hole, Offset.zero);

  /// Smooths each traced loop by curving through the edge midpoints.
  static Path _path(List<List<double>> loops) {
    final path = Path()..fillType = PathFillType.evenOdd;
    for (final xy in loops) {
      final n = xy.length ~/ 2;
      Offset at(int i) => Offset(xy[i % n * 2], xy[i % n * 2 + 1]);
      Offset mid(int i) => (at(i) + at(i + 1)) / 2;
      path.moveTo(mid(0).dx, mid(0).dy);
      for (var i = 1; i <= n; i++) {
        path.quadraticBezierTo(at(i).dx, at(i).dy, mid(i).dx, mid(i).dy);
      }
      path.close();
    }
    return path;
  }
}

/// Runs [draw] clipped to [region].
void clipped(Canvas canvas, Path region, void Function() draw) {
  canvas
    ..save()
    ..clipPath(region);
  draw();
  canvas.restore();
}
