import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';

const Offset _paw = MascotAnchor.wavingPaw;

/// Things held in the waving paw. False for a key drawn elsewhere.
bool paintProp(Canvas canvas, String key, MascotPalette p) {
  void stick(Offset to, Color color, [double width = 2]) => canvas
    ..drawLine(
      _paw + (_paw - to) * 0.12,
      to,
      strokePaint(kMascotInk, width + 1.6),
    )
    ..drawLine(_paw + (_paw - to) * 0.12, to, strokePaint(color, width));

  switch (key) {
    case 'acc_star_wand':
      stick(const Offset(86, 26), p.accent);
      sticker(canvas, starPath(const Offset(87, 21), 8.4), p.primary, 1.4);
      canvas.drawCircle(const Offset(87, 21.4), 2, fillPaint(kMascotPaper));
    case 'acc_onigiri':
      sticker(
        canvas,
        Path()
          ..moveTo(82, 22)
          ..quadraticBezierTo(84.6, 22, 92.6, 35.4)
          ..quadraticBezierTo(93.6, 41, 88, 41.4)
          ..lineTo(76, 41.4)
          ..quadraticBezierTo(70.4, 41, 71.6, 35.4)
          ..quadraticBezierTo(79.4, 22, 82, 22)
          ..close(),
        p.primary,
        1.5,
      );
      sticker(
        canvas,
        roundedBox(const Rect.fromLTRB(77.6, 32.6, 86.4, 41.4), 1),
        p.accent,
        1,
      );
    case 'acc_taiyaki':
      sticker(
        canvas,
        Path()
          ..moveTo(70, 33)
          ..quadraticBezierTo(78, 23, 88, 30)
          ..lineTo(96, 24.6)
          ..quadraticBezierTo(94, 32, 97, 39)
          ..lineTo(88, 36)
          ..quadraticBezierTo(78, 43, 70, 33)
          ..close(),
        p.primary,
        1.5,
      );
      canvas.drawCircle(const Offset(75, 31.8), 1.2, fillPaint(kMascotInk));
      for (final x in const [80.0, 84.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(x, 29)
            ..quadraticBezierTo(x + 2.4, 33, x, 36.6),
          strokePaint(p.accent, 1.1),
        );
      }
    case 'acc_idol_mic':
      stick(const Offset(84, 32), p.accent, 3.4);
      sticker(canvas, circlePath(const Offset(85, 28), 5.6), p.primary, 1.4);
      for (final d in const [-2.2, 0.0, 2.2]) {
        canvas
          ..drawLine(
            Offset(85 + d, 23.6),
            Offset(85 + d, 32.4),
            strokePaint(kMascotInk.withValues(alpha: 0.4), 0.6),
          )
          ..drawLine(
            Offset(80.6, 28 + d),
            Offset(89.4, 28 + d),
            strokePaint(kMascotInk.withValues(alpha: 0.4), 0.6),
          );
      }
    case 'acc_wagasa':
      stick(const Offset(84, 14), const Color(0xFF9A6B3F), 1.6);
      final shade = Path()
        ..moveTo(66, 20)
        ..quadraticBezierTo(72, 4, 84, 4)
        ..quadraticBezierTo(97, 4, 102, 20)
        ..quadraticBezierTo(98, 17.4, 93, 20)
        ..quadraticBezierTo(88.6, 17.4, 84, 20)
        ..quadraticBezierTo(79.4, 17.4, 75, 20)
        ..quadraticBezierTo(70, 17.4, 66, 20)
        ..close();
      sticker(canvas, shade, p.primary, 1.4);
      for (final x in const [75.0, 84.0, 93.0]) {
        canvas.drawLine(
          const Offset(84, 4.6),
          Offset(x, 19),
          strokePaint(p.accent, 1),
        );
      }
    case 'acc_manga_volume':
      canvas
        ..save()
        ..translate(83, 31)
        ..rotate(0.16);
      sticker(
        canvas,
        roundedBox(const Rect.fromLTRB(-7.6, -10, 8.6, 11), 1.2),
        kMascotPaper,
        1.3,
      );
      sticker(
        canvas,
        roundedBox(const Rect.fromLTRB(-8.6, -11, 7.4, 10), 1.2),
        p.primary,
        1.3,
      );
      canvas
        ..drawRect(const Rect.fromLTRB(-7.6, -10, -5, 9), fillPaint(p.accent))
        ..drawPath(
          starPath(const Offset(1.2, 1.6), 4.8, points: 4),
          fillPaint(kMascotPaper),
        )
        ..drawLine(
          const Offset(-2.6, -7),
          const Offset(5, -7),
          strokePaint(kMascotPaper, 1.8),
        )
        ..restore();
    case 'acc_spiral_sphere':
      const at = Offset(83, 30);
      canvas
        ..drawCircle(at, 13, fillPaint(p.primary.withValues(alpha: 0.3)))
        ..drawCircle(at, 10, fillPaint(p.primary))
        ..drawCircle(at, 5.4, fillPaint(p.accent));
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        canvas.drawPath(
          Path()
            ..moveTo(at.dx, at.dy)
            ..quadraticBezierTo(
              at.dx + 8 * math.cos(a + 0.8),
              at.dy + 8 * math.sin(a + 0.8),
              at.dx + 9.4 * math.cos(a),
              at.dy + 9.4 * math.sin(a),
            ),
          strokePaint(kMascotPaper, 1),
        );
      }
      canvas.drawCircle(at, 10, strokePaint(kMascotInk, 1.3));
    case 'acc_star_orb':
      const at = Offset(83, 30);
      sticker(canvas, circlePath(at, 10), p.primary, 1.5);
      for (final d in const [
        Offset(-3, -3),
        Offset(3.2, -3),
        Offset(-3, 3.2),
        Offset(3.2, 3.2),
      ]) {
        canvas.drawPath(starPath(at + d, 2.7), fillPaint(p.accent));
      }
      canvas.drawArc(
        Rect.fromCircle(center: at, radius: 7.6),
        3.5,
        0.9,
        false,
        strokePaint(kMascotPaper, 1.6),
      );
    case 'acc_fate_notebook':
      canvas
        ..save()
        ..translate(83, 30)
        ..rotate(0.14);
      sticker(
        canvas,
        roundedBox(const Rect.fromLTRB(-7.4, -10.4, 9, 11.6), 1),
        kMascotPaper,
        1.2,
      );
      sticker(
        canvas,
        roundedBox(const Rect.fromLTRB(-8.6, -11.4, 7.6, 10.4), 1),
        p.primary,
        1.3,
      );
      // A skull instead of a title.
      canvas
        ..drawCircle(const Offset(-0.4, -2.6), 4, fillPaint(p.accent))
        ..drawRect(const Rect.fromLTRB(-2.6, 0, 1.8, 3.4), fillPaint(p.accent))
        ..drawCircle(const Offset(-2, -2.4), 1.1, fillPaint(p.primary))
        ..drawCircle(const Offset(1.2, -2.4), 1.1, fillPaint(p.primary))
        ..drawLine(
          const Offset(-5.4, 7),
          const Offset(4.6, 7),
          strokePaint(p.accent, 1),
        )
        ..restore();
    case 'acc_meat_bone':
      canvas
        ..save()
        ..translate(83, 30)
        ..rotate(-0.7);
      for (final side in const [-1.0, 1.0]) {
        for (final dy in const [-2.0, 2.0]) {
          sticker(
            canvas,
            circlePath(Offset(side * 13.6, dy), 2.5),
            p.accent,
            1.3,
          );
        }
      }
      canvas.drawRect(
        const Rect.fromLTRB(-13.6, -1.9, 13.6, 1.9),
        fillPaint(p.accent),
      );
      sticker(
        canvas,
        Path()..addOval(const Rect.fromLTRB(-9.4, -7.6, 9.4, 7.6)),
        p.primary,
        1.5,
      );
      canvas
        ..drawArc(
          const Rect.fromLTRB(-6.6, -5.2, 6.6, 5.2),
          3.5,
          1.3,
          false,
          strokePaint(kMascotPaper.withValues(alpha: 0.75), 1.5),
        )
        ..restore();
    case 'acc_wind_shuriken':
      const at = Offset(83, 29);
      for (var i = 0; i < 4; i++) {
        canvas
          ..save()
          ..translate(at.dx, at.dy)
          ..rotate(0.4 + i * math.pi / 2);
        sticker(
          canvas,
          Path()
            ..moveTo(-2.4, -2)
            ..lineTo(-4.4, -7)
            ..lineTo(3.4, -15)
            ..quadraticBezierTo(3.8, -7, 2.4, -2)
            ..close(),
          p.primary,
          1.2,
        );
        canvas
          ..drawLine(
            const Offset(0, -4),
            const Offset(2, -11.6),
            strokePaint(p.accent, 0.9),
          )
          ..restore();
      }
      sticker(canvas, circlePath(at, 3.4), p.accent, 1.2);
      canvas.drawCircle(at, 1.2, fillPaint(kMascotInk));
    // Worn on the back; nothing to hold.
    case 'acc_angel_wings' ||
        'acc_demon_wings' ||
        'acc_fox_tails' ||
        'acc_triple_blades' ||
        'acc_giant_cleaver' ||
        'acc_bamboo_box':
      break;
    default:
      return false;
  }
  return true;
}

