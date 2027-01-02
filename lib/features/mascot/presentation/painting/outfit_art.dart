import 'package:flutter/painting.dart';

import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';

void paintOutfit(
  Canvas canvas,
  String key,
  MascotPalette p, {
  bool behind = false,
}) {
  if (behind) return _behindBody(canvas, key, p);
  switch (key) {
    case 'outfit_recruit_tunic':
      _cloth(canvas, p.primary, () {
        canvas
          ..drawPath(
            polygon(const [Offset(40, 50), Offset(58, 50), Offset(49, 64)]),
            fillPaint(p.accent),
          )
          ..drawRect(const Rect.fromLTWH(0, 71, 100, 4.5), fillPaint(p.accent));
      });
      sticker(
        canvas,
        roundedBox(const Rect.fromLTWH(45.5, 70.5, 7, 5.5), 1.2),
        p.primary,
        1,
      );
    case 'outfit_academy_blazer':
      _cloth(canvas, p.primary, () {
        canvas.drawPath(
          polygon(const [Offset(39, 49), Offset(59, 49), Offset(49, 72)]),
          fillPaint(p.accent),
        );
        sticker(
          canvas,
          polygon(const [
            Offset(46.8, 55),
            Offset(51.2, 55),
            Offset(52.6, 67),
            Offset(49, 71),
            Offset(45.4, 67),
          ]),
          const Color(0xFFDC2626),
          1,
        );
        for (final y in const [74.0, 79.0]) {
          canvas.drawCircle(Offset(53, y), 1.3, fillPaint(p.accent));
        }
      });
    case 'outfit_flame_haori':
      _haori(canvas, p);
    case 'outfit_star_idol':
      _cloth(canvas, p.primary, () {
        for (var x = 30.0; x < 72; x += 8) {
          canvas.drawCircle(Offset(x, 84.5), 4.6, fillPaint(kMascotPaper));
        }
      });
      sticker(canvas, starPath(const Offset(49, 67), 8), p.accent, 1.4);
    case 'outfit_vanguard_coat':
      _cloth(canvas, p.primary, () {
        canvas.drawRect(
          const Rect.fromLTWH(46, 48, 6, 40),
          fillPaint(kMascotInk),
        );
        for (final x in const [45.0, 53.0]) {
          canvas.drawLine(
            Offset(x, 52),
            Offset(x, 86),
            strokePaint(p.accent, 1.6),
          );
        }
        for (final x in const [39.0, 59.0]) {
          for (final y in const [64.0, 72.0]) {
            canvas.drawCircle(Offset(x, y), 1.6, fillPaint(p.accent));
          }
        }
      });
      for (final side in const [-1.0, 1.0]) {
        sticker(
          canvas,
          roundedBox(
            Rect.fromCenter(
              center: Offset(49 + side * 17, 55),
              width: 12,
              height: 5.5,
            ),
            2.5,
          ),
          p.accent,
          1.4,
        );
      }
    case 'outfit_red_scarf':
      // The loose end first, so the wrap overlaps its knot.
      sticker(
        canvas,
        polygon(const [
          Offset(37, 53),
          Offset(46, 55),
          Offset(42, 73),
          Offset(37, 69),
          Offset(32, 72),
        ]),
        p.primary,
        1.4,
      );
      _wrap(canvas, p.primary);
      canvas.drawPath(
        Path()
          ..moveTo(34, 52)
          ..quadraticBezierTo(49, 58, 64, 52),
        strokePaint(p.accent, 1.4),
      );
    case 'outfit_shadow_cloak':
      for (final side in const [-1.0, 1.0]) {
        sticker(
          canvas,
          Path()
            ..moveTo(49 + side * 3, 55)
            ..quadraticBezierTo(49 + side * 16, 52, 49 + side * 24, 38)
            ..quadraticBezierTo(49 + side * 25, 55, 49 + side * 17, 63)
            ..close(),
          p.primary,
          1.6,
        );
        canvas.drawLine(
          Offset(49 + side * 7, 56),
          Offset(49 + side * 21, 46),
          strokePaint(p.accent, 1.4),
        );
      }
      _clasp(canvas, p.accent);
    case 'outfit_sakura_kimono':
      _cloth(canvas, p.primary, () {
        final collar = strokePaint(p.accent, 3.6);
        canvas
          ..drawLine(const Offset(62, 49), const Offset(38, 72), collar)
          ..drawLine(const Offset(36, 49), const Offset(49, 62), collar)
          ..drawRect(const Rect.fromLTWH(0, 68, 100, 8), fillPaint(p.accent));
        for (final at in const [
          Offset(37, 60),
          Offset(61, 62),
          Offset(58, 80),
          Offset(36, 80),
        ]) {
          canvas
            ..drawPath(starPath(at, 2.8), fillPaint(kMascotPaper))
            ..drawCircle(at, 0.8, fillPaint(p.accent));
        }
      });
    case 'outfit_mesh_scarf':
      final guard = Path()
        ..moveTo(33, 48)
        ..quadraticBezierTo(49, 57, 65, 48)
        ..quadraticBezierTo(64, 62, 49, 69)
        ..quadraticBezierTo(34, 62, 33, 48)
        ..close();
      canvas
        ..save()
        ..clipPath(guard)
        ..drawPath(guard, fillPaint(p.primary));
      final mesh = strokePaint(p.accent, 0.7);
      for (var x = 20.0; x < 90; x += 4.5) {
        canvas
          ..drawLine(Offset(x, 45), Offset(x - 25, 70), mesh)
          ..drawLine(Offset(x - 25, 45), Offset(x, 70), mesh);
      }
      canvas
        ..restore()
        ..drawPath(guard, strokePaint(kMascotInk, 1.6));
      _wrap(canvas, p.primary);
    case 'outfit_royal_cape':
      // An ermine roll: white fur with dark tails.
      _wrap(canvas, kMascotPaper);
      for (final at in const [
        Offset(37, 53),
        Offset(43, 57),
        Offset(55, 57),
        Offset(61, 53),
      ]) {
        canvas.drawPath(flamePath(at, 1.1), fillPaint(kMascotInk));
      }
      canvas.drawPath(
        Path()
          ..moveTo(36, 56)
          ..quadraticBezierTo(49, 66, 62, 56),
        strokePaint(p.accent, 1.8),
      );
      _clasp(canvas, p.accent);
    case 'outfit_battle_collar':
      for (final side in const [-1.0, 1.0]) {
        sticker(
          canvas,
          polygon([
            Offset(49 + side * 2, 55),
            Offset(49 + side * 29, 39),
            Offset(49 + side * 22, 52),
            Offset(49 + side * 33, 56),
            Offset(49 + side * 18, 62),
            Offset(49 + side * 8, 67),
          ]),
          p.primary,
          1.6,
        );
        canvas.drawLine(
          Offset(49 + side * 6, 58),
          Offset(49 + side * 23, 47),
          strokePaint(p.accent, 2),
        );
      }
      _clasp(canvas, p.accent);
    default:
      _cloth(
        canvas,
        p.primary,
        () => canvas.drawRect(
          const Rect.fromLTWH(0, 71, 100, 5),
          fillPaint(p.accent),
        ),
      );
  }
}

