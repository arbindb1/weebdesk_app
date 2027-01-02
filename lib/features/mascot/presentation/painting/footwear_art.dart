import 'package:flutter/painting.dart';

import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';

/// Shoes and socks, drawn over the bare feet and under the hem.
void paintFootwear(Canvas canvas, String key, MascotPalette p) {
  for (final side in const [-1.0, 1.0]) {
    canvas
      ..save()
      ..translate(48.6 + side * 6.9, 90)
      ..scale(side, 1);
    _shoe(canvas, key, p);
    canvas.restore();
  }
}

/// One shoe round the middle of the foot. Positive x points outwards.
void _shoe(Canvas canvas, String key, MascotPalette p) {
  // The foot itself leans outwards towards the hem.
  Path leg(double top) => Path()
    ..moveTo(-3.9, 3)
    ..lineTo(-4.6, top)
    ..lineTo(6.6, top)
    ..quadraticBezierTo(4.6, 1, 1.6, 3)
    ..close();
  Path shoe({double top = -1.4, double wide = 0}) => Path()
    ..moveTo(-4.8 - wide, 3.2)
    ..quadraticBezierTo(-5.4 - wide, top, -2, top)
    ..lineTo(3.4, top)
    ..quadraticBezierTo(6.6 + wide, top + 1.4, 6.4 + wide, 3.2)
    ..close();
  void sole(Color color, [double tall = 1.6]) => sticker(
    canvas,
    roundedBox(Rect.fromLTRB(-5.4, 2.6, 6.8, 2.6 + tall), 0.8),
    color,
    0.9,
  );
  void boot(Color color, double top) {
    outlined(
      canvas,
      Path()
        ..moveTo(-4.8, 3.4)
        ..lineTo(-4.9, top)
        ..lineTo(5.4, top)
        ..lineTo(5.2, -0.6)
        ..quadraticBezierTo(7.2, 0.8, 7, 3.4)
        ..close(),
      color,
      1.2,
    );
  }

  switch (key) {
    case 'shoe_sneakers':
      outlined(canvas, shoe(), p.primary, 1.2);
      canvas
        ..drawLine(
          const Offset(-1.6, 0.2),
          const Offset(1.8, 0.2),
          strokePaint(p.accent, 0.9),
        )
        ..drawLine(
          const Offset(-1.6, 1.7),
          const Offset(1.8, 1.7),
          strokePaint(p.accent, 0.9),
        );
      sole(kMascotPaper);
    case 'shoe_loafers':
      outlined(canvas, shoe(top: -0.6), p.primary, 1.2);
      canvas.drawPath(
        Path()
          ..moveTo(-2.8, 1)
          ..quadraticBezierTo(0.6, 2.8, 3.8, 1),
        strokePaint(p.accent, 1.2),
      );
      sole(kMascotInk, 1);
    case 'shoe_straw_sandals' || 'shoe_ninja_sandals' || 'shoe_geta':
      if (key == 'shoe_ninja_sandals') {
        // Open toes, wrapped ankles.
        clipped(canvas, leg(-4), () {
          canvas.drawRect(
            const Rect.fromLTRB(-9, -5, 9, 1),
            fillPaint(p.primary),
          );
        });
        canvas
          ..drawLine(
            const Offset(-4.4, 1),
            const Offset(4.4, 1),
            strokePaint(kMascotInk, 1),
          )
          ..drawLine(
            const Offset(-4.2, -1.4),
            const Offset(5, -1.4),
            strokePaint(p.accent, 0.9),
          );
      } else {
        canvas.drawPath(
          Path()
            ..moveTo(-4, 0.2)
            ..lineTo(0, 2.4)
            ..lineTo(4.4, 0.2),
          strokePaint(p.accent, 1.5),
        );
      }
      if (key == 'shoe_geta') {
        for (final x in const [-2.8, 4.0]) {
          sticker(
            canvas,
            Path()..addRect(
              Rect.fromCenter(center: Offset(x, 5), width: 2.2, height: 3.4),
            ),
            p.primary,
            0.9,
          );
        }
      }
      sole(key == 'shoe_ninja_sandals' ? p.accent : p.primary, 1.5);
    case 'shoe_rain_boots':
      boot(p.primary, -4.4);
      canvas.drawLine(
        const Offset(-4.4, -3),
        const Offset(5, -3),
        strokePaint(p.accent, 1.6),
      );
      sole(p.accent);
    case 'shoe_combat_boots':
      boot(p.primary, -4.4);
      for (final y in const [-2.6, -0.6, 1.4]) {
        canvas.drawLine(
          Offset(-1.8, y),
          Offset(2, y),
          strokePaint(p.accent, 0.8),
        );
      }
      sole(kMascotInk, 2);
    case 'shoe_bunny_slippers':
      for (final x in const [-2.0, 2.6]) {
        outlined(
          canvas,
          Path()..addOval(
            Rect.fromCenter(center: Offset(x, -2.6), width: 2.8, height: 6.4),
          ),
          p.primary,
          0.9,
        );
        canvas.drawLine(
          Offset(x, -4),
          Offset(x, -1.6),
          strokePaint(p.accent, 1),
        );
      }
      outlined(canvas, shoe(top: -1, wide: 0.6), p.primary, 1.2);
      for (final x in const [-1.8, 2.4]) {
        canvas.drawCircle(Offset(x, 0.9), 0.6, fillPaint(kMascotInk));
      }
      canvas.drawCircle(const Offset(0.3, 1.9), 0.6, fillPaint(p.accent));
    case 'shoe_striped_socks':
      clipped(canvas, leg(-5), () {
        canvas.drawRect(const Rect.fromLTRB(-9, -6, 9, 5), fillPaint(p.accent));
        for (final y in const [-3.4, -0.6, 2.2]) {
          canvas.drawLine(
            Offset(-8, y),
            Offset(8, y),
            strokePaint(p.primary, 1.4)..strokeCap = StrokeCap.butt,
          );
        }
      });
      canvas.drawPath(
        Path()
          ..moveTo(-4.6, -3.6)
          ..lineTo(-3.9, 1.6)
          ..quadraticBezierTo(-1, 4, 1.6, 2.6)
          ..quadraticBezierTo(4.6, 0.6, 6, -3.6),
        strokePaint(kMascotInk, 1),
      );
    case 'shoe_ribbon_flats':
      outlined(canvas, shoe(top: 0.2), p.primary, 1.2);
      for (final d in const [-1.0, 1.0]) {
        sticker(
          canvas,
          polygon([
            const Offset(0.6, 1),
            Offset(0.6 + d * 2.8, -0.6),
            Offset(0.6 + d * 2.8, 2.6),
          ]),
          p.accent,
          0.7,
        );
      }
    case 'shoe_rocket_boots':
      for (final (x, r) in const [(-2.0, 2.2), (3.2, 2.2)]) {
        canvas
          ..save()
          ..translate(x, 5.6)
          ..scale(1, -1)
          ..drawPath(flamePath(Offset.zero, r), fillPaint(p.accent))
          ..drawPath(
            flamePath(const Offset(0, 0.6), r * 0.5),
            fillPaint(kMascotPaper),
          )
          ..restore();
      }
      boot(p.primary, -4.2);
      canvas.drawCircle(const Offset(0.4, -0.6), 1.5, fillPaint(p.accent));
      sole(const Color(0xFF64748B));
  }
}
