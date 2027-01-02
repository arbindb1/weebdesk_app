import 'package:flutter/painting.dart';

import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';

/// Hair fills the top of the hood opening and is clipped to it, so the fringe
/// always sits under the hood's edge.
void paintHair(
  Canvas canvas,
  String key,
  MascotPalette p, {
  bool behind = false,
}) {
  if (behind) return _behindBody(canvas, key, p);
  final split = key == 'hair_split_dye';
  clipped(canvas, MascotRegion.face, () {
    final fringe = _fringe(key);
    // A soft shadow on the skin gives the fringe depth.
    canvas
      ..drawPath(
        fringe.shift(const Offset(0, 1.5)),
        fillPaint(const Color(0x40A0485A)),
      )
      ..drawPath(fringe, fillPaint(p.primary));
    if (split) {
      clipped(
        canvas,
        fringe,
        () => canvas.drawRect(
          const Rect.fromLTRB(MascotAnchor.midline, 0, 80, 60),
          fillPaint(p.accent),
        ),
      );
    }
    clipped(canvas, fringe, () {
      // The hood's shadow along the top, then the shine band.
      canvas
        ..drawPath(
          MascotRegion.face,
          strokePaint(kMascotInk.withValues(alpha: 0.18), 3.4),
        )
        ..drawPath(
          Path()
            ..moveTo(33, 24)
            ..quadraticBezierTo(MascotAnchor.midline, 14.5, 62, 23.5),
          strokePaint(
            (split ? kMascotPaper : p.accent).withValues(alpha: 0.75),
            1.5,
          ),
        );
    });
    canvas.drawPath(fringe, strokePaint(kMascotInk, 1.3));
    for (final (from, to) in _strands(key)) {
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..quadraticBezierTo(to.dx, (from.dy + to.dy) / 2, to.dx, to.dy),
        strokePaint(kMascotInk.withValues(alpha: 0.55), 0.7),
      );
    }
  });
  if (key == 'hair_ahoge_fluff') {
    // The one strand nobody can flatten, out over the hood's edge.
    sticker(
      canvas,
      Path()
        ..moveTo(45.4, 16)
        ..quadraticBezierTo(43, 5, 54, 3.5)
        ..quadraticBezierTo(48, 7.5, 49, 16)
        ..close(),
      p.primary,
      1.2,
    );
  }
}

/// A fringe from alternating valleys and tips, right to left. Strands leave
/// the roots wide and end in a point.
Path _points(List<Offset> pts) {
  final path = Path()
    ..moveTo(18, 0)
    ..lineTo(78, 0)
    ..lineTo(78, pts.first.dy)
    ..lineTo(pts.first.dx, pts.first.dy);
  for (var i = 1; i < pts.length; i++) {
    final from = pts[i - 1], to = pts[i];
    final tip = from.dy > to.dy ? from : to;
    path.quadraticBezierTo(tip.dx, (from.dy + to.dy) / 2, to.dx, to.dy);
  }
  return path
    ..lineTo(18, pts.last.dy)
    ..close();
}