/// Wings and tails, drawn under the body.
void paintBackGear(Canvas canvas, String key, MascotPalette p) {
  const x = MascotAnchor.midline;
  if (_carried(canvas, key, p)) return;
  for (final side in const [-1.0, 1.0]) {
    Offset at(double dx, double y) => Offset(x + side * dx, y);
    switch (key) {
      case 'acc_angel_wings':
        for (final (tipX, tipY, low) in const [
          (50.0, 40.0, 54.0),
          (48.0, 52.0, 64.0),
          (42.0, 64.0, 72.0),
        ]) {
          sticker(
            canvas,
            Path()
              ..moveTo(at(16, 58).dx, 58)
              ..quadraticBezierTo(
                at(34, tipY - 10).dx,
                tipY - 10,
                at(tipX, tipY).dx,
                tipY,
              )
              ..quadraticBezierTo(
                at(42, low + 3).dx,
                low + 3,
                at(16, 70).dx,
                70,
              )
              ..close(),
            p.primary,
            1.3,
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(at(24, 54).dx, 54)
            ..quadraticBezierTo(at(36, 44).dx, 44, at(46, 42).dx, 42),
          strokePaint(p.accent, 1.3),
        );
      case 'acc_demon_wings':
        sticker(
          canvas,
          Path()
            ..moveTo(at(14, 62).dx, 62)
            ..quadraticBezierTo(at(28, 44).dx, 44, at(46, 34).dx, 34)
            ..quadraticBezierTo(at(45, 48).dx, 48, at(50, 62).dx, 62)
            ..quadraticBezierTo(at(42, 58).dx, 58, at(40, 72).dx, 72)
            ..quadraticBezierTo(at(32, 64).dx, 64, at(28, 76).dx, 76)
            ..quadraticBezierTo(at(22, 68).dx, 68, at(14, 72).dx, 72)
            ..close(),
          p.primary,
          1.5,
        );
        for (final tip in [at(49, 61), at(40, 70), at(28, 74)]) {
          canvas.drawLine(at(20, 58), tip, strokePaint(p.accent, 1.1));
        }
      case 'acc_fox_tails':
        for (final (tipX, tipY) in const [
          (46.0, 46.0),
          (49.0, 62.0),
          (42.0, 78.0),
        ]) {
          final tail = Path()
            ..moveTo(at(8, 76).dx, 76)
            ..cubicTo(
              at(30, 86).dx,
              86,
              at(28, tipY + 6).dx,
              tipY + 6,
              at(tipX, tipY).dx,
              tipY,
            )
            ..cubicTo(
              at(tipX + 2, tipY + 14).dx,
              tipY + 14,
              at(34, 94).dx,
              94,
              at(8, 84).dx,
              84,
            )
            ..close();
          sticker(canvas, tail, p.primary, 1.4);
          canvas
            ..save()
            ..clipPath(tail)
            ..drawCircle(at(tipX, tipY), 8, fillPaint(p.accent))
            ..restore()
            ..drawPath(tail, strokePaint(kMascotInk, 1.4));
        }
    }
  }
}

/// Weapons and luggage on the back. False for a key drawn elsewhere.
bool _carried(Canvas canvas, String key, MascotPalette p) {
  const x = MascotAnchor.midline;
  switch (key) {
    case 'acc_triple_blades':
      // Three sheaths fanned out behind the left shoulder and hip.
      for (final (turn, color) in [
        (-0.62, p.primary),
        (-0.88, p.accent),
        (-1.14, const Color(0xFFF8FAFC)),
      ]) {
        canvas
          ..save()
          ..translate(x - 4, 66)
          ..rotate(turn);
        sticker(
          canvas,
          roundedBox(const Rect.fromLTRB(-2, -38, 2, 42), 1.6),
          color,
          1.3,
        );
        sticker(
          canvas,
          roundedBox(const Rect.fromLTRB(-1.8, -52, 1.8, -38), 1.2),
          kMascotInk,
          1.1,
        );
        for (var y = -49.0; y < -39; y += 3.4) {
          canvas.drawLine(
            Offset(-1.2, y),
            Offset(1.2, y + 1.6),
            strokePaint(kMascotPaper, 0.8),
          );
        }
        sticker(
          canvas,
          Path()..addOval(const Rect.fromLTRB(-4.4, -39.6, 4.4, -36.4)),
          const Color(0xFFFBBF24),
          1,
        );
        canvas.restore();
      }
    case 'acc_giant_cleaver':
      canvas
        ..save()
        ..translate(x, 56)
        ..rotate(-0.74);
      final blade = Path()
        ..moveTo(-7, -18)
        ..lineTo(7, -18)
        ..lineTo(7, 46)
        ..lineTo(-7, 56)
        ..close();
      sticker(
        canvas,
        roundedBox(const Rect.fromLTRB(-2, -52, 2, -18), 1.6),
        p.accent,
        1.4,
      );
      outlined(canvas, blade, p.primary);
      canvas
        ..drawLine(
          const Offset(-4, -15),
          const Offset(-4, 50),
          strokePaint(kMascotPaper.withValues(alpha: 0.7), 1.6),
        )
        ..drawCircle(const Offset(1.4, -12), 2.2, fillPaint(kMascotInk));
      sticker(
        canvas,
        roundedBox(const Rect.fromLTRB(-8.4, -21, 8.4, -17), 1.4),
        p.accent,
        1.3,
      );
      canvas.restore();
    case 'acc_bamboo_box':
      // Wide enough to show on both sides of the body.
      outlined(
        canvas,
        roundedBox(const Rect.fromLTRB(x - 32, 40, x + 31, 88), 3),
        p.primary,
      );
      for (final y in const [46.0, 82.0]) {
        canvas.drawLine(
          Offset(x - 31, y),
          Offset(x + 30, y),
          strokePaint(p.accent, 3),
        );
      }
      for (final dx in const [-26.0, 25.0]) {
        canvas.drawLine(
          Offset(x + dx, 49),
          Offset(x + dx, 79),
          strokePaint(p.accent.withValues(alpha: 0.6), 1),
        );
      }
    default:
      return false;
  }
  return true;
}
