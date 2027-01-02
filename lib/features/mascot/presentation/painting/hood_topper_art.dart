import 'package:flutter/painting.dart';

import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';

const double _x = MascotAnchor.midline;

/// Where the middle of the hood's front rim is, [dx] units from the centre.
Offset _rim(double dx) => Offset(_x + dx, 9.2 + 0.042 * dx * dx);

/// Headgear that sits on the hood. False for a key drawn elsewhere.
bool paintHoodTopper(Canvas canvas, String key, MascotPalette p) {
  switch (key) {
    case 'head_flower_crown':
      for (final dx in const [-17.0, -12.5, 12.5, 17.0, -6.5, 6.5, 0.0]) {
        final at = _rim(dx);
        for (final side in const [-1.0, 1.0]) {
          sticker(
            canvas,
            Path()..addOval(
              Rect.fromCenter(
                center: at + Offset(side * 3.4, 1.6),
                width: 4.4,
                height: 2.4,
              ),
            ),
            const Color(0xFF65A30D),
            0.7,
          );
        }
        final r = dx == 0 ? 4.4 : 3.5;
        for (var i = 0; i < 5; i++) {
          sticker(
            canvas,
            circlePath(
              at + Offset.fromDirection(i * 1.2566 - 1.57, r * 0.62),
              r * 0.46,
            ),
            p.primary,
            0.7,
          );
        }
        canvas.drawCircle(at, r * 0.42, fillPaint(p.accent));
      }
    case 'head_frill_band':
      for (var dx = -14.0; dx <= 14; dx += 4) {
        sticker(
          canvas,
          circlePath(_rim(dx) - const Offset(0, 2), 2.9),
          p.primary,
          0.9,
        );
      }
      final band = Path()..moveTo(_rim(-16).dx, _rim(-16).dy + 1);
      for (var dx = -15.0; dx <= 16; dx++) {
        band.lineTo(_rim(dx).dx, _rim(dx).dy + 1);
      }
      canvas
        ..drawPath(band, strokePaint(kMascotInk, 4))
        ..drawPath(band, strokePaint(p.accent, 2.6));
    case 'head_pilot_goggles':
      final strap = Path()..moveTo(_rim(-15).dx, _rim(-15).dy);
      for (var dx = -14.0; dx <= 15; dx++) {
        strap.lineTo(_rim(dx).dx, _rim(dx).dy);
      }
      canvas
        ..drawPath(strap, strokePaint(kMascotInk, 5))
        ..drawPath(strap, strokePaint(p.primary, 3.4));
      for (final side in const [-1.0, 1.0]) {
        final at = Offset(_x + side * 6, 9.6);
        sticker(canvas, circlePath(at, 5.4), p.primary, 1.2);
        sticker(canvas, circlePath(at, 3.9), p.accent, 0.9);
        canvas.drawLine(
          at + const Offset(-2.2, 0.4),
          at + const Offset(0.4, -2.2),
          strokePaint(kMascotPaper, 1.1),
        );
      }
    case 'head_headphones':
      final arc = Path()
        ..moveTo(20.5, 34)
        ..cubicTo(18, -4, 76.6, -4, 74.1, 34);
      canvas
        ..drawPath(arc, strokePaint(kMascotInk, 5.6))
        ..drawPath(arc, strokePaint(p.primary, 3.6));
      for (final x in const [20.5, 74.1]) {
        sticker(
          canvas,
          roundedBox(
            Rect.fromCenter(center: Offset(x, 37), width: 8.4, height: 14),
            4,
          ),
          p.primary,
          1.4,
        );
        sticker(
          canvas,
          roundedBox(
            Rect.fromCenter(center: Offset(x, 37), width: 4, height: 8),
            2,
          ),
          p.accent,
          0.9,
        );
      }
    case 'head_lucky_leaf':
      canvas.drawLine(
        const Offset(_x, 8),
        const Offset(_x + 1, 3.4),
        strokePaint(kMascotInk, 1.6),
      );
      for (final side in const [-1.0, 1.0]) {
        sticker(
          canvas,
          Path()
            ..moveTo(_x + 1, 3.8)
            ..quadraticBezierTo(_x + side * 6, -4.6, _x + side * 13, 0.6)
            ..quadraticBezierTo(_x + side * 8, 7.4, _x + 1, 3.8)
            ..close(),
          p.primary,
          1.2,
        );
        canvas.drawLine(
          Offset(_x + side * 2.6, 3.2),
          Offset(_x + side * 9.4, 1.2),
          strokePaint(p.accent, 0.8),
        );
      }
    case 'head_moon_tiara':
      // Worn on the forehead, under the hood's edge.
      clipped(canvas, MascotRegion.face, () {
        final wire = Path()
          ..moveTo(26, 25)
          ..quadraticBezierTo(38, 17.5, _x, 21.5)
          ..quadraticBezierTo(56.6, 17.5, 69, 25);
        canvas
          ..drawPath(wire, strokePaint(kMascotInk, 2.8))
          ..drawPath(wire, strokePaint(p.primary, 1.6));
      });
      sticker(
        canvas,
        Path()
          ..moveTo(_x - 3.6, 15.4)
          ..quadraticBezierTo(_x, 21, _x + 3.6, 15.4)
          ..quadraticBezierTo(_x + 3.4, 23.4, _x, 23.4)
          ..quadraticBezierTo(_x - 3.4, 23.4, _x - 3.6, 15.4)
          ..close(),
        p.primary,
        1,
      );
      canvas.drawCircle(const Offset(_x, 20.9), 1.2, fillPaint(p.accent));
    case 'head_dragon_horns':
      for (final side in const [-1.0, 1.0]) {
        sticker(
          canvas,
          Path()
            ..moveTo(_x + side * 3, 9)
            ..quadraticBezierTo(_x + side * 4, 0, _x + side * 1.6, -4)
            ..quadraticBezierTo(_x + side * 11, -2.6, _x + side * 10.4, 9)
            ..quadraticBezierTo(_x + side * 6.6, 11.4, _x + side * 3, 9)
            ..close(),
          p.primary,
          1.3,
        );
        for (final y in const [5.6, 2.2]) {
          canvas.drawLine(
            Offset(_x + side * 4.6, y),
            Offset(_x + side * 8.6, y + 0.8),
            strokePaint(p.accent, 0.9),
          );
        }
      }
    case 'head_tiny_tophat':
      canvas
        ..save()
        ..translate(_x + 4, 6.6)
        ..rotate(0.2);
      sticker(
        canvas,
        roundedBox(const Rect.fromLTRB(-5.6, -11, 5.6, 1), 1.4),
        p.primary,
        1.3,
      );
      canvas.drawRect(
        const Rect.fromLTRB(-5, -3.6, 5, -0.6),
        fillPaint(p.accent),
      );
      sticker(
        canvas,
        Path()..addOval(const Rect.fromLTRB(-9.4, -1.4, 9.4, 3)),
        p.primary,
        1.3,
      );
      canvas.restore();
    case 'head_artist_beret':
      sticker(
        canvas,
        Path()
          ..moveTo(_x - 13, 9)
          ..cubicTo(_x - 19, -3, _x + 8, -7, _x + 14, 3)
          ..cubicTo(_x + 16, 8, _x + 8, 9.4, _x + 3, 8.6)
          ..quadraticBezierTo(_x - 6, 7.6, _x - 13, 9)
          ..close(),
        p.primary,
        1.4,
      );
      canvas
        ..drawLine(
          const Offset(_x - 2, -3),
          const Offset(_x - 1, -5.6),
          strokePaint(kMascotInk, 1.8),
        )
        ..drawPath(
          Path()
            ..moveTo(_x - 9, 3.4)
            ..quadraticBezierTo(_x - 6, -0.6, _x, -0.6),
          strokePaint(p.accent, 1.4),
        );
    case 'head_mochi_slime':
      sticker(
        canvas,
        Path()
          ..moveTo(_x - 9.6, 7.4)
          ..cubicTo(_x - 10.4, -1.6, _x - 3.6, -3.4, _x, -5.6)
          ..cubicTo(_x + 3.6, -3.4, _x + 10.4, -1.6, _x + 9.6, 7.4)
          ..quadraticBezierTo(_x, 10, _x - 9.6, 7.4)
          ..close(),
        p.primary,
        1.4,
      );
      canvas
        ..drawOval(
          const Rect.fromLTWH(_x - 6.6, -1.2, 3.6, 2.2),
          fillPaint(kMascotPaper),
        )
        ..drawCircle(const Offset(_x - 3.2, 3.4), 1, fillPaint(kMascotInk))
        ..drawCircle(const Offset(_x + 3.2, 3.4), 1, fillPaint(kMascotInk))
        ..drawPath(
          Path()
            ..moveTo(_x - 1.5, 4.4)
            ..quadraticBezierTo(_x, 6, _x + 1.5, 4.4),
          strokePaint(kMascotInk, 0.8),
        );
      for (final dx in const [-5.4, 5.4]) {
        canvas.drawCircle(Offset(_x + dx, 5), 1.1, fillPaint(p.accent));
      }
    default:
      return false;
  }
  return true;
}
