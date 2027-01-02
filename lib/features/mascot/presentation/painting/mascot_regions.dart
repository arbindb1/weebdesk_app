import 'package:flutter/painting.dart';

import 'mascot_outlines.dart';

/// A piece of the garment that moves on its own when the arms are posed.
enum ClothPart {
  armless,
  sleeveLow,
  sleeveHigh;

  /// The sleeve to cut out. Null for the rest, which is drawn without any.
  Path? get path => switch (this) {
    armless => null,
    sleeveLow => MascotRegion.sleeveLow,
    sleeveHigh => MascotRegion.sleeveHigh,
  };
}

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

  static final Path sleeveLow = _path(kSleeveLeftOutline);
  static final Path sleeveHigh = _path(kSleeveRightOutline);

  /// A corner of the hood that the raised sleeve hides in the artwork.
  static final Path hoodCorner = _path(kHoodCornerOutline);

  static final Path paw = _path(kPawOutline);
  static final Path bareHead = _path(kBareHeadOutline);
  static final Path _legs = _path(kLegsOutline);
  static final Path hoodedSkin = Path()
    ..addPath(face, Offset.zero)
    ..addPath(_legs, Offset.zero);
  static final Path bodySkin = Path.combine(
    PathOperation.difference,
    Path()
      ..addRect(const Rect.fromLTRB(42.6, 46, 52.7, 58.9))
      ..addPath(_legs, Offset.zero),
    torso,
  );

  /// Where the shading of a hooded garment goes without its sleeves. The
  /// redrawn corner has none.
  static Path armlessShade(Path hood) => Path.combine(
    PathOperation.difference,
    Path.combine(
      PathOperation.union,
      torso,
      Path.combine(PathOperation.union, hood, face),
    ),
    hoodCorner,
  );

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
  static final Path outsidePaw = _outside(paw);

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
