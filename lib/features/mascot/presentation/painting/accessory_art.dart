import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'mascot_brush.dart';
import 'mascot_palette.dart';

void paintAccessory(Canvas canvas, String key, MascotPalette p) {
  switch (key) {
    case 'acc_bento_box':
      sticker(canvas, _box(const Rect.fromLTWH(61, 66, 26, 17), 4), p.primary);
      sticker(
        canvas,
        _box(const Rect.fromLTWH(59, 62, 30, 7), 3),
        p.accent,
        1.6,
      );
      canvas.drawLine(
        const Offset(74, 69),
        const Offset(74, 83),
        strokePaint(p.accent, 3),
      );
    case 'acc_paper_fan':
      canvas.drawLine(
        const Offset(76, 66),
        const Offset(72, 84),
        strokePaint(kMascotInk, 4),
      );
      sticker(canvas, circlePath(const Offset(78, 57), 13), p.primary);
      for (var i = 0; i < 8; i++) {
        canvas.drawLine(
          const Offset(77, 62),
          const Offset(78, 57) + Offset.fromDirection(i * math.pi / 4, 11),
          strokePaint(p.accent, 1.2),
        );
      }
      canvas.drawCircle(const Offset(78, 56), 3.5, fillPaint(p.accent));
    case 'acc_glow_sticks':
      for (final (from, to, color) in [
        (const Offset(70, 82), const Offset(87, 50), p.primary),
        (const Offset(82, 80), const Offset(68, 52), p.accent),
      ]) {
        canvas
          ..drawLine(from, to, strokePaint(color.withValues(alpha: 0.4), 9))
          ..drawLine(from, to, strokePaint(color, 4.5))
          ..drawLine(from, to, strokePaint(kMascotPaper, 1.4));
      }
    case 'acc_familiar_orb':
      const at = Offset(79, 33);
      canvas
        ..drawCircle(at, 14, fillPaint(p.primary.withValues(alpha: 0.3)))
        ..drawOval(
          Rect.fromCenter(center: at, width: 29, height: 10),
          strokePaint(p.accent, 1.6),
        );
      sticker(canvas, circlePath(at, 8), p.primary, 1.6);
      canvas
        ..drawCircle(
          at + const Offset(-2.5, -2.5),
          2.4,
          fillPaint(kMascotPaper),
        )
        ..drawPath(
          starPath(const Offset(68, 20), 3.5, points: 4),
          fillPaint(p.primary),
        );
    case 'acc_spirit_blade':
      canvas
        ..save()
        ..translate(75, 60)
        ..rotate(0.5);
      canvas.drawLine(
        const Offset(0, -32),
        const Offset(0, 8),
        strokePaint(p.accent.withValues(alpha: 0.4), 11),
      );
      sticker(
        canvas,
        polygon(const [
          Offset(0, -36),
          Offset(3.5, -28),
          Offset(3.5, 8),
          Offset(-3.5, 8),
          Offset(-3.5, -28),
        ]),
        p.primary,
        1.6,
      );
      sticker(
        canvas,
        _box(const Rect.fromLTWH(-9, 8, 18, 5), 2),
        p.accent,
        1.6,
      );
      sticker(
        canvas,
        _box(const Rect.fromLTWH(-2.8, 13, 5.6, 12), 2),
        p.accent,
      );
      canvas.restore();
    default:
      // Aura sparks.
      for (final (x, y, r) in const [
        (82.0, 36.0, 7.0),
        (17.0, 44.0, 5.0),
        (83.0, 66.0, 4.0),
      ]) {
        sticker(canvas, starPath(Offset(x, y), r, points: 4), p.primary, 1.2);
      }
  }
}

Path _box(Rect rect, double radius) =>
    Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
