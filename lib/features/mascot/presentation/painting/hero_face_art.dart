import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';

const double _x = MascotAnchor.midline;
const Offset _l = MascotAnchor.leftEye;
const Offset _r = MascotAnchor.rightEye;

/// Masks and marks in the spirit of well-known heroes and villains. False for
/// a key drawn elsewhere.
bool paintHeroFace(Canvas canvas, String key, MascotPalette p, Path opening) {
  switch (key) {
    case 'face_blindfold':
      clipped(canvas, opening, () {
        sticker(
          canvas,
          Path()
            ..moveTo(20, 28)
            ..quadraticBezierTo(_x, 25.4, 75, 28)
            ..lineTo(75, 41)
            ..quadraticBezierTo(_x, 42.6, 20, 41)
            ..close(),
          p.primary,
          1.4,
        );
        for (final y in const [32.0, 36.4]) {
          canvas.drawPath(
            Path()
              ..moveTo(24, y)
              ..quadraticBezierTo(_x, y - 0.8, 71, y + 1),
            strokePaint(p.accent, 0.8),
          );
        }
      });
    case 'face_bamboo_muzzle':
      clipped(canvas, opening, () {
        canvas
          ..drawLine(
            const Offset(20, 39),
            const Offset(75, 39),
            strokePaint(kMascotInk, 3),
          )
          ..drawLine(
            const Offset(20, 39),
            const Offset(75, 39),
            strokePaint(p.accent, 1.8),
          );
      });
      sticker(
        canvas,
        roundedBox(const Rect.fromLTRB(_x - 9, 39.6, _x + 9, 46), 2.6),
        p.primary,
        1.3,
      );
      for (final side in const [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(_x + side * 4.4, 40.2),
          Offset(_x + side * 4.4, 45.4),
          strokePaint(kMascotInk, 0.9),
        );
      }
      canvas.drawLine(
        const Offset(_x - 2.6, 41.6),
        const Offset(_x + 2.6, 41.6),
        strokePaint(kMascotPaper.withValues(alpha: 0.7), 0.9),
      );
    case 'face_stitch_scar':
      const from = Offset(33.4, 42.4), to = Offset(41, 43.4);
      canvas.drawLine(from, to, strokePaint(p.primary, 1.2));
      for (final t in const [0.3, 0.7]) {
        final at = Offset.lerp(from, to, t)!;
        canvas.drawLine(
          at + const Offset(0.3, -1.7),
          at + const Offset(-0.3, 1.7),
          strokePaint(p.primary, 1),
        );
      }
    case 'face_eye_slash':
      final slash = Path()
        ..moveTo(_l.dx + 1.6, 22)
        ..quadraticBezierTo(_l.dx - 1, 34, _l.dx + 0.4, 46);
      canvas
        ..drawPath(slash, strokePaint(p.accent, 2))
        ..drawPath(slash, strokePaint(p.primary, 1));
    case 'face_ember_mark':
      for (final (dx, dy, r) in const [
        (-9.6, 2.6, 3.0),
        (-6.4, -0.4, 2.6),
        (-11.0, -1.4, 2.2),
      ]) {
        canvas.drawPath(
          flamePath(Offset(_x + dx, 18.4 + dy), r),
          fillPaint(dx == -6.4 ? p.accent : p.primary),
        );
      }
    case 'face_curse_marks':
      for (final (eye, side) in const [(_l, -1.0), (_r, 1.0)]) {
        canvas
          ..drawPath(
            Path()
              ..moveTo(eye.dx - side * 3, eye.dy + 8)
              ..quadraticBezierTo(
                eye.dx + side * 2,
                eye.dy + 10,
                eye.dx + side * 6,
                eye.dy + 7,
              ),
            strokePaint(p.primary, 1.3),
          )
          ..drawLine(
            Offset(eye.dx + side * 1, eye.dy + 10),
            Offset(eye.dx + side * 3, eye.dy + 13),
            strokePaint(p.primary, 1.1),
          );
      }
      canvas
        ..drawPath(
          Path()
            ..moveTo(_x - 5, 18)
            ..lineTo(_x, 22)
            ..lineTo(_x + 5, 18),
          strokePaint(p.primary, 1.3),
        )
        ..drawCircle(const Offset(_x, 17.4), 1.3, fillPaint(p.accent))
        ..drawLine(
          const Offset(_x, 46.4),
          const Offset(_x, 48.6),
          strokePaint(p.primary, 1.3),
        );
    case 'face_hollow_mask':
      // Half a bone mask, broken off down the middle.
      clipped(canvas, opening, () {
        final half = Path()
          ..moveTo(_x + 1, 4)
          ..lineTo(_x - 1.6, 16)
          ..lineTo(_x + 1.6, 22)
          ..lineTo(_x - 1, 30)
          ..lineTo(_x + 2, 38)
          ..lineTo(_x, 44)
          ..lineTo(_x + 2, 56)
          ..lineTo(80, 56)
          ..lineTo(80, 4)
          ..close();
        sticker(canvas, half, p.primary, 1.3);
        clipped(canvas, half, () {
          for (final (x, lean) in const [
            (51.0, 1.0),
            (55.5, 2.0),
            (60.0, 3.0),
          ]) {
            canvas.drawPath(
              polygon([
                Offset(x, 6),
                Offset(x + 2.6, 6),
                Offset(x + lean + 1.4, 27),
              ]),
              fillPaint(p.accent),
            );
          }
        });
        sticker(
          canvas,
          Path()
            ..moveTo(_r.dx - 6, _r.dy - 2.6)
            ..quadraticBezierTo(_r.dx, _r.dy - 6, _r.dx + 7, _r.dy - 5)
            ..quadraticBezierTo(_r.dx + 6, _r.dy + 4, _r.dx, _r.dy + 4.6)
            ..quadraticBezierTo(_r.dx - 4, _r.dy + 3, _r.dx - 6, _r.dy - 2.6)
            ..close(),
          kMascotInk,
          0.8,
        );
        canvas
          ..drawCircle(_r, 2.5, fillPaint(const Color(0xFFFACC15)))
          ..drawCircle(_r, 1, fillPaint(kMascotInk))
          ..drawLine(
            const Offset(_x + 1, 43.4),
            const Offset(64, 41),
            strokePaint(kMascotInk, 1.1),
          );
        for (var x = 50.4; x < 62; x += 2.9) {
          canvas.drawLine(
            Offset(x, 41.6),
            Offset(x, 44.8),
            strokePaint(kMascotInk, 0.8),
          );
        }
      });
    case 'face_spiral_mask':
      clipped(canvas, opening, () {
        canvas.drawRect(
          const Rect.fromLTRB(10, 0, 85, 60),
          fillPaint(p.primary),
        );
        // Ridges wind out from the one eye hole.
        final ridge = Path()..moveTo(_r.dx, _r.dy);
        for (var a = 0.0; a < 7.2 * math.pi; a += 0.2) {
          final at = _r + Offset.fromDirection(a, 4 + a * 1.75);
          a == 0 ? ridge.moveTo(at.dx, at.dy) : ridge.lineTo(at.dx, at.dy);
        }
        canvas
          ..drawPath(ridge, strokePaint(p.accent.withValues(alpha: 0.8), 1))
          ..drawCircle(_r, 4, fillPaint(kMascotInk))
          ..drawCircle(_r, 1.3, fillPaint(const Color(0xFFEF4444)))
          ..drawPath(opening, strokePaint(kMascotInk, 2));
      });
    case 'face_sun_earrings':
      for (final side in const [-1.0, 1.0]) {
        final card = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(_x + side * 21.4, 46.4),
            width: 5,
            height: 8.4,
          ),
          const Radius.circular(0.8),
        );
        canvas.drawLine(
          Offset(_x + side * 21.4, 39),
          Offset(_x + side * 21.4, 42.4),
          strokePaint(kMascotInk, 0.9),
        );
        sticker(canvas, Path()..addRRect(card), p.primary, 1);
        canvas
          ..drawCircle(
            card.center + const Offset(0, -1.4),
            1.3,
            fillPaint(p.accent),
          )
          ..drawLine(
            card.center + const Offset(-1.6, 2.2),
            card.center + const Offset(1.6, 2.2),
            strokePaint(kMascotInk, 0.7),
          );
      }
    default:
      return false;
  }
  return true;
}
