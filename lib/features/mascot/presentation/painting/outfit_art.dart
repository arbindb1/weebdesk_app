import 'package:flutter/painting.dart';

import 'mascot_brush.dart';
import 'mascot_palette.dart';

/// Pieces worn over the garment: scarves, collars and badges. The garment
/// itself is `paintCloth`.
void paintOutfit(
  Canvas canvas,
  String key,
  MascotPalette p, {
  bool behind = false,
}) {
  canvas
    ..save()
    // These pieces were drawn around x = 49.
    ..translate(-1.7, 0);
  if (behind) {
    _behindBody(canvas, key, p);
  } else {
    _front(canvas, key, p);
  }
  canvas.restore();
}

void _front(Canvas canvas, String key, MascotPalette p) {
  switch (key) {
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
    case 'outfit_vanguard_coat' || 'outfit_star_knight':
      for (final side in const [-1.0, 1.0]) {
        sticker(
          canvas,
          Path()
            ..moveTo(49 + side * 11, 59)
            ..quadraticBezierTo(49 + side * 13, 52, 49 + side * 21, 55)
            ..quadraticBezierTo(49 + side * 25, 58, 49 + side * 24, 63)
            ..quadraticBezierTo(49 + side * 17, 58, 49 + side * 11, 59)
            ..close(),
          p.accent,
          1.3,
        );
      }
    case 'outfit_sailor_uniform':
      for (final side in const [-1.0, 1.0]) {
        sticker(
          canvas,
          Path()
            ..moveTo(49, 64)
            ..quadraticBezierTo(49 + side * 9, 57, 49 + side * 9.5, 63)
            ..quadraticBezierTo(49 + side * 10, 70, 49, 64)
            ..close(),
          p.accent,
          1.2,
        );
        sticker(
          canvas,
          polygon([
            const Offset(49, 64),
            Offset(49 + side * 2, 65),
            Offset(49 + side * 6, 74),
            Offset(49 + side * 2, 73),
          ]),
          p.accent,
          1.1,
        );
      }
      sticker(canvas, circlePath(const Offset(49, 64), 1.9), p.accent, 1.1);
    case 'outfit_crimson_cloud' || 'outfit_sorcerer_uniform':
      // A stand-up collar, high enough to hide a smirk.
      final tall = key == 'outfit_crimson_cloud' ? 0.0 : 3.0;
      for (final side in const [-1.0, 1.0]) {
        final flap = Path()
          ..moveTo(49 + side * 1, 61)
          ..quadraticBezierTo(49 + side * 15, 57, 49 + side * 23, 43 + tall)
          ..quadraticBezierTo(49 + side * 24, 57, 49 + side * 14, 64)
          ..quadraticBezierTo(49 + side * 6, 67, 49 + side * 1, 61)
          ..close();
        sticker(canvas, flap, p.primary, 1.5);
        if (tall == 0) {
          canvas.drawPath(
            Path()
              ..moveTo(49 + side * 3, 61.4)
              ..quadraticBezierTo(49 + side * 15, 58.4, 49 + side * 21.6, 47),
            strokePaint(p.accent, 1.2),
          );
        }
      }
    case 'outfit_scout_harness':
      // The cape is tied at the throat, its collar turned down.
      for (final side in const [-1.0, 1.0]) {
        sticker(
          canvas,
          Path()
            ..moveTo(49, 57)
            ..quadraticBezierTo(49 + side * 12, 57, 49 + side * 20, 50)
            ..quadraticBezierTo(49 + side * 24, 58, 49 + side * 20, 63)
            ..quadraticBezierTo(49 + side * 9, 64, 49, 57)
            ..close(),
          _capeColor(key, p),
          1.4,
        );
      }
      _clasp(canvas, p.accent);
    case 'outfit_warrior_armor':
      // Wide shoulder guards.
      for (final side in const [-1.0, 1.0]) {
        sticker(
          canvas,
          Path()
            ..moveTo(49 + side * 9, 56)
            ..quadraticBezierTo(49 + side * 21, 51, 49 + side * 32, 56)
            ..lineTo(49 + side * 29, 63)
            ..quadraticBezierTo(49 + side * 18, 59, 49 + side * 10, 62)
            ..close(),
          p.accent,
          1.4,
        );
      }
    case 'outfit_neko_onesie':
      sticker(canvas, circlePath(const Offset(49, 59.5), 3), p.accent, 1.2);
      canvas
        ..drawLine(
          const Offset(46.4, 59),
          const Offset(51.6, 59),
          strokePaint(kMascotInk, 0.8),
        )
        ..drawCircle(const Offset(49, 60.6), 0.7, fillPaint(kMascotInk));
  }
}

/// Hoods up or down, these capes hang from the neck.
Color _capeColor(String key, MascotPalette p) => switch (key) {
  'outfit_star_knight' => p.accent,
  'outfit_scout_harness' => const Color(0xFF3F6B4A),
  _ => p.primary,
};

/// Capes, cloaks and tails that hang behind the mascot.
void _behindBody(Canvas canvas, String key, MascotPalette p) {
  if (key == 'outfit_dragon_onesie' || key == 'outfit_neko_onesie') {
    final tail = Path()
      ..moveTo(62, 78)
      ..cubicTo(78, 92, 93, 86, 88, 68)
      ..cubicTo(86, 78, 76, 78, 66, 68)
      ..close();
    sticker(canvas, tail, p.primary, 1.5);
    return;
  }
  if (key == 'outfit_moon_guardian') {
    // The big bow at the back, seen on both sides.
    for (final side in const [-1.0, 1.0]) {
      sticker(
        canvas,
        Path()
          ..moveTo(49 + side * 14, 72)
          ..quadraticBezierTo(49 + side * 32, 60, 49 + side * 35, 72)
          ..quadraticBezierTo(49 + side * 34, 84, 49 + side * 14, 76)
          ..close(),
        const Color(0xFFEF4444),
        1.4,
      );
    }
    return;
  }
  final spread = switch (key) {
    'outfit_shadow_cloak' => 33.0,
    'outfit_royal_cape' => 40.0,
    'outfit_star_knight' => 38.0,
    'outfit_scout_harness' => 36.0,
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
  sticker(canvas, cape, _capeColor(key, p), 1.6);
  if (key == 'outfit_royal_cape') {
    canvas.drawPath(cape, strokePaint(p.accent, 1.2));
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
