import 'package:flutter/painting.dart';

import 'hood_art.dart';
import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mask_art.dart';

const List<Offset> _eyes = [MascotAnchor.leftEye, MascotAnchor.rightEye];
const List<Offset> _cheeks = [MascotAnchor.leftCheek, MascotAnchor.rightCheek];

void paintFace(
  Canvas canvas,
  String key,
  MascotPalette p, {
  bool behind = false,
  HoodStyle hood = HoodStyle.controllers,
}) {
  if (behind || paintMask(canvas, key, p, hood.opening)) return;
  switch (key) {
    case 'face_battle_eyes':
      for (final (i, eye) in _eyes.indexed) {
        final side = i == 0 ? -1.0 : 1.0;
        final iris = Rect.fromCenter(center: eye, width: 8.2, height: 10);
        canvas
          // Light trailing off past the eye.
          ..drawPath(
            Path()
              ..moveTo(eye.dx, eye.dy - 5)
              ..quadraticBezierTo(
                eye.dx + side * 9,
                eye.dy - 6,
                eye.dx + side * 13,
                eye.dy - 15,
              )
              ..quadraticBezierTo(
                eye.dx + side * 12,
                eye.dy + 1,
                eye.dx,
                eye.dy + 5,
              )
              ..close(),
            fillPaint(p.accent.withValues(alpha: 0.55)),
          )
          ..drawOval(iris, fillPaint(p.primary))
          ..drawOval(iris.deflate(1.6), strokePaint(p.accent, 0.8))
          ..drawOval(iris, strokePaint(kMascotInk, 1))
          ..drawOval(
            Rect.fromCenter(center: eye, width: 1.7, height: 7.4),
            fillPaint(kMascotInk),
          )
          ..drawCircle(
            eye + const Offset(-1.6, -2.5),
            1.1,
            fillPaint(kMascotPaper),
          );
      }
    case 'face_hero_scar':
      final scar = Path()
        ..moveTo(41.5, 36.6)
        ..quadraticBezierTo(47.3, 35.4, 53, 38.4);
      canvas
        ..drawPath(scar, strokePaint(kMascotInk, 2.6))
        ..drawPath(scar, strokePaint(p.primary, 1.3));
      for (final x in const [43.8, 47.3, 50.8]) {
        final y = 36.2 + (x - 43.8) * 0.16;
        canvas.drawLine(
          Offset(x + 0.8, y - 2),
          Offset(x - 0.8, y + 2),
          strokePaint(p.accent, 1),
        );
      }
    case 'face_round_glasses':
      final rim = strokePaint(p.primary, 1.8);
      for (final eye in _eyes) {
        canvas
          ..drawCircle(eye, 7.6, fillPaint(p.accent.withValues(alpha: 0.18)))
          ..drawCircle(eye, 7.6, rim)
          ..drawLine(
            eye + const Offset(-4.5, -2),
            eye + const Offset(-2, -4.5),
            strokePaint(kMascotPaper, 1.4),
          );
      }
      canvas
        ..drawPath(
          Path()
            ..moveTo(45.5, 33.6)
            ..quadraticBezierTo(47.3, 31.8, 49, 33.4),
          rim,
        )
        ..drawLine(const Offset(30.5, 34), const Offset(28.6, 33), rim)
        ..drawLine(const Offset(64.1, 33.6), const Offset(66, 32.6), rim);
    case 'face_sparkle_blush':
      for (final (i, cheek) in _cheeks.indexed) {
        canvas.drawOval(
          Rect.fromCenter(center: cheek, width: 11, height: 6),
          fillPaint(p.primary.withValues(alpha: 0.7)),
        );
        for (final dx in const [-3.0, 0.0, 3.0]) {
          canvas.drawLine(
            cheek + Offset(dx + 1, -1.6),
            cheek + Offset(dx - 1, 1.6),
            strokePaint(p.accent, 0.9),
          );
        }
        final side = i == 0 ? -1.0 : 1.0;
        final eye = _eyes[i];
        sticker(
          canvas,
          starPath(eye + Offset(side * 8, -6), 3.6, points: 4),
          kMascotPaper,
          0.9,
        );
        canvas.drawPath(
          starPath(eye + const Offset(1.5, -1.5), 2.4, points: 4),
          fillPaint(kMascotPaper),
        );
      }
    case 'face_rune_mark':
      const at = MascotAnchor.forehead;
      canvas.drawCircle(at, 7, fillPaint(p.primary.withValues(alpha: 0.35)));
      sticker(
        canvas,
        polygon([
          at + const Offset(0, -5),
          at + const Offset(3.2, 0),
          at + const Offset(0, 5),
          at + const Offset(-3.2, 0),
        ]),
        p.primary,
        1,
      );
      canvas.drawCircle(at, 1.3, fillPaint(p.accent));
      for (final side in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(at.dx + side * 5, at.dy - 2.5)
            ..lineTo(at.dx + side * 9, at.dy + 0.5)
            ..lineTo(at.dx + side * 6, at.dy + 3),
          strokePaint(p.primary, 1.2),
        );
      }
    case 'face_scouter':
      const eye = MascotAnchor.rightEye;
      final lens = roundedBox(
        Rect.fromCenter(center: eye, width: 17, height: 13),
        4,
      );
      canvas
        ..drawPath(lens, fillPaint(p.primary.withValues(alpha: 0.45)))
        ..drawPath(lens, strokePaint(kMascotInk, 1.4))
        ..drawCircle(eye, 3.4, strokePaint(kMascotPaper, 0.8))
        ..drawLine(
          eye + const Offset(-6.5, -3.5),
          eye + const Offset(-1.5, -3.5),
          strokePaint(kMascotPaper, 1),
        );
      sticker(
        canvas,
        roundedBox(const Rect.fromLTWH(64.5, 28.5, 5.5, 13), 3),
        p.accent,
        1.4,
      );
      canvas.drawCircle(const Offset(67.2, 32), 1.4, fillPaint(p.primary));
    default:
      for (final cheek in _cheeks) {
        canvas.drawPath(starPath(cheek, 3.4, points: 4), fillPaint(p.primary));
      }
  }
}
