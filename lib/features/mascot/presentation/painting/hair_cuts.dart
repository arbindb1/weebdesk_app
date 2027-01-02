import 'dart:ui';

import 'mascot_anchors.dart';

const double _x = MascotAnchor.midline;

/// Where a second colour goes.
enum HairTint { none, half, ends, tips, undercut }

/// The silhouette of a hairstyle when no hood is in the way. What shows at the
/// front is this outline cut off at the style's fringe.
class HairCut {
  const HairCut({required this.crown, this.mane, this.tint = HairTint.none});

  final Path crown;

  /// Length that hangs down the back.
  final Path? mane;
  final HairTint tint;

  /// The same cut pressed flat under a hat: only the sides keep their shape.
  HairCut get underHat => HairCut(
    crown: Path.combine(
      PathOperation.union,
      _dome(w: 23, side: 24),
      Path.combine(
        PathOperation.intersect,
        crown,
        Path()..addRect(const Rect.fromLTRB(-20, 17, 120, 80)),
      ),
    ),
    mane: mane,
    tint: tint,
  );
}

HairCut hairCut(String? key) => switch (key) {
  'hair_hero_spikes' => HairCut(
    crown: _spikes(const [
      (24, 41), (19, 37), (24, 31), (16.6, 25), (24.6, 20), (20, 9), //
      (32, 9), (33, -1), (41, 4), (48, -4), (54, 4), (64, 0), (64, 9),
      (75, 11), (70.4, 20), (78, 26), (71, 31), (76, 38), (70.6, 41),
    ]),
  ),
  'hair_soft_bob' => HairCut(crown: _dome(w: 26.4, side: 51, flare: 1.6)),
  'hair_cloud_curls' => HairCut(crown: _curls(25)),
  'hair_curtain_part' => HairCut(crown: _dome(), mane: _mane(28, 84)),
  'hair_hime_cut' => HairCut(
    crown: _dome(w: 25.6, side: 48),
    mane: _mane(29, 90, blunt: true),
  ),
  'hair_silver_sweep' => HairCut(
    crown: _spikes(const [
      (24, 42), (20, 36), (23.6, 28), (22.6, 17), (29, 9), (36, 4), //
      (47, -1), (60, 2), (72, -2), (69.6, 9), (78, 14), (71.6, 22),
      (76, 32), (70.6, 42),
    ], sweep: 1),
    mane: _mane(28, 86),
  ),
  'hair_flame_crest' => HairCut(
    crown: _spikes(const [
      (24, 38), (19, 30), (25, 25), (19.6, 13), (30, 13), (28, 0), //
      (39, 6), (43, -6), (49, 4), (60, -5), (60, 7), (72, 3), (68.6, 15),
      (77, 18), (70.4, 27), (74, 34), (70.6, 38),
    ]),
    tint: HairTint.tips,
  ),
  'hair_golden_upsweep' => HairCut(
    crown: _spikes(const [
      (24.6, 38), (17, 27), (25.6, 24), (15, 8), (29, 12), (27, -4), //
      (40, 5), (47, -7), (54, 5), (67, -4), (65.6, 12), (80, 8), (69, 24),
      (78, 27), (70, 38),
    ]),
  ),
  'hair_split_dye' => HairCut(
    crown: _spikes(const [
      (24, 41), (19.4, 35), (24, 28), (20, 17), (28, 12), (34, 1), //
      (43, 4), (50, -2), (57, 4), (68, 3), (67.6, 13), (75, 18), (71, 28),
      (75.4, 36), (70.6, 41),
    ]),
    tint: HairTint.half,
  ),
  'hair_copy_ninja' => HairCut(
    // Everything leans the same way, as if in a strong wind.
    crown: _spikes(const [
      (24.6, 40), (20, 33), (25, 28), (18, 19), (26.6, 17), (24, 5), //
      (34, 7), (37, -5), (46, 2), (55, -7), (59, 2), (72, -4), (68, 8),
      (82, 7), (71.6, 18), (82, 22), (71.6, 28), (75, 35), (70, 40),
    ], sweep: 1),
  ),
  'hair_straw_captain' => HairCut(
    crown: _spikes(const [
      (24, 42), (18.4, 38), (24, 32), (19.6, 26), (24.6, 20), (22.6, 11), //
      (31, 9.6), (34, 1), (41, 4), (47, -1), (53, 4), (61, 1), (63.6, 8.6),
      (72, 10), (70, 19), (76, 25), (71, 31), (76.6, 38), (70.6, 42),
    ]),
  ),
  'hair_sunburst' => HairCut(
    crown: _spikes(const [
      (24.4, 38), (13, 35), (24, 27), (11, 18), (26, 16), (19, 1), //
      (35, 7), (37, -7), (47.3, 3), (58, -7), (60, 7), (76, 1), (69, 16),
      (84, 18), (71, 27), (82, 35), (70.2, 38),
    ]),
  ),
  'hair_lone_avenger' => HairCut(
    crown: _spikes(const [
      (24, 44), (20.4, 36), (23.4, 24), (27, 10), (37, 4), (47, 1), //
      (57, 3), (66, -5), (66.6, 7), (80, 2), (72, 14), (85, 15),
      (73, 23), (82, 29), (71.4, 33), (73, 40), (70.6, 44),
    ], sweep: 1),
  ),
  'hair_warrior_palm' => HairCut(
    crown: _spikes(const [
      (24.6, 39), (12, 34), (24, 28), (6, 20), (23, 18), (10, 3), //
      (30, 9), (30, -7), (43, 4), (52, -6), (58, 5), (74, -3), (68.4, 13),
      (86, 14), (71, 24), (82, 32), (70.4, 39),
    ]),
  ),
  'hair_water_slayer' => HairCut(
    crown: _spikes(const [
      (24.4, 40), (19, 32), (24.6, 27), (18, 17), (27, 14), (26, 3), //
      (37, 5), (42, -4), (50, 3), (60, -3), (62.4, 7), (74, 5), (69.4, 16),
      (78, 22), (71, 28), (76, 36), (70.4, 40),
    ], sweep: -1),
    tint: HairTint.tips,
  ),
  'hair_bamboo_sister' => HairCut(
    crown: _dome(w: 25.4, side: 48),
    mane: _mane(31, 92),
    tint: HairTint.ends,
  ),
  'hair_thunder_bob' => HairCut(
    crown: _spikes(const [
      (23.4, 46), (17.6, 45), (22, 34), (23, 17), (32, 7), (47, 2), //
      (62, 7), (71.6, 17), (72.6, 34), (77, 45), (71.2, 46),
    ]),
    tint: HairTint.ends,
  ),
  'hair_limitless_white' => HairCut(
    crown: _spikes(const [
      (25, 37), (18, 31), (25, 25), (16, 15), (27, 13), (22, 0), //
      (34, 5), (36, -6), (44, 2), (50, -7), (56, 2), (65, -5), (65, 6),
      (77, 2), (69.6, 14), (80, 17), (70.6, 25), (77, 32), (69.8, 37),
    ]),
  ),
  'hair_vessel_undercut' => HairCut(
    crown: _spikes(const [
      (25.4, 38), (24, 28), (22, 18), (28, 15), (24, 4), (34, 7), //
      (36, -3), (44, 3), (51, -4), (56, 4), (66, -1), (65.6, 9), (74, 8),
      (69, 18), (70.6, 28), (69.2, 38),
    ]),
    tint: HairTint.undercut,
  ),
  'hair_green_hero' => HairCut(
    crown: _spikes(const [
      (24, 41), (17.6, 38), (22.6, 32), (15.6, 26), (22.4, 21), (17, 11), //
      (26, 10.6), (26, 1), (35, 4.6), (40, -4), (47, 2), (55, -4),
      (59, 4.6), (69, 1), (68.4, 10.6), (78, 11), (72.2, 21), (79, 26),
      (72, 32), (77, 38), (70.6, 41),
    ], puff: 0.3),
  ),
  'hair_blast_spikes' => HairCut(
    crown: _spikes(const [
      (25, 39), (12, 41), (23, 31), (8, 27), (23.6, 22), (10, 9), //
      (28, 12), (23, -4), (38, 5), (47.3, -7), (56.6, 5), (71, -4),
      (66.6, 12), (84, 9), (71, 22), (86, 27), (71.6, 31), (82, 41),
      (69.6, 39),
    ], puff: 0),
  ),
  'hair_moon_buns' => HairCut(crown: _dome(w: 24.8, side: 42)),
  'hair_moss_swordsman' => HairCut(
    crown: _spikes(const [
      (25.6, 33), (23.4, 27), (25.6, 21), (24, 13), (30, 11), (32, 4.6), //
      (38, 5.4), (42, 1), (47.3, 3.6), (53, 1), (57, 5.4), (63, 4.6),
      (64.8, 11), (71, 13), (69, 21), (71.4, 27), (69, 33),
    ]),
  ),
  'hair_captain_undercut' => HairCut(
    crown: _dome(w: 23.4, side: 36),
    tint: HairTint.undercut,
  ),
  'hair_soul_substitute' => HairCut(
    crown: _spikes(const [
      (24.4, 39), (17, 36), (24, 29), (14.6, 22), (25, 19), (18, 7), //
      (30, 9.6), (31, -3), (41, 4), (47, -6), (54, 4), (64, -3),
      (64.6, 9.6), (77, 7), (70, 19), (80, 23), (71, 29), (78, 36),
      (70.4, 39),
    ]),
  ),
  'hair_wild_hunter' => HairCut(
    crown: _spikes(const [
      (25, 33), (18, 22), (27, 19), (15, 2), (31, 10), (29, -7), //
      (41, 5), (47.3, -8), (54, 5), (66, -7), (63.8, 10), (80, 2),
      (68, 19), (77, 22), (69.6, 33),
    ]),
    tint: HairTint.tips,
  ),
  // Ahoge, twin tails, braids, the mascot's own hair, and anything newer.
  _ => HairCut(
    crown: _spikes(const [
      (24, 42), (20, 38), (23.4, 30), (22.4, 19), (28, 11), (36, 5), //
      (47.3, 2), (59, 5), (66.6, 11), (72, 19), (71.2, 30), (74.6, 38),
      (70.6, 42),
    ], puff: 0.16),
  ),
};

