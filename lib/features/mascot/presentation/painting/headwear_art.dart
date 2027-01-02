import 'package:flutter/painting.dart';

import 'hero_hat_art.dart';
import 'hood_art.dart';
import 'hood_topper_art.dart';
import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';

void paintHeadwear(
  Canvas canvas,
  String key,
  MascotPalette p, {
  bool behind = false,
  HoodStyle hood = HoodStyle.controllers,
}) {
  // Every piece sits on the head, so nothing goes behind the body.
  if (behind) return;
  void draw() {
    if (paintHeroHat(canvas, key, p, hood)) return;
    if (paintHoodTopper(canvas, key, p)) return;
    // The rest was drawn around x = 49.
    canvas.translate(-1.7, 0);
    _classic(canvas, key, p, hood);
  }

  if (hood == HoodStyle.controllers) {
    // Hats tuck in behind the controller ears.
    clipped(canvas, MascotRegion.outsidePads, draw);
  } else {
    canvas.save();
    draw();
    canvas.restore();
  }
}

/// Hats that cover the top of the head. Tall hair lies flat under them.
bool hatFlattensHair(String? key) => const {
  'head_straw_wanderer',
  'head_mage_hat',
  'head_kabuto_crest',
  'head_artist_beret',
  'head_kitsune_mask',
  'head_straw_captain',
  'head_reindeer_hat',
  'head_trainer_cap',
  'head_surgeon_cap',
  'head_boar_mask',
}.contains(key);

void _classic(Canvas canvas, String key, MascotPalette p, HoodStyle hood) {
  switch (key) {
    case 'head_ribbon_band':
      _band(canvas, p.primary, hood);
      canvas.drawCircle(const Offset(49, 20.4), 2.2, fillPaint(p.accent));
    case 'head_shinobi_band':
      _band(canvas, p.primary, hood);
      sticker(
        canvas,
        roundedBox(const Rect.fromLTWH(39, 17.5, 20, 7.5), 2),
        p.accent,
        1.2,
      );
      canvas
        ..drawPath(starPath(const Offset(49, 21.2), 3, points: 4), _ink)
        ..drawCircle(const Offset(41.5, 21.2), 0.7, _ink)
        ..drawCircle(const Offset(56.5, 21.2), 0.7, _ink);
    case 'head_straw_wanderer':
      sticker(
        canvas,
        Path()
          ..moveTo(29, 17)
          ..quadraticBezierTo(33, 1, 49, 1)
          ..quadraticBezierTo(65, 1, 69, 17)
          ..close(),
        p.primary,
        1.6,
      );
      sticker(
        canvas,
        Path()
          ..moveTo(14, 18)
          ..quadraticBezierTo(49, 8, 84, 18)
          ..quadraticBezierTo(49, 27, 14, 18)
          ..close(),
        p.primary,
        1.6,
      );
      canvas.drawPath(
        Path()
          ..moveTo(30, 14)
          ..quadraticBezierTo(49, 18, 68, 14),
        strokePaint(p.accent, 3.4),
      );
    case 'head_kitsune_mask':
      _kitsune(canvas, p);
    case 'head_mage_hat':
      sticker(
        canvas,
        Path()
          ..moveTo(31, 18)
          ..quadraticBezierTo(42, 10, 46, 1)
          ..quadraticBezierTo(59, -1, 72, 8)
          ..quadraticBezierTo(60, 6, 59, 9)
          ..quadraticBezierTo(64, 13, 67, 18)
          ..close(),
        p.primary,
        1.6,
      );
      sticker(
        canvas,
        Path()..addOval(const Rect.fromLTWH(19, 13.5, 60, 9.5)),
        p.primary,
        1.6,
      );
      canvas
        ..drawLine(
          const Offset(33, 15),
          const Offset(65, 15),
          strokePaint(p.accent, 2.6),
        )
        ..drawPath(starPath(const Offset(50, 9), 4), fillPaint(p.accent));
    case 'head_sovereign_crown':
      sticker(
        canvas,
        polygon(const [
          Offset(36, 16),
          Offset(33, 3),
          Offset(42, 9),
          Offset(49, 0),
          Offset(56, 9),
          Offset(65, 3),
          Offset(62, 16),
        ]),
        p.primary,
        1.6,
      );
      for (final (at, r) in const [
        (Offset(49, 11.5), 2.6),
        (Offset(41, 12.5), 1.6),
        (Offset(57, 12.5), 1.6),
      ]) {
        sticker(canvas, circlePath(at, r), p.accent, 0.8);
      }
    case 'head_oni_horns':
      for (final side in const [-1.0, 1.0]) {
        final x = 49 + side * 7;
        sticker(
          canvas,
          Path()
            ..moveTo(x - side * 4, 17)
            ..quadraticBezierTo(x - side * 1, 7, x + side * 7, 1)
            ..quadraticBezierTo(x + side * 7, 10, x + side * 4, 17)
            ..quadraticBezierTo(x, 19, x - side * 4, 17)
            ..close(),
          p.primary,
          1.6,
        );
        canvas.drawLine(
          Offset(x - side * 1, 12),
          Offset(x + side * 4.5, 13),
          strokePaint(p.accent, 1.6),
        );
      }
    case 'head_blaze_hair':
      sticker(
        canvas,
        Path()
          ..moveTo(32, 20)
          ..quadraticBezierTo(33, 11, 27, 6)
          ..quadraticBezierTo(36, 7, 39, 10)
          ..quadraticBezierTo(39, 3, 36, -1)
          ..quadraticBezierTo(46, 1, 49, 7)
          ..quadraticBezierTo(52, 1, 62, -2)
          ..quadraticBezierTo(58, 4, 59, 10)
          ..quadraticBezierTo(64, 6, 73, 5)
          ..quadraticBezierTo(66, 12, 66, 20)
          ..quadraticBezierTo(61, 17, 58, 16)
          ..quadraticBezierTo(58, 21, 54, 25)
          ..quadraticBezierTo(53, 19, 49, 16)
          ..quadraticBezierTo(47, 20, 41, 23)
          ..quadraticBezierTo(43, 18, 41, 16)
          ..quadraticBezierTo(36, 17, 32, 20)
          ..close(),
        p.primary,
        1.6,
      );
      canvas.drawPath(
        Path()
          ..moveTo(44, 13)
          ..quadraticBezierTo(43, 8, 40, 5)
          ..moveTo(54, 13)
          ..quadraticBezierTo(55, 7, 59, 3),
        strokePaint(p.accent, 1.6),
      );
    case 'head_kabuto_crest':
      sticker(
        canvas,
        Path()
          ..moveTo(31, 18)
          ..quadraticBezierTo(49, 5, 67, 18)
          ..quadraticBezierTo(49, 14, 31, 18)
          ..close(),
        p.primary,
        1.6,
      );
      sticker(
        canvas,
        Path()
          ..moveTo(49, 16)
          ..quadraticBezierTo(33, 14, 30, 0)
          ..quadraticBezierTo(38, 10, 49, 9)
          ..quadraticBezierTo(60, 10, 68, 0)
          ..quadraticBezierTo(65, 14, 49, 16)
          ..close(),
        p.accent,
        1.4,
      );
      sticker(canvas, circlePath(const Offset(49, 13), 3), p.primary, 1);
    case 'head_spirit_halo':
      const ring = Rect.fromLTWH(32, 2, 34, 9);
      canvas
        ..drawOval(ring, strokePaint(p.primary.withValues(alpha: 0.35), 6))
        ..drawOval(ring, strokePaint(p.primary, 2.8))
        ..drawOval(ring, strokePaint(p.accent, 0.8));
      for (final at in const [Offset(28, 10), Offset(70, 10)]) {
        sticker(canvas, flamePath(at, 3.2), p.primary, 1);
      }
    default:
      sticker(canvas, flamePath(MascotAnchor.crown, 6), p.primary);
  }
}

