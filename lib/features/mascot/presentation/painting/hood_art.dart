import 'package:flutter/painting.dart';

import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';

const double _x = MascotAnchor.midline;

/// What the mascot has on its head. Hats, hair, masks and cloth all ask this.
enum HoodStyle {
  /// The artwork's own hood, with the game controllers for ears.
  controllers,

  /// The same hood without the controllers; other ears may be added.
  plain,

  /// No hood at all: a bare head with full hair.
  off;

  factory HoodStyle.of(String? key) => switch (key) {
    null => controllers,
    'hood_off' => off,
    _ => plain,
  };

  /// The skin that a mask or a band may cover.
  Path get opening => this == off ? MascotRegion.head : MascotRegion.face;

  /// How far a headband reaches: over the hair when there is no hood.
  Path get band => this == off ? MascotRegion.headAndHair : MascotRegion.face;

  /// The cloth of the hood, if there is one.
  Path? get cloth => switch (this) {
    controllers => MascotRegion.hood,
    plain => MascotRegion.hoodPlain,
    off => null,
  };
}

/// Ears and the like on a plain hood, in the colour of its cloth.
void paintHood(
  Canvas canvas,
  String key,
  MascotPalette p, {
  bool behind = false,
}) {
  if (behind) {
    return key == 'hood_off' ? _loweredHood(canvas, p) : _ears(canvas, key, p);
  }
  if (key != 'hood_frog') return;
  for (final side in const [-1.0, 1.0]) {
    final at = Offset(_x + side * 12, 6.4);
    sticker(canvas, circlePath(at, 6.2), p.primary, 1.4);
    sticker(canvas, circlePath(at, 4.1), kMascotPaper, 0.9);
    canvas
      ..drawCircle(at + const Offset(0, 0.6), 2.4, fillPaint(kMascotInk))
      ..drawCircle(at + const Offset(-0.9, -0.6), 0.8, fillPaint(kMascotPaper));
  }
}

/// The hood lying on the shoulders.
void _loweredHood(Canvas canvas, MascotPalette p) {
  final fold = Path()
    ..moveTo(26, 54)
    ..quadraticBezierTo(23, 43, 33, 41)
    ..quadraticBezierTo(_x, 46, 61.6, 41)
    ..quadraticBezierTo(71.6, 43, 68.6, 54)
    ..close();
  outlined(canvas, fold, p.primary);
  canvas.drawPath(
    Path()
      ..moveTo(29, 47)
      ..quadraticBezierTo(_x, 54, 65.6, 47),
    strokePaint(p.accent, 1.2),
  );
}

void _ears(Canvas canvas, String key, MascotPalette p) {
  final color = p.primary;
  for (final side in const [-1.0, 1.0]) {
    canvas
      ..save()
      ..translate(_x + side * 17.5, 11)
      ..scale(side, 1);
    switch (key) {
      case 'hood_bear':
        outlined(canvas, circlePath(const Offset(1, -1), 7.6), color);
        canvas.drawCircle(const Offset(1, -1), 4.4, fillPaint(p.accent));
      case 'hood_cat' || 'hood_fox':
        final tall = key == 'hood_fox' ? 1.25 : 1.0;
        Path ear(double s) => Path()
          ..moveTo(-9 * s, 1)
          ..quadraticBezierTo(-4 * s, -9 * s * tall, 7 * s, -13 * s * tall)
          ..quadraticBezierTo(12 * s, -2 * s, 10 * s, 12 * s)
          ..close();
        outlined(canvas, ear(1), color);
        if (key == 'hood_fox') {
          clipped(
            canvas,
            ear(1),
            () => canvas.drawRect(
              const Rect.fromLTRB(-10, -20, 14, -9.5),
              fillPaint(kMascotInk),
            ),
          );
        }
        canvas
          ..translate(2, 0.5)
          ..drawPath(ear(0.55), fillPaint(p.accent));
      case 'hood_bunny':
        Path ear(double w, double top) => Path()
          ..moveTo(-7 - w, 2)
          ..cubicTo(-8 - w, top * 0.5, -6 - w, top, -3, top)
          ..cubicTo(w, top, 1 + w, top * 0.4, -1 + w, 4)
          ..close();
        canvas.rotate(0.28);
        outlined(canvas, ear(2.4, -17), color);
        canvas.drawPath(ear(-0.6, -13), fillPaint(p.accent));
    }
    canvas.restore();
  }
}
