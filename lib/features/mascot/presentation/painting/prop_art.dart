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
    // Worn on the back; nothing to hold.
    case 'acc_angel_wings' || 'acc_demon_wings' || 'acc_fox_tails':
      break;
    default:
      return false;
  }
  return true;
}

/// Wings and tails, drawn under the body.
void paintBackGear(Canvas canvas, String key, MascotPalette p) {
  const x = MascotAnchor.midline;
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
