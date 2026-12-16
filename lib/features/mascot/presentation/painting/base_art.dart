import 'package:flutter/painting.dart';

import 'mascot_brush.dart';
import 'mascot_palette.dart';

enum _Eyes { dot, happy, sparkle, cat }

void paintBase(Canvas canvas, String key, MascotPalette p) {
  var eyes = _Eyes.dot;
  var cheek = p.accent;

  // Ears and tufts sit behind the body.
  switch (key) {
    case 'base_midnight_neko':
      eyes = _Eyes.cat;
      cheek = const Color(0xFFF59E9E);
      _ears(canvas, p.primary, p.accent, tipY: 16);
    case 'base_frost_kit':
      eyes = _Eyes.sparkle;
      _ears(canvas, p.primary, p.accent, tipY: 9);
    case 'base_ember_spirit':
      sticker(
        canvas,
        Path()
          ..moveTo(32, 38)
          ..quadraticBezierTo(24, 22, 36, 14)
          ..quadraticBezierTo(36, 24, 44, 24)
          ..quadraticBezierTo(42, 12, 56, 6)
          ..quadraticBezierTo(52, 18, 62, 24)
          ..quadraticBezierTo(70, 22, 68, 14)
          ..quadraticBezierTo(80, 28, 68, 40)
          ..close(),
        p.accent,
      );
    case 'base_matcha':
      eyes = _Eyes.happy;
    default:
      break;
  }

  sticker(canvas, mascotBodyPath(), p.primary, 2.4);
  canvas.drawOval(
    const Rect.fromLTWH(30, 34, 14, 8),
    fillPaint(const Color(0x66FFFFFF)),
  );

  if (key == 'base_matcha') {
    for (final side in const [-1.0, 1.0]) {
      sticker(
        canvas,
        Path()
          ..moveTo(50, 27)
          ..quadraticBezierTo(50 + side * 4, 12, 50 + side * 17, 14)
          ..quadraticBezierTo(50 + side * 14, 26, 50, 27),
        p.accent,
        1.8,
      );
    }
  }

  for (final x in const [32.0, 68.0]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, 61), width: 9, height: 5.5),
      fillPaint(cheek.withValues(alpha: 0.8)),
    );
  }

  // Dark bodies need a light face.
  final line = p.primary.computeLuminance() < 0.2 ? kMascotPaper : kMascotInk;
  for (final x in const [39.0, 61.0]) {
    final at = Offset(x, 54);
    switch (eyes) {
      case _Eyes.dot:
        canvas
          ..drawOval(
            Rect.fromCenter(center: at, width: 7, height: 9),
            fillPaint(line),
          )
          ..drawCircle(at + const Offset(1, -2), 1.4, fillPaint(kMascotPaper));
      case _Eyes.happy:
        canvas.drawPath(
          Path()
            ..moveTo(x - 4.5, 56)
            ..quadraticBezierTo(x, 49, x + 4.5, 56),
          strokePaint(line, 2.4),
        );
      case _Eyes.sparkle:
        canvas
          ..drawCircle(at, 4.8, fillPaint(line))
          ..drawPath(
            starPath(at + const Offset(1, -1), 3.2, points: 4),
            fillPaint(kMascotPaper),
          );
      case _Eyes.cat:
        canvas
          ..drawOval(
            Rect.fromCenter(center: at, width: 9, height: 9),
            fillPaint(p.accent),
          )
          ..drawOval(
            Rect.fromCenter(center: at, width: 2.6, height: 7.5),
            fillPaint(kMascotInk),
          );
    }
  }

  canvas.drawPath(
    Path()
      ..moveTo(45.5, 62)
      ..quadraticBezierTo(47.8, 65.5, 50, 62)
      ..quadraticBezierTo(52.2, 65.5, 54.5, 62),
    strokePaint(line, 1.8),
  );

  if (key == 'base_midnight_neko') {
    final whisker = strokePaint(line.withValues(alpha: 0.7), 1);
    for (final side in const [-1.0, 1.0]) {
      for (final dy in const [-2.0, 3.0]) {
        canvas.drawLine(
          Offset(50 + side * 22, 62 + dy / 2),
          Offset(50 + side * 34, 62 + dy),
          whisker,
        );
      }
    }
  }
}

void _ears(Canvas canvas, Color fur, Color inner, {required double tipY}) {
  for (final side in const [-1.0, 1.0]) {
    sticker(
      canvas,
      polygon([
        Offset(50 + side * 28, 46),
        Offset(50 + side * 27, tipY),
        Offset(50 + side * 6, 29),
      ]),
      fur,
    );
    canvas.drawPath(
      polygon([
        Offset(50 + side * 22, 38),
        Offset(50 + side * 24.5, tipY + 8),
        Offset(50 + side * 13, 31),
      ]),
      fillPaint(inner),
    );
  }
}
