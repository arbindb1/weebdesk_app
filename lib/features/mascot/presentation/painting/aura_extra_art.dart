import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'mascot_brush.dart';
import 'mascot_palette.dart';

/// Newer auras. False for a key drawn elsewhere.
bool paintExtraAura(
  Canvas canvas,
  String key,
  MascotPalette p, {
  required bool behind,
}) {
  void glow(double alpha) => canvas.drawCircle(
    const Offset(48, 50),
    44,
    fillPaint(p.primary.withValues(alpha: alpha)),
  );
  // Around the body, clear of the face and paw.
  const spots = [
    (9.0, 26.0, 1.0),
    (91.0, 18.0, 0.8),
    (91.0, 70.0, 1.1),
    (8.0, 58.0, 0.7),
    (11.0, 88.0, 0.8),
    (84.0, 88.0, 0.7),
  ];

  switch (key) {
    case 'aura_speed_lines':
      if (!behind) return true;
      canvas.clipRect(const Rect.fromLTWH(-3, -3, 106, 106));
      for (var i = 0; i < 40; i++) {
        final a = i * math.pi / 20;
        final inner = 38.0 + (i * 7 % 5) * 2;
        canvas.drawPath(
          polygon([
            const Offset(48, 50) + Offset.fromDirection(a, inner),
            const Offset(48, 50) + Offset.fromDirection(a - 0.03, 62),
            const Offset(48, 50) + Offset.fromDirection(a + 0.03, 62),
          ]),
          fillPaint(i.isEven ? p.primary : p.accent),
        );
      }
    case 'aura_snowfall':
      if (behind) {
        glow(0.22);
        return true;
      }
      for (final (x, y, s) in spots) {
        for (var i = 0; i < 3; i++) {
          final d = Offset.fromDirection(i * math.pi / 3, 4.6 * s);
          canvas
            ..drawLine(
              Offset(x, y) - d,
              Offset(x, y) + d,
              strokePaint(p.accent, 2.4),
            )
            ..drawLine(
              Offset(x, y) - d,
              Offset(x, y) + d,
              strokePaint(p.primary, 1.1),
            );
        }
      }
    case 'aura_heartbeat':
      if (behind) {
        glow(0.2);
        return true;
      }
      for (final (i, (x, y, s)) in spots.indexed) {
        final r = 4.2 * s;
        sticker(
          canvas,
          Path()
            ..moveTo(x, y + r)
            ..cubicTo(
              x - r * 2,
              y - r * 0.2,
              x - r,
              y - r * 1.5,
              x,
              y - r * 0.4,
            )
            ..cubicTo(x + r, y - r * 1.5, x + r * 2, y - r * 0.2, x, y + r)
            ..close(),
          i.isEven ? p.primary : p.accent,
          1.1,
        );
      }
    case 'aura_fireflies':
      if (behind) return true;
      for (final (x, y, s) in [
        ...spots,
        (18.0, 12.0, 0.5),
        (94.0, 44.0, 0.5),
        (5.0, 42.0, 0.5),
      ]) {
        canvas
          ..drawCircle(
            Offset(x, y),
            5.4 * s,
            fillPaint(p.primary.withValues(alpha: 0.35)),
          )
          ..drawCircle(Offset(x, y), 2.4 * s, fillPaint(p.accent));
      }
    case 'aura_dragon_fire':
      if (!behind) return true;
      for (final (scale, color) in [(1.0, p.primary), (0.66, p.accent)]) {
        for (var i = 0; i < 9; i++) {
          final x = 48.0 + (i - 4) * 10.4;
          final tall = 30 - (i - 4).abs() * 1.5 + (i.isOdd ? 8 : 0);
          canvas.drawPath(
            Path()
              ..moveTo(x - 8 * scale, 96)
              ..quadraticBezierTo(x - 9 * scale, 78, x, 90 - tall * 1.9 * scale)
              ..quadraticBezierTo(x + 9 * scale, 78, x + 8 * scale, 96)
              ..close(),
            fillPaint(color.withValues(alpha: 0.85)),
          );
        }
      }
    default:
      return false;
  }
  return true;
}
