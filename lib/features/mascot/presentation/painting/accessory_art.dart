import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';
import 'prop_art.dart';

const Color _wood = Color(0xFF9A6B3F);

/// Whether a prop sits in the raised paw, rather than on the back or by itself.
bool propNeedsPaw(String? key) =>
    key != null &&
    !const {
      'acc_bento_box',
      'acc_familiar_orb',
      'acc_talismans',
      'acc_katana_hilt',
      'acc_angel_wings',
      'acc_demon_wings',
      'acc_fox_tails',
      'acc_triple_blades',
      'acc_giant_cleaver',
      'acc_bamboo_box',
    }.contains(key);

void paintAccessory(
  Canvas canvas,
  String key,
  MascotPalette p, {
  bool behind = false,
}) {
  // Back-mounted gear is the only thing drawn under the body.
  if (behind) {
    if (key == 'acc_katana_hilt') {
      _katana(canvas, p);
    } else {
      paintBackGear(canvas, key, p);
    }
    return;
  }
  // Held things pass behind the fingers.
  clipped(canvas, MascotRegion.outsidePaw, () {
    if (!paintProp(canvas, key, p)) _classic(canvas, key, p);
  });
}

void _classic(Canvas canvas, String key, MascotPalette p) {
  const paw = MascotAnchor.wavingPaw;
  switch (key) {
    case 'acc_bento_box':
      sticker(
        canvas,
        roundedBox(const Rect.fromLTWH(7, 74, 24, 15), 4),
        p.primary,
        1.6,
      );
      sticker(
        canvas,
        roundedBox(const Rect.fromLTWH(5.5, 71, 27, 6), 3),
        p.accent,
        1.4,
      );
      canvas.drawLine(
        const Offset(19, 77),
        const Offset(19, 89),
        strokePaint(p.accent, 2.6),
      );
    case 'acc_paper_fan':
      const at = Offset(84, 29);
      canvas.drawLine(paw, at, strokePaint(kMascotInk, 3));
      sticker(canvas, circlePath(at, 11), p.primary, 1.6);
      for (var i = 0; i < 8; i++) {
        canvas.drawLine(
          at,
          at + Offset.fromDirection(i * math.pi / 4, 9),
          strokePaint(p.accent, 1),
        );
      }
      canvas.drawCircle(at, 2.8, fillPaint(p.accent));
    case 'acc_glow_sticks':
      for (final (to, color) in [
        (const Offset(94, 23), p.primary),
        (const Offset(72, 22), p.accent),
      ]) {
        canvas
          ..drawLine(paw, to, strokePaint(color.withValues(alpha: 0.4), 7))
          ..drawLine(paw, to, strokePaint(color, 3.6))
          ..drawLine(paw, to, strokePaint(kMascotPaper, 1.1));
      }
    case 'acc_familiar_orb':
      const at = Offset(84, 23);
      canvas
        ..drawCircle(at, 12, fillPaint(p.primary.withValues(alpha: 0.3)))
        ..drawOval(
          Rect.fromCenter(center: at, width: 25, height: 9),
          strokePaint(p.accent, 1.4),
        );
      sticker(canvas, circlePath(at, 7), p.primary, 1.4);
      canvas.drawCircle(
        at + const Offset(-2.2, -2.2),
        2,
        fillPaint(kMascotPaper),
      );
    case 'acc_spirit_blade':
      canvas
        ..save()
        ..translate(84, 27)
        ..rotate(0.16);
      canvas.drawLine(
        const Offset(0, -22),
        const Offset(0, 6),
        strokePaint(p.accent.withValues(alpha: 0.4), 9),
      );
      sticker(
        canvas,
        polygon(const [
          Offset(0, -26),
          Offset(3, -19),
          Offset(3, 6),
          Offset(-3, 6),
          Offset(-3, -19),
        ]),
        p.primary,
        1.4,
      );
      sticker(
        canvas,
        roundedBox(const Rect.fromLTWH(-7.5, 6, 15, 4), 2),
        p.accent,
        1.4,
      );
      sticker(
        canvas,
        roundedBox(const Rect.fromLTWH(-2.4, 10, 4.8, 9), 2),
        p.accent,
        1.4,
      );
      canvas.restore();
    case 'acc_katana_hilt':
      // The strap across the chest holds the sheath in place.
      final strap = Path()
        ..moveTo(33, 53)
        ..quadraticBezierTo(48, 66, 66, 74);
      canvas
        ..drawPath(strap, strokePaint(kMascotInk, 4))
        ..drawPath(strap, strokePaint(p.accent, 2.4));
    case 'acc_scroll':
      sticker(
        canvas,
        roundedBox(const Rect.fromLTWH(9, 72, 23, 13), 2),
        p.primary,
        1.4,
      );
      for (final x in const [7.0, 29.0]) {
        sticker(
          canvas,
          roundedBox(Rect.fromLTWH(x, 69.5, 5, 18), 2.5),
          _wood,
          1.4,
        );
      }
      canvas.drawLine(
        const Offset(20, 72),
        const Offset(20, 85),
        strokePaint(p.accent, 3),
      );
    case 'acc_ramen_bowl':
      for (final x in const [13.0, 20.0, 27.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(x, 70)
            ..quadraticBezierTo(x - 3, 66, x, 63)
            ..quadraticBezierTo(x + 3, 60, x, 57),
          strokePaint(kMascotInk.withValues(alpha: 0.35), 1.4),
        );
      }
      canvas
        ..drawLine(
          const Offset(22, 75),
          const Offset(36, 61),
          strokePaint(_wood, 1.8),
        )
        ..drawLine(
          const Offset(26, 76),
          const Offset(38, 66),
          strokePaint(_wood, 1.8),
        );
      sticker(
        canvas,
        Path()
          ..moveTo(6, 74)
          ..lineTo(34, 74)
          ..quadraticBezierTo(33, 89, 20, 89)
          ..quadraticBezierTo(7, 89, 6, 74)
          ..close(),
        p.primary,
        1.6,
      );
      sticker(
        canvas,
        Path()..addOval(const Rect.fromLTWH(6, 70, 28, 8)),
        p.accent,
        1.4,
      );
      sticker(canvas, circlePath(const Offset(14, 73.5), 3), kMascotPaper, 0.8);
      canvas.drawCircle(const Offset(14, 73.5), 1, fillPaint(p.primary));
    case 'acc_boba_cup':
      canvas.drawLine(
        const Offset(84, 33),
        const Offset(88, 22),
        strokePaint(p.accent, 2.8),
      );
      sticker(
        canvas,
        polygon(const [
          Offset(73, 34),
          Offset(91, 34),
          Offset(88, 56),
          Offset(76, 56),
        ]),
        p.primary,
        1.6,
      );
      sticker(
        canvas,
        roundedBox(const Rect.fromLTWH(71.5, 31, 21, 4.5), 2),
        kMascotPaper,
        1.2,
      );
      for (final at in const [
        Offset(79, 52),
        Offset(84, 53),
        Offset(82, 49),
        Offset(86, 49),
      ]) {
        canvas.drawCircle(at, 1.8, fillPaint(kMascotInk));
      }
    case 'acc_talismans':
      for (final (at, angle) in const [
        (Offset(10, 36), -0.3),
        (Offset(13, 68), 0.2),
        (Offset(88, 60), -0.15),
        (Offset(87, 24), 0.35),
      ]) {
        canvas
          ..save()
          ..translate(at.dx, at.dy)
          ..rotate(angle);
        sticker(
          canvas,
          roundedBox(const Rect.fromLTWH(-4, -9, 8, 18), 1),
          p.primary,
          1.2,
        );
        canvas
          ..drawCircle(const Offset(0, -5), 1.6, fillPaint(p.accent))
          ..drawPath(
            Path()
              ..moveTo(-2, -1)
              ..lineTo(2, -1)
              ..moveTo(0, -1)
              ..lineTo(0, 6)
              ..moveTo(-2, 2)
              ..lineTo(2, 4),
            strokePaint(p.accent, 1),
          )
          ..restore();
      }
    default:
      for (final (at, r) in const [
        (Offset(86, 62), 6.0),
        (Offset(13, 68), 4.0),
        (Offset(84, 76), 3.0),
      ]) {
        sticker(canvas, starPath(at, r, points: 4), p.primary, 1.2);
      }
  }
}

/// Hilt rising over the shoulder, sheath tip out past the opposite hip.
void _katana(Canvas canvas, MascotPalette p) {
  canvas
    ..save()
    ..translate(48, 66)
    ..rotate(-1.02);
  sticker(
    canvas,
    roundedBox(const Rect.fromLTWH(-3.5, -25, 7, 59), 3),
    p.primary,
    1.6,
  );
  sticker(
    canvas,
    roundedBox(const Rect.fromLTWH(-2.8, -50, 5.6, 24), 2),
    p.accent,
    1.6,
  );
  for (var y = -46.0; y < -28; y += 4.5) {
    canvas.drawPath(
      polygon([
        Offset(0, y - 2),
        Offset(2.2, y),
        Offset(0, y + 2),
        Offset(-2.2, y),
      ]),
      fillPaint(p.primary),
    );
  }
  sticker(
    canvas,
    roundedBox(const Rect.fromLTWH(-7, -28, 14, 4), 2),
    p.accent,
    1.4,
  );
  canvas.restore();
}
