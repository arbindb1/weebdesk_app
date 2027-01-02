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
    case 'aura_fox_cloak':
      if (!behind) return true;
      // A bubbling cloak with ears and a fan of tails.
      for (final (grow, color) in [
        (0.0, p.primary.withValues(alpha: 0.55)),
        (-4.0, p.accent.withValues(alpha: 0.5)),
      ]) {
        final cloak = Path()
          ..addOval(
            Rect.fromCircle(center: const Offset(47, 34), radius: 31 + grow),
          )
          ..addOval(Rect.fromLTRB(12 - grow, 42, 84 + grow, 98));
        for (final side in const [-1.0, 1.0]) {
          cloak
            ..moveTo(47 + side * 8, 8 - grow)
            ..quadraticBezierTo(
              47 + side * 20,
              2 - grow,
              47 + side * 27,
              -5 - grow,
            )
            ..quadraticBezierTo(47 + side * 33, 8, 47 + side * 28, 24)
            ..close();
          for (final (tipX, tipY) in const [(47.0, 50.0), (49.0, 70.0)]) {
            cloak
              ..moveTo(47 + side * 20, 88)
              ..quadraticBezierTo(
                47 + side * 36,
                tipY + 22,
                47 + side * (tipX + grow),
                tipY,
              )
              ..quadraticBezierTo(
                47 + side * (tipX + 1 + grow),
                tipY + 24,
                47 + side * 20,
                96,
              )
              ..close();
          }
        }
        canvas.drawPath(cloak, fillPaint(color));
      }
    case 'aura_black_flash':
      if (behind) {
        glow(0.18);
        return true;
      }
      for (final (x, y, s) in spots) {
        final lean = x < 50 ? 1.0 : -1.0;
        Offset at(double dx, double dy) =>
            Offset(x + dx * s * lean, y + dy * s);
        final bolt = Path()
          ..addPolygon([
            at(-5, -11),
            at(1, -4),
            at(-2, -2),
            at(5, 4),
            at(1, 5),
            at(6, 12),
            at(-3, 6),
            at(0, 4),
            at(-6, -1),
            at(-3, -3),
          ], true);
        canvas
          ..drawPath(bolt, strokePaint(p.primary, 2.6))
          ..drawPath(bolt, fillPaint(p.accent));
      }
    default:
      return false;
  }
  return true;
}
