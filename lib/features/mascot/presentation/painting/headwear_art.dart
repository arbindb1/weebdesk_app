import 'package:flutter/painting.dart';

import 'mascot_brush.dart';
import 'mascot_palette.dart';

void paintHeadwear(Canvas canvas, String key, MascotPalette p) {
  switch (key) {
    case 'head_ribbon_band':
      for (final tip in const [Offset(90, 30), Offset(87, 50)]) {
        sticker(
          canvas,
          polygon([const Offset(74, 40), tip, tip + const Offset(-4, 9)]),
          p.primary,
          1.6,
        );
      }
      sticker(
        canvas,
        Path()
          ..moveTo(25, 40)
          ..quadraticBezierTo(50, 30, 75, 40)
          ..lineTo(77, 47)
          ..quadraticBezierTo(50, 37, 23, 47)
          ..close(),
        p.primary,
      );
      canvas.drawCircle(const Offset(50, 39), 2.6, fillPaint(p.accent));
    case 'head_straw_wanderer':
      sticker(
        canvas,
        Path()
          ..moveTo(12, 42)
          ..quadraticBezierTo(36, 30, 50, 12)
          ..quadraticBezierTo(64, 30, 88, 42)
          ..quadraticBezierTo(50, 50, 12, 42)
          ..close(),
        p.primary,
      );
      canvas.drawPath(
        Path()
          ..moveTo(29, 34)
          ..quadraticBezierTo(50, 40, 71, 34),
        strokePaint(p.accent, 3.5),
      );
    case 'head_kitsune_mask':
      _kitsune(canvas, p);
    case 'head_mage_hat':
      // Lowered so the frame does not clip the tip.
      canvas
        ..save()
        ..translate(0, 3);
      sticker(
        canvas,
        Path()
          ..moveTo(29, 35)
          ..quadraticBezierTo(42, 24, 48, 6)
          ..quadraticBezierTo(62, 6, 74, 17)
          ..quadraticBezierTo(62, 15, 60, 19)
          ..quadraticBezierTo(66, 27, 71, 35)
          ..close(),
        p.primary,
      );
      sticker(
        canvas,
        Path()..addOval(const Rect.fromLTWH(17, 31, 66, 11)),
        p.primary,
      );
      canvas
        ..drawLine(
          const Offset(31, 32),
          const Offset(69, 32),
          strokePaint(p.accent, 3),
        )
        ..drawPath(starPath(const Offset(52, 21), 5), fillPaint(p.accent));
      canvas.restore();
    case 'head_sovereign_crown':
      sticker(
        canvas,
        polygon(const [
          Offset(31, 34),
          Offset(28, 11),
          Offset(40, 22),
          Offset(50, 6),
          Offset(60, 22),
          Offset(72, 11),
          Offset(69, 34),
        ]),
        p.primary,
      );
      for (final (at, r) in const [
        (Offset(50, 27), 3.4),
        (Offset(39, 29), 2.2),
        (Offset(61, 29), 2.2),
      ]) {
        sticker(canvas, circlePath(at, r), p.accent, 1);
      }
    default:
      // A hair tuft.
      sticker(
        canvas,
        Path()
          ..moveTo(40, 30)
          ..quadraticBezierTo(42, 16, 54, 12)
          ..quadraticBezierTo(50, 20, 62, 16)
          ..quadraticBezierTo(60, 26, 58, 30)
          ..close(),
        p.primary,
      );
  }
}

/// Festival mask, worn tilted on the side of the head.
void _kitsune(Canvas canvas, MascotPalette p) {
  canvas
    ..save()
    ..translate(70, 34)
    ..rotate(0.45);
  sticker(
    canvas,
    Path()
      ..moveTo(-13, -16)
      ..lineTo(-4, -9)
      ..lineTo(4, -9)
      ..lineTo(13, -16)
      ..lineTo(13, 0)
      ..quadraticBezierTo(8, 10, 0, 15)
      ..quadraticBezierTo(-8, 10, -13, 0)
      ..close(),
    p.primary,
    1.8,
  );
  final red = fillPaint(p.accent);
  for (final side in const [-1.0, 1.0]) {
    canvas
      ..drawPath(
        polygon([
          Offset(side * 11, -12),
          Offset(side * 6, -8),
          Offset(side * 11, -5),
        ]),
        red,
      )
      ..drawLine(
        Offset(side * 3, 0),
        Offset(side * 9, -2.5),
        strokePaint(kMascotInk, 2),
      );
  }
  canvas
    ..drawCircle(const Offset(0, -5), 2, red)
    ..drawCircle(const Offset(0, 8), 1.6, fillPaint(kMascotInk))
    ..restore();
}