Path _fringe(String key) => switch (key) {
  'hair_hero_spikes' => _points(const [
    Offset(66, 36),
    Offset(61, 21),
    Offset(57.5, 30),
    Offset(54, 20),
    Offset(48.5, 30.5),
    Offset(45, 20),
    Offset(39.5, 29.5),
    Offset(35, 21),
    Offset(29, 36),
  ]),
  'hair_silver_sweep' => _points(const [
    Offset(66, 40),
    Offset(63, 24),
    Offset(60, 32),
    Offset(56, 19),
    Offset(41, 31),
    Offset(39, 24),
    Offset(33, 38),
    Offset(33, 29),
    Offset(28.5, 42),
  ]),
  'hair_flame_crest' => _points(const [
    Offset(66, 31),
    Offset(62, 20),
    Offset(60, 26),
    Offset(55, 17),
    Offset(51, 24),
    Offset(47.3, 16.5),
    Offset(43, 24),
    Offset(39, 17),
    Offset(35, 26),
    Offset(33, 20),
    Offset(28.5, 31),
  ]),
  'hair_golden_upsweep' => _points(const [
    Offset(66, 30),
    Offset(59, 18),
    Offset(53, 21.5),
    Offset(50, 16.5),
    Offset(49, 29),
    Offset(44, 17),
    Offset(37, 21),
    Offset(34, 19),
    Offset(28.5, 30),
  ]),
  'hair_split_dye' => _points(const [
    Offset(66, 40),
    Offset(62.5, 23),
    Offset(58.5, 29.5),
    Offset(54.5, 20),
    Offset(51, 28),
    Offset(47.3, 16),
    Offset(43.5, 28),
    Offset(40, 20),
    Offset(36, 29.5),
    Offset(32, 23),
    Offset(28.5, 40),
  ]),
  // Blunt fringe with long straight sides.
  'hair_hime_cut' =>
    Path()
      ..moveTo(18, 0)
      ..lineTo(78, 0)
      ..lineTo(78, 47)
      ..lineTo(61.8, 47)
      ..quadraticBezierTo(63.4, 36, 61.6, 25.4)
      ..quadraticBezierTo(47.3, 22.4, 33, 25.8)
      ..quadraticBezierTo(31.2, 36, 32.8, 47)
      ..lineTo(18, 47)
      ..close(),
  // Rounded scallops.
  'hair_soft_bob' || 'hair_cloud_curls' => _scallops(
    key == 'hair_soft_bob'
        ? const [66, 58, 47.3, 36.6, 28.6]
        : const [66, 60, 53.6, 47.3, 41, 34.6, 28.6],
    key == 'hair_soft_bob' ? 44 : 38,
  ),
  // Two curtains parted in the middle.
  'hair_curtain_part' || 'hair_ocean_braids' =>
    Path()
      ..moveTo(18, 0)
      ..lineTo(78, 0)
      ..lineTo(78, 42)
      ..lineTo(64.6, 42)
      ..quadraticBezierTo(63, 28, 47.3, 16)
      ..quadraticBezierTo(32, 28, 30.4, 42)
      ..lineTo(18, 42)
      ..close(),
  'hair_ahoge_fluff' => _points(const [
    Offset(66, 37),
    Offset(63, 24),
    Offset(58, 29),
    Offset(55, 21.5),
    Offset(51.5, 27),
    Offset(47, 21),
    Offset(43, 28),
    Offset(39.5, 22),
    Offset(35.5, 29),
    Offset(32.5, 24),
    Offset(28.5, 37),
  ]),
  // Twin tails, and anything newer than this build.
  _ => _points(const [
    Offset(66, 41),
    Offset(62.6, 24),
    Offset(57, 28.5),
    Offset(53, 20.5),
    Offset(47.3, 28),
    Offset(41.6, 20.5),
    Offset(37.5, 28.5),
    Offset(32, 24),
    Offset(28.5, 41),
  ]),
};

Path _scallops(List<double> xs, double side) {
  final path = Path()
    ..moveTo(18, 0)
    ..lineTo(78, 0)
    ..lineTo(78, side)
    ..lineTo(64.8, side)
    ..quadraticBezierTo(62.6, side - 9, xs[1] + 3, 24);
  for (var i = 1; i < xs.length - 2; i++) {
    final a = xs[i] + (i == 1 ? 3 : 0), b = xs[i + 1];
    path.quadraticBezierTo((a + b) / 2, 30.5, b, 23.4);
  }
  final last = xs[xs.length - 2];
  path
    ..quadraticBezierTo((last + 32) / 2 + 2, 29, 32.4, 24)
    ..quadraticBezierTo(32, side - 9, 29.8, side)
    ..lineTo(18, side)
    ..close();
  return path;
}

