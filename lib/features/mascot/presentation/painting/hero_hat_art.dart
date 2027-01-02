import 'package:flutter/painting.dart';

import 'hood_art.dart';
import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';

const double _x = MascotAnchor.midline;

/// Headgear in the spirit of well-known heroes. False for a key drawn
/// elsewhere.
bool paintHeroHat(Canvas canvas, String key, MascotPalette p, HoodStyle hood) {
  switch (key) {
    case 'head_straw_captain':
      final dome = Path()
        ..moveTo(_x - 17, 15)
        ..cubicTo(_x - 17, -6, _x + 17, -6, _x + 17, 15)
        ..close();
      final brim = Path()
        ..moveTo(_x - 33, 17)
        ..quadraticBezierTo(_x, 6, _x + 33, 17)
        ..quadraticBezierTo(_x + 26, 21.6, _x, 20.4)
        ..quadraticBezierTo(_x - 26, 21.6, _x - 33, 17)
        ..close();
      outlined(canvas, brim, p.primary);
      outlined(canvas, dome, p.primary);
      clipped(canvas, dome, () {
        canvas.drawPath(
          Path()
            ..moveTo(_x - 20, 11.6)
            ..quadraticBezierTo(_x, 7.4, _x + 20, 11.6),
          strokePaint(p.accent, 5.4),
        );
        _weave(canvas, const Rect.fromLTRB(28, -2, 67, 7));
      });
      canvas.drawPath(dome, strokePaint(kMascotInk, 1.3));
      sticker(canvas, brim, p.primary, 1.5);
      clipped(
        canvas,
        brim,
        () => _weave(canvas, const Rect.fromLTRB(12, 12, 83, 22)),
      );
    case 'head_tilted_band':
      // Worn low over one eye.
      clipped(canvas, hood.band, () {
        canvas
          ..save()
          ..translate(_x, 24.6)
          ..rotate(-0.24);
        sticker(
          canvas,
          roundedBox(const Rect.fromLTRB(-34, -4.4, 34, 4.4), 1),
          p.primary,
          1.4,
        );
        sticker(
          canvas,
          roundedBox(const Rect.fromLTRB(-12.5, -3.8, 11, 3.8), 1.8),
          p.accent,
          1.1,
        );
        for (final x in const [-10.0, 8.6]) {
          canvas.drawCircle(Offset(x, 0), 0.8, fillPaint(kMascotInk));
        }
        // A plain wave, no village crest.
        canvas
          ..drawPath(
            Path()
              ..moveTo(-5.6, 1)
              ..quadraticBezierTo(-2.6, -3, -0.8, 0)
              ..quadraticBezierTo(1, 3, 4.2, -1),
            strokePaint(kMascotInk, 1),
          )
          ..restore();
      });
    case 'head_reindeer_hat':
      for (final side in const [-1.0, 1.0]) {
        final antler = Path()
          ..moveTo(_x + side * 15, 9)
          ..lineTo(_x + side * 25, 1)
          ..moveTo(_x + side * 20, 5)
          ..lineTo(_x + side * 28, 7)
          ..moveTo(_x + side * 22, 3.4)
          ..lineTo(_x + side * 21, -3);
        canvas
          ..drawPath(antler, strokePaint(kMascotInk, 5))
          ..drawPath(antler, strokePaint(p.accent, 2.8));
      }
      outlined(
        canvas,
        Path()
          ..moveTo(_x - 15, 14)
          ..cubicTo(_x - 19, -3, _x - 12, -5, _x, -5)
          ..cubicTo(_x + 12, -5, _x + 19, -3, _x + 15, 14)
          ..close(),
        p.primary,
      );
      for (final turn in const [0.785, -0.785]) {
        canvas
          ..save()
          ..translate(_x, 3.6)
          ..rotate(turn);
        canvas
          ..drawPath(
            roundedBox(const Rect.fromLTRB(-1.5, -6, 1.5, 6), 0.8),
            fillPaint(kMascotPaper),
          )
          ..restore();
      }
      sticker(
        canvas,
        Path()
          ..moveTo(_x - 23, 16)
          ..quadraticBezierTo(_x, 7.4, _x + 23, 16)
          ..quadraticBezierTo(_x, 20, _x - 23, 16)
          ..close(),
        p.primary,
        1.5,
      );
    case 'head_trainer_cap':
      final cap = Path()
        ..moveTo(_x - 23, 17)
        ..cubicTo(_x - 23, -7, _x + 23, -7, _x + 23, 17)
        ..quadraticBezierTo(_x, 11, _x - 23, 17)
        ..close();
      outlined(canvas, cap, p.primary);
      final front = Path()
        ..moveTo(_x - 12, 14)
        ..cubicTo(_x - 12, -4, _x + 12, -4, _x + 12, 14)
        ..quadraticBezierTo(_x, 11.4, _x - 12, 14)
        ..close();
      sticker(canvas, front, p.accent, 1.1);
      canvas.drawPath(
        Path()
          ..moveTo(_x - 4, 3.4)
          ..lineTo(_x, 9)
          ..lineTo(_x + 5, 2),
        strokePaint(const Color(0xFF16A34A), 2),
      );
      sticker(
        canvas,
        Path()
          ..moveTo(_x - 19, 15.4)
          ..quadraticBezierTo(_x, 9.4, _x + 19, 15.4)
          ..quadraticBezierTo(_x + 15, 21.4, _x, 20.4)
          ..quadraticBezierTo(_x - 15, 21.4, _x - 19, 15.4)
          ..close(),
        p.primary,
        1.5,
      );
      sticker(canvas, circlePath(const Offset(_x, -1.4), 1.6), p.accent, 0.9);
    case 'head_surgeon_cap':
      final fluff = Path()
        ..moveTo(_x - 23, 13)
        ..cubicTo(_x - 27, -7, _x + 27, -7, _x + 23, 13)
        ..quadraticBezierTo(_x, 9, _x - 23, 13)
        ..close();
      outlined(canvas, fluff, p.primary);
      clipped(canvas, fluff, () {
        for (final (x, y, r) in const [
          (30.0, 8.0, 2.4),
          (36.0, 1.4, 1.9),
          (43.6, 6.6, 2.2),
          (50.0, 0.4, 2.1),
          (56.4, 7.0, 2.4),
          (62.4, 2.0, 1.7),
          (67.0, 9.0, 2.2),
        ]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(x, y),
              width: r * 2.3,
              height: r * 1.7,
            ),
            fillPaint(p.accent),
          );
        }
      });
      sticker(
        canvas,
        Path()
          ..moveTo(_x - 24, 12.6)
          ..quadraticBezierTo(_x, 6.6, _x + 24, 12.6)
          ..lineTo(_x + 23.4, 18)
          ..quadraticBezierTo(_x, 12.6, _x - 23.4, 18)
          ..close(),
        p.accent,
        1.3,
      );
    case 'head_boar_mask':
      // Pushed up, so the face below stays in view.
      for (final side in const [-1.0, 1.0]) {
        outlined(
          canvas,
          polygon([
            Offset(_x + side * 10, 2),
            Offset(_x + side * 20, -5),
            Offset(_x + side * 21, 8),
          ]),
          p.primary,
        );
      }
      outlined(
        canvas,
        Path()
          ..moveTo(_x - 21, 14)
          ..cubicTo(_x - 23, -6, _x + 23, -6, _x + 21, 14)
          ..quadraticBezierTo(_x + 12, 20, _x, 20)
          ..quadraticBezierTo(_x - 12, 20, _x - 21, 14)
          ..close(),
        p.primary,
      );
      for (final side in const [-1.0, 1.0]) {
        final eye = Offset(_x + side * 11, 7);
        sticker(canvas, circlePath(eye, 3.4), const Color(0xFF7DD3FC), 1);
        canvas.drawCircle(eye, 1.1, fillPaint(kMascotInk));
        sticker(
          canvas,
          Path()
            ..moveTo(_x + side * 7, 17)
            ..quadraticBezierTo(_x + side * 13, 17, _x + side * 12, 10.6)
            ..quadraticBezierTo(_x + side * 8, 12, _x + side * 7, 17)
            ..close(),
          kMascotPaper,
          0.9,
        );
      }
      sticker(
        canvas,
        Path()..addOval(
          Rect.fromCenter(center: const Offset(_x, 13), width: 12, height: 8),
        ),
        p.accent,
        1.2,
      );
      for (final side in const [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(_x + side * 2.4, 13),
            width: 2,
            height: 3,
          ),
          fillPaint(kMascotInk),
        );
      }
    case 'head_mind_cones':
      for (final side in const [-1.0, 1.0]) {
        canvas
          ..save()
          ..translate(_x + side * 17.6, 11)
          ..rotate(side * 0.62);
        outlined(
          canvas,
          Path()
            ..moveTo(-5, 2)
            ..quadraticBezierTo(-3.4, -8, 0, -11)
            ..quadraticBezierTo(3.4, -8, 5, 2)
            ..quadraticBezierTo(0, 4.4, -5, 2)
            ..close(),
          p.primary,
        );
        canvas
          ..drawPath(
            Path()
              ..moveTo(-4.6, 0.4)
              ..quadraticBezierTo(0, 2.6, 4.6, 0.4),
            strokePaint(p.accent, 1.8),
          )
          ..restore();
      }
    default:
      return false;
  }
  return true;
}

/// Short straw strokes inside [area].
void _weave(Canvas canvas, Rect area) {
  final straw = strokePaint(const Color(0x66855A1E), 0.6);
  var row = 0;
  for (var y = area.top + 1; y < area.bottom; y += 2.4, row++) {
    for (var x = area.left + (row.isOdd ? 2.5 : 0); x < area.right; x += 5) {
      canvas.drawLine(Offset(x, y), Offset(x + 2.4, y), straw);
    }
  }
}
