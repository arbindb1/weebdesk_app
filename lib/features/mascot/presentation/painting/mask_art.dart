import 'package:flutter/painting.dart';

import 'mascot_anchors.dart';
import 'hero_face_art.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';

const Offset _l = MascotAnchor.leftEye;
const Offset _r = MascotAnchor.rightEye;

/// Masks, shades and face paint. False for a key drawn elsewhere.
bool paintMask(Canvas canvas, String key, MascotPalette p, Path opening) {
  if (paintHeroFace(canvas, key, p, opening)) return true;
  switch (key) {
    case 'face_cloth_mask':
      clipped(canvas, opening, () {
        sticker(
          canvas,
          Path()
            ..moveTo(20, 38.6)
            ..quadraticBezierTo(38, 42, MascotAnchor.midline, 37)
            ..quadraticBezierTo(57, 42, 75, 38.2)
            ..lineTo(75, 60)
            ..lineTo(20, 60)
            ..close(),
          p.primary,
          1.3,
        );
        for (final y in const [43.0, 46.4]) {
          canvas.drawPath(
            Path()
              ..moveTo(33, y)
              ..quadraticBezierTo(MascotAnchor.midline, y + 3, 61.6, y),
            strokePaint(p.accent, 0.8),
          );
        }
      });
    case 'face_eyepatch':
      clipped(canvas, opening, () {
        canvas.drawLine(
          const Offset(66, 20),
          const Offset(28, 36),
          strokePaint(kMascotInk, 1.6),
        );
        sticker(
          canvas,
          Path()
            ..moveTo(_r.dx - 7.4, _r.dy - 6)
            ..quadraticBezierTo(_r.dx, _r.dy - 8.6, _r.dx + 8, _r.dy - 6.4)
            ..quadraticBezierTo(_r.dx + 7.6, _r.dy + 6.6, _r.dx, _r.dy + 7.6)
            ..quadraticBezierTo(_r.dx - 7.6, _r.dy + 6, _r.dx - 7.4, _r.dy - 6)
            ..close(),
          p.primary,
          1.4,
        );
        canvas.drawPath(
          starPath(_r + const Offset(0, -0.4), 3.6, points: 4),
          fillPaint(p.accent),
        );
      });
    case 'face_cool_shades':
      clipped(canvas, opening, () {
        canvas.drawLine(
          const Offset(26, 31.4),
          const Offset(70, 31),
          strokePaint(kMascotInk, 2.2),
        );
        for (final eye in const [_l, _r]) {
          sticker(
            canvas,
            Path()
              ..moveTo(eye.dx - 8, eye.dy - 4.6)
              ..lineTo(eye.dx + 8, eye.dy - 4.6)
              ..quadraticBezierTo(
                eye.dx + 8,
                eye.dy + 5.4,
                eye.dx,
                eye.dy + 5.4,
              )
              ..quadraticBezierTo(
                eye.dx - 8,
                eye.dy + 5.4,
                eye.dx - 8,
                eye.dy - 4.6,
              )
              ..close(),
            p.primary,
            1.4,
          );
          canvas.drawLine(
            eye + const Offset(-4.6, 1.6),
            eye + const Offset(-0.6, -3),
            strokePaint(p.accent, 1.5),
          );
        }
      });
    case 'face_nose_bandage':
      canvas
        ..save()
        ..translate(MascotAnchor.midline, 37.2)
        ..rotate(-0.12);
      sticker(
        canvas,
        roundedBox(const Rect.fromLTRB(-5.4, -1.8, 5.4, 1.8), 1.6),
        p.primary,
        0.9,
      );
      canvas.drawRect(
        const Rect.fromLTRB(-1.8, -1.3, 1.8, 1.3),
        fillPaint(p.accent),
      );
      canvas.restore();
    case 'face_fox_whiskers':
      for (final (cheek, side) in const [
        (MascotAnchor.leftCheek, -1.0),
        (MascotAnchor.rightCheek, 1.0),
      ]) {
        for (final dy in const [-2.0, 0.6, 3.2]) {
          canvas.drawLine(
            cheek + Offset(-side * 2.6, dy + 0.4),
            cheek + Offset(side * 3.4, dy - 0.6),
            strokePaint(p.primary, 1.1),
          );
        }
      }
      sticker(
        canvas,
        polygon(const [
          Offset(46, 37),
          Offset(48.6, 37),
          Offset(MascotAnchor.midline, 38.8),
        ]),
        p.accent,
        0.6,
      );
    case 'face_monocle':
      canvas
        ..drawCircle(_r, 7, fillPaint(p.accent.withValues(alpha: 0.2)))
        ..drawCircle(_r, 7, strokePaint(kMascotInk, 2.4))
        ..drawCircle(_r, 7, strokePaint(p.primary, 1.3));
      clipped(
        canvas,
        opening,
        () => canvas.drawPath(
          Path()
            ..moveTo(_r.dx + 4, _r.dy + 6)
            ..quadraticBezierTo(_r.dx + 3, 48, 68, 50),
          strokePaint(p.primary, 0.9),
        ),
      );
    case 'face_moon_mark':
      canvas.drawPath(
        Path()..addArc(
          Rect.fromCircle(center: const Offset(58.8, 42.6), radius: 2.6),
          0.6,
          4.6,
        ),
        strokePaint(p.primary, 1.3),
      );
      for (final at in const [Offset(34, 43), Offset(37.4, 44.4)]) {
        sticker(canvas, starPath(at, 2), p.accent, 0.6);
      }
    default:
      return false;
  }
  return true;
}