List<(Offset, Offset)> _strands(String key) => switch (key) {
  'hair_hime_cut' => const [
    (Offset(40, 15), Offset(38.6, 23)),
    (Offset(47.3, 14), Offset(47.3, 22)),
    (Offset(54.6, 15), Offset(56, 23)),
    (Offset(31, 26), Offset(30.6, 44)),
    (Offset(64, 26), Offset(64.2, 44)),
  ],
  'hair_curtain_part' || 'hair_ocean_braids' => const [
    (Offset(44, 15), Offset(31.6, 32)),
    (Offset(50.6, 15), Offset(63.2, 32)),
  ],
  'hair_silver_sweep' => const [
    (Offset(54, 15), Offset(44, 25)),
    (Offset(50, 14), Offset(36, 29)),
    (Offset(58, 17), Offset(61, 26)),
  ],
  _ => const [
    (Offset(43.6, 14), Offset(38.6, 21)),
    (Offset(51, 14), Offset(56.4, 21)),
    (Offset(47.3, 13), Offset(47.6, 20)),
  ],
};

/// Lengths that fall outside the hood, behind the body.
void _behindBody(Canvas canvas, String key, MascotPalette p) {
  for (final side in const [-1.0, 1.0]) {
    Offset at(double x, double y) => Offset(MascotAnchor.midline + side * x, y);
    final color = key == 'hair_split_dye' && side > 0 ? p.accent : p.primary;
    switch (key) {
      case 'hair_twin_tails':
        final root = at(27, 36);
        final a = at(44, 30), b = at(49, 60), tip = at(38, 80);
        final c = at(38, 62), d = at(36, 46);
        final tail = Path()
          ..moveTo(root.dx, root.dy)
          ..cubicTo(a.dx, a.dy, b.dx, b.dy, tip.dx, tip.dy)
          ..cubicTo(c.dx, c.dy, d.dx, d.dy, at(25, 46).dx, at(25, 46).dy)
          ..close();
        sticker(canvas, tail, color, 1.5);
        canvas.drawPath(
          Path()
            ..moveTo(at(33, 40).dx, at(33, 40).dy)
            ..quadraticBezierTo(
              at(42, 48).dx,
              at(42, 48).dy,
              at(39.5, 68).dx,
              at(39.5, 68).dy,
            ),
          strokePaint(p.accent, 1.4),
        );
        sticker(canvas, circlePath(at(29, 39), 3.4), p.accent, 1.2);
      case 'hair_ocean_braids':
        for (var i = 0; i < 6; i++) {
          sticker(
            canvas,
            Path()..addOval(
              Rect.fromCenter(
                center: at(28.5 + i * 1.9, 39 + i * 6.4),
                width: 10 - i * 0.7,
                height: 8.4,
              ),
            ),
            color,
            1.3,
          );
        }
        sticker(canvas, circlePath(at(39.6, 76), 2.8), p.accent, 1.1);
      case 'hair_hime_cut' || 'hair_silver_sweep' || 'hair_curtain_part':
        // Two long locks a side that hang close and end in a point.
        for (final (root, bulge, tipX, tipY) in const [
          (23.0, 29.0, 31.0, 93.0),
          (27.0, 34.0, 37.0, 84.0),
        ]) {
          sticker(
            canvas,
            Path()
              ..moveTo(at(root - 10, 34).dx, 34)
              ..lineTo(at(root, 34).dx, 34)
              ..cubicTo(
                at(bulge - 2, 40).dx,
                40,
                at(bulge + 2, 58).dx,
                58,
                at(tipX, tipY).dx,
                tipY,
              )
              ..quadraticBezierTo(
                at(tipX - 6, tipY - 8).dx,
                tipY - 8,
                at(root - 10, 62).dx,
                62,
              )
              ..close(),
            color,
            1.3,
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(at(30, 46).dx, 46)
            ..quadraticBezierTo(at(33.4, 56).dx, 56, at(34.4, 72).dx, 72),
          strokePaint(p.accent, 1.3),
        );
    }
  }
}
