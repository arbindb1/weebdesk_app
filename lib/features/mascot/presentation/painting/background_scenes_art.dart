import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'mascot_brush.dart';
import 'mascot_palette.dart';

const Rect _all = Rect.fromLTWH(0, 0, 100, 100);

/// Backgrounds that show a place. False for a key drawn elsewhere.
bool paintScene(Canvas canvas, String key, MascotPalette p) {
  void sky(List<Color> colors) => canvas.drawRect(
    _all,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(_all),
  );

  switch (key) {
    case 'bg_classroom_sunset':
      sky([p.primary, p.accent]);
      canvas.drawCircle(
        const Offset(26, 46),
        13,
        fillPaint(const Color(0xFFFFF7D6)),
      );
      final wood = fillPaint(const Color(0xFF8A5A3C));
      for (final x in const [0.0, 47.0, 94.0]) {
        canvas.drawRect(Rect.fromLTWH(x, 0, 6, 70), wood);
      }
      canvas
        ..drawRect(const Rect.fromLTWH(0, 34, 100, 3.4), wood)
        ..drawRect(const Rect.fromLTWH(0, 68, 100, 6), wood)
        ..drawRect(
          const Rect.fromLTWH(0, 74, 100, 26),
          fillPaint(const Color(0xFFD9A066)),
        );
      for (final y in const [82.0, 91.0]) {
        canvas.drawLine(
          Offset(0, y),
          Offset(100, y),
          strokePaint(wood.color, 0.8),
        );
      }
    case 'bg_torii_dusk':
      sky([p.accent, const Color(0xFFFB923C)]);
      canvas.drawCircle(
        const Offset(50, 54),
        24,
        fillPaint(const Color(0xFFFFE8B0)),
      );
      final red = p.primary;
      sticker(
        canvas,
        Path()
          ..moveTo(4, 14)
          ..quadraticBezierTo(50, 24, 96, 14)
          ..lineTo(94, 23)
          ..quadraticBezierTo(50, 31, 6, 23)
          ..close(),
        red,
        1.4,
      );
      for (final x in const [14.0, 78.0]) {
        sticker(
          canvas,
          polygon([
            Offset(x, 25),
            Offset(x + 8, 25),
            Offset(x + 9, 100),
            Offset(x - 1, 100),
          ]),
          red,
          1.4,
        );
      }
      sticker(
        canvas,
        roundedBox(const Rect.fromLTRB(9, 37, 91, 43), 1),
        red,
        1.4,
      );
    case 'bg_summer_sky':
      sky([p.primary, kMascotPaper]);
      for (final (x, y, s) in const [
        (18.0, 24.0, 1.0),
        (82.0, 36.0, 1.2),
        (30.0, 84.0, 1.5),
        (76.0, 88.0, 1.3),
      ]) {
        for (final (dx, dy, r) in const [
          (-9.0, 2.0, 6.0),
          (0.0, -3.0, 9.0),
          (9.0, 2.0, 7.0),
        ]) {
          canvas.drawCircle(
            Offset(x + dx * s, y + dy * s),
            r * s,
            fillPaint(kMascotPaper),
          );
        }
      }
      canvas.drawPath(
        Path()
          ..moveTo(0, 62)
          ..quadraticBezierTo(50, 44, 100, 12),
        strokePaint(p.accent.withValues(alpha: 0.7), 1.6),
      );
    case 'bg_lantern_festival':
      sky([p.primary, Color.lerp(p.primary, p.accent, 0.4)!]);
      for (final (y, sag) in const [(8.0, 10.0), (30.0, 9.0)]) {
        canvas.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(50, y + sag * 2, 100, y),
          strokePaint(kMascotInk, 1),
        );
        for (var i = 0; i < 5; i++) {
          final t = (i + 0.5) / 5;
          final at = Offset(t * 100, y + sag * 4 * t * (1 - t) + 6);
          canvas.drawCircle(at, 8, fillPaint(p.accent.withValues(alpha: 0.3)));
          sticker(
            canvas,
            Path()
              ..addOval(Rect.fromCenter(center: at, width: 9, height: 10.5)),
            i.isEven ? p.accent : const Color(0xFFEF4444),
            1,
          );
        }
      }
    case 'bg_manga_burst':
      canvas.drawRect(_all, fillPaint(p.primary));
      for (var i = 0; i < 36; i++) {
        final a = i * math.pi / 18;
        canvas.drawPath(
          polygon([
            kMascotCenter + Offset.fromDirection(a, 26 + (i * 5 % 4) * 3),
            kMascotCenter + Offset.fromDirection(a - 0.045, 75),
            kMascotCenter + Offset.fromDirection(a + 0.045, 75),
          ]),
          fillPaint(p.accent),
        );
      }
    case 'bg_moonlit_bamboo':
      sky([p.primary, Color.lerp(p.primary, p.accent, 0.5)!]);
      canvas.drawCircle(
        const Offset(70, 26),
        16,
        fillPaint(const Color(0xFFFEF9C3)),
      );
      for (final x in const [6.0, 20.0, 82.0, 94.0]) {
        canvas.drawLine(Offset(x, 0), Offset(x, 100), strokePaint(p.accent, 5));
        for (var y = 12.0 + x % 9; y < 100; y += 22) {
          canvas.drawLine(
            Offset(x - 3, y),
            Offset(x + 3, y),
            strokePaint(p.primary, 1.4),
          );
        }
      }
    default:
      return false;
  }
  return true;
}