/// Capes and cloaks that hang behind the mascot.
void _behindBody(Canvas canvas, String key, MascotPalette p) {
  final spread = switch (key) {
    'outfit_shadow_cloak' => 33.0,
    'outfit_royal_cape' => 40.0,
    'outfit_vanguard_coat' => 30.0,
    _ => 0.0,
  };
  if (spread == 0) return;
  final cape = Path()
    ..moveTo(34, 50)
    ..lineTo(64, 50)
    ..quadraticBezierTo(49 + spread * 0.8, 62, 49 + spread, 90)
    ..quadraticBezierTo(49 + spread * 0.5, 84, 49 + spread * 0.33, 91)
    ..quadraticBezierTo(49, 84, 49 - spread * 0.33, 91)
    ..quadraticBezierTo(49 - spread * 0.5, 84, 49 - spread, 90)
    ..quadraticBezierTo(49 - spread * 0.8, 62, 34, 50)
    ..close();
  sticker(canvas, cape, p.primary, 1.6);
  if (key == 'outfit_royal_cape') {
    canvas.drawPath(cape, strokePaint(p.accent, 1.2));
  }
}

/// Fills the torso, lets [detail] draw inside it, then outlines it.
void _cloth(Canvas canvas, Color color, void Function() detail) {
  final torso = MascotAnchor.torso();
  canvas
    ..save()
    ..clipPath(torso)
    ..drawPath(torso, fillPaint(color));
  detail();
  canvas
    ..restore()
    ..drawPath(torso, strokePaint(kMascotInk, 1.6));
}

/// Two open panels, so the hoodie shows down the middle.
void _haori(Canvas canvas, MascotPalette p) {
  for (final side in const [-1.0, 1.0]) {
    final panel = Path()
      ..moveTo(49 + side * 10, 50)
      ..quadraticBezierTo(49 + side * 21, 55, 49 + side * 21, 68)
      ..lineTo(49 + side * 23, 85)
      ..lineTo(49 + side * 7, 87)
      ..close();
    canvas
      ..save()
      ..clipPath(panel)
      ..drawPath(panel, fillPaint(p.primary));
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 16; col++) {
        if ((row + col).isEven) {
          canvas.drawRect(
            Rect.fromLTWH(19 + col * 4.0, 76 + row * 4.0, 4, 4),
            fillPaint(p.accent),
          );
        }
      }
    }
    canvas
      ..restore()
      ..drawPath(panel, strokePaint(kMascotInk, 1.6))
      ..drawLine(
        Offset(49 + side * 10, 51),
        Offset(49 + side * 7, 86),
        strokePaint(p.accent, 2.8),
      );
  }
}

/// A thick roll of cloth round the neck, below the chin.
void _wrap(Canvas canvas, Color color) => sticker(
  canvas,
  Path()
    ..moveTo(32, 47)
    ..quadraticBezierTo(49, 56, 66, 47)
    ..quadraticBezierTo(70, 53, 64, 56)
    ..quadraticBezierTo(49, 64, 34, 56)
    ..quadraticBezierTo(28, 53, 32, 47)
    ..close(),
  color,
  1.6,
);

void _clasp(Canvas canvas, Color color) =>
    sticker(canvas, circlePath(const Offset(49, 56), 3.4), color, 1.2);
