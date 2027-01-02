import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'aura_extra_art.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';

/// Auras stay mostly behind the mascot; only small motes drift in front.
void paintAura(
  Canvas canvas,
  String key,
  MascotPalette p, {
  bool behind = false,
}) {
  if (paintExtraAura(canvas, key, p, behind: behind)) return;
  switch (key) {
    case 'aura_spirit_flames':
      if (behind) return;
      for (final (x, y, r) in const [
        (10.0, 30.0, 7.0),
        (90.0, 62.0, 7.0),
        (12.0, 66.0, 4.5),
        (89.0, 18.0, 4.5),
      ]) {
        final at = Offset(x, y);
        canvas.drawCircle(
          at,
          r * 1.4,
          fillPaint(p.primary.withValues(alpha: 0.3)),
        );
        sticker(canvas, flamePath(at, r), p.primary, 1.2);
        canvas.drawPath(
          flamePath(at + Offset(0, r * 0.35), r * 0.5),
          fillPaint(p.accent),
        );
      }
    case 'aura_sakura_drift':
      if (behind) {
        canvas.drawCircle(
          const Offset(49, 50),
          44,
          fillPaint(p.primary.withValues(alpha: 0.22)),
        );
        return;
      }
      for (final (x, y, r, a) in const [
        (9.0, 24.0, 5.0, 0.5),
        (91.0, 16.0, 4.0, 2.0),
        (90.0, 58.0, 5.0, 1.0),
        (8.0, 56.0, 3.5, 2.6),
        (16.0, 86.0, 4.5, 1.4),
        (82.0, 86.0, 3.5, 0.2),
      ]) {
        canvas
          ..save()
          ..translate(x, y)
          ..rotate(a);
        sticker(
          canvas,
          Path()
            ..moveTo(0, -r)
            ..quadraticBezierTo(r, -r * 0.4, 0, r)
            ..quadraticBezierTo(-r, -r * 0.4, 0, -r)
            ..close(),
          p.primary,
          0.9,
        );
        canvas
          ..drawCircle(Offset(0, r * 0.3), r * 0.18, fillPaint(p.accent))
          ..restore();
      }
    case 'aura_golden_power':
      if (!behind) {
        for (final at in const [Offset(12, 26), Offset(88, 68)]) {
          sticker(canvas, starPath(at, 4, points: 4), p.accent, 0.9);
        }
        return;
      }
      for (final (scale, color) in [
        (1.0, p.primary.withValues(alpha: 0.75)),
        (0.82, p.accent.withValues(alpha: 0.85)),
      ]) {
        canvas.drawPath(
          polygon([
            for (var i = 0; i < 22; i++)
              const Offset(49, 56) +
                  Offset.fromDirection(
                        -math.pi / 2 + i * math.pi / 11,
                        i.isEven ? 49 : 35,
                      ) *
                      scale,
          ]),
          fillPaint(color),
        );
      }
    case 'aura_lightning':
      if (behind) {
        canvas.drawCircle(
          const Offset(49, 50),
          40,
          fillPaint(p.primary.withValues(alpha: 0.2)),
        );
        return;
      }
      for (final (x, y, s) in const [
        (10.0, 28.0, 1.0),
        (89.0, 62.0, 1.1),
        (13.0, 66.0, 0.7),
        (88.0, 14.0, 0.7),
      ]) {
        sticker(
          canvas,
          polygon([
            for (final o in const [
              Offset(2, -10),
              Offset(-5, 2),
              Offset(-1, 1),
              Offset(-3, 10),
              Offset(5, -3),
              Offset(1, -2),
              Offset(5, -10),
            ])
              Offset(x, y) + o * s,
          ]),
          p.primary,
          1,
        );
      }
    case 'aura_shadow_mist':
      if (behind) {
        for (final (x, y, r) in const [
          (20.0, 82.0, 17.0),
          (78.0, 84.0, 17.0),
          (49.0, 90.0, 14.0),
          (14.0, 60.0, 11.0),
          (86.0, 58.0, 11.0),
          (18.0, 38.0, 7.0),
          (83.0, 30.0, 7.0),
        ]) {
          canvas
            ..drawCircle(
              Offset(x, y),
              r,
              fillPaint(p.primary.withValues(alpha: 0.55))
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
            )
            ..drawCircle(
              Offset(x, y),
              r * 0.45,
              fillPaint(p.primary.withValues(alpha: 0.6))
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
            );
        }
        return;
      }
      for (final side in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(49 + side * 40, 88)
            ..quadraticBezierTo(49 + side * 30, 80, 49 + side * 37, 73)
            ..quadraticBezierTo(49 + side * 44, 67, 49 + side * 38, 62),
          strokePaint(p.accent, 1.6),
        );
      }
    case 'aura_kanji_orbs':
      if (behind) return;
      const centers = [
        Offset(11, 30),
        Offset(89, 16),
        Offset(89, 64),
        Offset(11, 66),
      ];
      for (final (i, at) in centers.indexed) {
        canvas.drawCircle(at, 9, fillPaint(p.primary.withValues(alpha: 0.35)));
        sticker(canvas, circlePath(at, 6.5), p.primary, 1.2);
        _glyph(canvas, at, i, p.accent);
      }
    default:
      if (!behind) return;
      canvas.drawCircle(
        const Offset(49, 52),
        44,
        fillPaint(p.primary.withValues(alpha: 0.3)),
      );
  }
}

/// Brush strokes that read as script without spelling anything.
void _glyph(Canvas canvas, Offset at, int variant, Color color) {
  final path = Path()
    ..moveTo(at.dx - 3, at.dy - 2)
    ..lineTo(at.dx + 3, at.dy - 2)
    ..moveTo(at.dx, at.dy - 3.8)
    ..lineTo(at.dx, at.dy + 3.6);
  switch (variant % 4) {
    case 0:
      path
        ..moveTo(at.dx, at.dy)
        ..lineTo(at.dx - 3, at.dy + 3)
        ..moveTo(at.dx, at.dy)
        ..lineTo(at.dx + 3, at.dy + 3);
    case 1:
      path
        ..moveTo(at.dx - 3, at.dy + 1)
        ..lineTo(at.dx + 3, at.dy + 1);
    case 2:
      path.addRect(Rect.fromLTWH(at.dx - 2.6, at.dy, 5.2, 3.6));
    default:
      path
        ..moveTo(at.dx - 3.4, at.dy + 3.6)
        ..lineTo(at.dx + 3.4, at.dy + 3.6);
  }
  canvas.drawPath(path, strokePaint(color, 1.2));
}