Paint get _ink => fillPaint(kMascotInk);

/// A cloth band across the forehead, cut off by the hood's edge.
void _band(Canvas canvas, Color color, HoodStyle hood) =>
    clipped(canvas, hood.band.shift(const Offset(1.7, 0)), () {
      sticker(
        canvas,
        Path()
          ..moveTo(24, 21)
          ..quadraticBezierTo(49, 13, 74, 21)
          ..lineTo(74, 28)
          ..quadraticBezierTo(49, 20.5, 24, 28)
          ..close(),
        color,
        1.4,
      );
    });

/// Festival mask, pushed up and tilted on the forehead.
void _kitsune(Canvas canvas, MascotPalette p) {
  canvas
    ..save()
    ..translate(50, 10)
    ..rotate(0.16)
    ..scale(0.72);
  sticker(
    canvas,
    Path()
      ..moveTo(-13, -16)
      ..lineTo(-4, -9)
      ..lineTo(4, -9)
      ..lineTo(13, -16)
      ..lineTo(13, 0)
      ..quadraticBezierTo(8, 10, 0, 15)
      ..quadraticBezierTo(-8, 10, -13, 0)
      ..close(),
    p.primary,
    2.2,
  );
  final red = fillPaint(p.accent);
  for (final side in const [-1.0, 1.0]) {
    canvas
      ..drawPath(
        polygon([
          Offset(side * 11, -12),
          Offset(side * 6, -8),
          Offset(side * 11, -5),
        ]),
        red,
      )
      ..drawLine(
        Offset(side * 3, 0),
        Offset(side * 9, -2.5),
        strokePaint(kMascotInk, 2.2),
      );
  }
  canvas
    ..drawCircle(const Offset(0, -5), 2, red)
    ..drawCircle(const Offset(0, 8), 1.6, _ink)
    ..restore();
}
