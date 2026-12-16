import 'package:flutter/painting.dart';

import 'mascot_brush.dart';
import 'mascot_palette.dart';

/// Where clothes start, under the mouth.
const double _hem = 69;

void paintOutfit(Canvas canvas, String key, MascotPalette p) {
  if (key == 'outfit_vanguard_coat') _collarWings(canvas, p);

  // Cloth is the lower part of the body.
  final cloth = Path.combine(
    PathOperation.intersect,
    mascotBodyPath(),
    Path()
      ..moveTo(0, _hem - 3)
      ..quadraticBezierTo(50, _hem + 6, 100, _hem - 3)
      ..lineTo(100, 100)
      ..lineTo(0, 100)
      ..close(),
  );
  canvas
    ..save()
    ..clipPath(cloth)
    ..drawPath(cloth, fillPaint(p.primary));
  switch (key) {
    case 'outfit_recruit_tunic':
      canvas
        ..drawPath(
          polygon(const [Offset(41, 66), Offset(59, 66), Offset(50, 80)]),
          fillPaint(p.accent),
        )
        ..drawRect(const Rect.fromLTWH(0, 81, 100, 5), fillPaint(p.accent));
    case 'outfit_academy_blazer':
      canvas
        ..drawPath(
          polygon(const [Offset(38, 66), Offset(62, 66), Offset(50, 85)]),
          fillPaint(p.accent),
        )
        ..drawPath(
          polygon(const [
            Offset(47.5, 72),
            Offset(52.5, 72),
            Offset(54, 81),
            Offset(50, 85),
            Offset(46, 81),
          ]),
          fillPaint(const Color(0xFFDC2626)),
        );
      for (final y in const [83.0, 88.0]) {
        canvas.drawCircle(Offset(58, y), 1.4, fillPaint(p.accent));
      }
    case 'outfit_flame_haori':
      // Checks on the lower hem.
      for (var row = 0; row < 3; row++) {
        for (var col = 0; col < 12; col++) {
          if ((row + col).isEven) {
            canvas.drawRect(
              Rect.fromLTWH(14 + col * 6.0, 76 + row * 6.0, 6, 6),
              fillPaint(p.accent),
            );
          }
        }
      }
      // Open front with dark lapels.
      canvas.drawPath(
        polygon(const [Offset(38, 64), Offset(62, 64), Offset(50, 92)]),
        fillPaint(kMascotPaper),
      );
      for (final side in const [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(50 + side * 13, 66),
          Offset(50 + side * 1.5, 92),
          strokePaint(p.accent, 4),
        );
      }
    case 'outfit_star_idol':
      for (var x = 18.0; x < 86; x += 9) {
        canvas.drawCircle(Offset(x, 89), 6, fillPaint(kMascotPaper));
      }
      sticker(canvas, starPath(const Offset(50, 77), 7), p.accent, 1.4);
    case 'outfit_vanguard_coat':
      canvas.drawRect(
        const Rect.fromLTWH(46, 66, 8, 30),
        fillPaint(kMascotInk),
      );
      for (final x in const [45.0, 55.0]) {
        canvas.drawLine(Offset(x, 68), Offset(x, 92), strokePaint(p.accent, 2));
      }
      for (final x in const [38.0, 62.0]) {
        for (final y in const [76.0, 83.0]) {
          canvas.drawCircle(Offset(x, y), 1.8, fillPaint(p.accent));
        }
      }
    default:
      canvas.drawRect(const Rect.fromLTWH(0, 78, 100, 6), fillPaint(p.accent));
  }
  canvas
    ..restore()
    ..drawPath(cloth, strokePaint(kMascotInk, 2.2));
}

/// The tall collar and shoulder boards that stick out past the body.
void _collarWings(Canvas canvas, MascotPalette p) {
  for (final side in const [-1.0, 1.0]) {
    sticker(
      canvas,
      polygon([
        Offset(50 + side * 24, 74),
        Offset(50 + side * 39, 54),
        Offset(50 + side * 36, 78),
      ]),
      p.primary,
    );
    sticker(
      canvas,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(50 + side * 31, 75),
            width: 13,
            height: 6,
          ),
          const Radius.circular(3),
        ),
      ),
      p.accent,
      1.6,
    );
  }
}