/// A closed outline through [pts], valley and tip by turns. [sweep] bends every
/// lock the same way; left out, both halves bend away from the middle.
Path _spikes(List<(double, double)> pts, {double? sweep, double puff = 0.11}) {
  final path = Path()..moveTo(pts.first.$1, pts.first.$2);
  for (var i = 1; i < pts.length; i++) {
    final a = Offset(pts[i - 1].$1, pts[i - 1].$2);
    final b = Offset(pts[i].$1, pts[i].$2);
    final d = b - a;
    final mid = (a + b) / 2;
    final turn = sweep ?? (mid.dx < _x ? 1.0 : -1.0);
    // Round on the way out to a tip, hollow on the way back, or the reverse.
    final k = sweep == null && puff > 0.15 ? puff : puff * turn;
    path.quadraticBezierTo(mid.dx + d.dy * k, mid.dy - d.dx * k, b.dx, b.dy);
  }
  return path..close();
}

Path _dome({double w = 24.6, double side = 43, double flare = 0}) => Path()
  ..moveTo(_x - w - flare, side)
  ..cubicTo(_x - w - 1.4, 24, _x - w, 3, _x, 3)
  ..cubicTo(_x + w, 3, _x + w + 1.4, 24, _x + w + flare, side)
  ..quadraticBezierTo(_x + w - 3, side + 2, _x + 17, side)
  ..lineTo(_x - 17, side)
  ..quadraticBezierTo(_x - w + 3, side + 2, _x - w - flare, side)
  ..close();

/// A bumpy round head of curls.
Path _curls(double w) {
  var path = _dome(w: w - 2, side: 40);
  for (final (dx, y, r) in const [
    (22.0, 39.0, 5.6),
    (23.6, 30.0, 6.0),
    (22.4, 20.0, 6.4),
    (17.0, 11.4, 6.6),
    (9.0, 6.0, 6.4),
    (0.0, 4.6, 6.2),
  ]) {
    for (final side in const [-1.0, 1.0]) {
      path = Path.combine(
        PathOperation.union,
        path,
        Path()..addOval(
          Rect.fromCircle(center: Offset(_x + side * dx, y), radius: r),
        ),
      );
    }
  }
  return path;
}

Path _mane(double w, double length, {bool blunt = false}) {
  final path = Path()
    ..moveTo(_x - 20, 20)
    ..cubicTo(_x - w, 34, _x - w - 3, 62, _x - w, length);
  if (blunt) {
    path.quadraticBezierTo(_x, length + 4, _x + w, length);
  } else {
    // Five soft points along the bottom.
    for (var i = 0; i < 5; i++) {
      final from = -w + i * w * 0.4, to = from + w * 0.4;
      path
        ..quadraticBezierTo(
          _x + from + w * 0.12,
          length - 1,
          _x + from + w * 0.2,
          length - 6,
        )
        ..quadraticBezierTo(_x + to - w * 0.1, length - 3, _x + to, length);
    }
  }
  return path
    ..cubicTo(_x + w + 3, 62, _x + w, 34, _x + 20, 20)
    ..close();
}
