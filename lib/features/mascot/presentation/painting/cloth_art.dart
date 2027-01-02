import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'hood_art.dart';
import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';
import 'skin_art.dart';

part 'hero_cloth_art.dart';

const double _x = MascotAnchor.midline;

/// Outfits that are only a neck piece, worn over the usual hoodie.
const Set<String> _neckPieces = {
  'outfit_red_scarf',
  'outfit_mesh_scarf',
  'outfit_battle_collar',
  'outfit_royal_cape',
};

/// Whether [key] replaces the hoodie. The fold lines and shading of the
/// artwork are laid back over the new cloth by the avatar.
bool outfitHasCloth(String key) => !_neckPieces.contains(key);

/// The colour [key] gives the hood, so that its ears can match.
Color hoodColor(String key, MascotPalette p) => switch (key) {
  'outfit_moon_guardian' || 'outfit_soul_captain' => p.accent,
  'outfit_shinobi_vest' => const Color(0xFF26324A),
  'outfit_warrior_armor' => _bodysuit,
  _ => p.primary,
};

/// Redyes the real hoodie: hood, sleeves and body each follow the drawing.
void paintCloth(
  Canvas canvas,
  String key,
  MascotPalette p, {
  HoodStyle style = HoodStyle.controllers,
  ClothPart? part,
  Color skin = kDrawnSkin,
}) {
  final hood = style.cloth;
  final cowl = hood != null && part != null
      ? Path.combine(PathOperation.union, hood, MascotRegion.hoodCorner)
      : hood;
  // Without its arms the garment has no sleeves at all: cutting them out
  // afterwards would leave a hairline around the gap.
  final armless = part == ClothPart.armless;
  final garment = Path()
    ..addPath(
      armless ? MascotRegion.torso : MascotRegion.bodyCloth,
      Offset.zero,
    );
  if (cowl != null) garment.addPath(cowl, Offset.zero);
  final pale = Color.lerp(p.primary, kMascotPaper, 0.75)!;
  final deep = Color.lerp(p.primary, kMascotInk, 0.35)!;

  void dye(Color hood, Color sleeves, Color torso) {
    if (cowl != null) canvas.drawPath(cowl, fillPaint(hood));
    if (!armless) canvas.drawPath(MascotRegion.sleeves, fillPaint(sleeves));
    canvas.drawPath(MascotRegion.torso, fillPaint(torso));
  }

  void onTorso(void Function() draw) =>
      clipped(canvas, MascotRegion.torso, draw);
  void onSleeves(void Function() draw) {
    if (!armless) clipped(canvas, MascotRegion.sleeves, draw);
  }

  void everywhere(void Function() draw) => clipped(canvas, garment, draw);
  void hem(Color color) => canvas.drawPath(
    Path()
      ..moveTo(26, 80.6)
      ..quadraticBezierTo(_x, 85, 69, 80.6)
      ..lineTo(69, 90)
      ..lineTo(26, 90)
      ..close(),
    fillPaint(color),
  );

  final tailor = _Tailor(
    canvas,
    dye,
    onTorso,
    onSleeves,
    everywhere,
    hem,
    skin,
  );
  if (_heroCloth(tailor, key, p)) return;
  switch (key) {
    case 'outfit_recruit_tunic':
      dye(p.primary, p.primary, p.primary);
      onTorso(() {
        _vNeck(canvas, pale, p.accent);
        _belt(canvas, p.accent, const Color(0xFFFBBF24));
      });
      onSleeves(() => _cuffs(canvas, p.accent));
    case 'outfit_academy_blazer':
      dye(p.primary, p.primary, p.primary);
      onTorso(() {
        _vNeck(canvas, p.accent, deep);
        _tie(canvas, const Color(0xFFDC2626));
        canvas.drawLine(
          const Offset(_x, 74),
          const Offset(_x, 90),
          strokePaint(deep, 1),
        );
        for (final y in const [75.5, 79.0]) {
          sticker(
            canvas,
            circlePath(Offset(_x + 2.6, y), 1.1),
            const Color(0xFFFBBF24),
            0.5,
          );
        }
        // Crest on the pocket.
        sticker(
          canvas,
          roundedBox(const Rect.fromLTWH(56.5, 63.5, 5, 5.6), 1.4),
          const Color(0xFFFBBF24),
          0.8,
        );
      });
      onSleeves(() => _cuffs(canvas, p.accent));
    case 'outfit_flame_haori':
      dye(p.primary, p.primary, kMascotPaper);
      onTorso(() => _openCoat(canvas, p.primary, p.accent));
      everywhere(() => _flames(canvas, p.accent));
      onSleeves(() => _flameCuffs(canvas, p.accent));
    case 'outfit_star_idol':
      dye(p.primary, pale, p.primary);
      onTorso(() {
        _vNeck(canvas, kMascotPaper, p.accent);
        for (var x = 26.0; x < 72; x += 6) {
          sticker(canvas, circlePath(Offset(x, 82), 4.2), kMascotPaper, 0.8);
        }
        sticker(canvas, starPath(const Offset(_x, 69), 7), p.accent, 1.2);
      });
      everywhere(() {
        for (final at in const [
          Offset(31, 30),
          Offset(67, 40),
          Offset(24, 64),
          Offset(20, 76),
          Offset(73, 58),
          Offset(79, 53),
        ]) {
          canvas.drawPath(starPath(at, 2.2), fillPaint(p.accent));
        }
      });
    case 'outfit_vanguard_coat':
      dye(p.primary, p.primary, p.primary);
      onTorso(() {
        canvas.drawRect(
          const Rect.fromLTRB(_x - 4, 50, _x + 4, 90),
          fillPaint(kMascotInk),
        );
        for (final side in const [-1.0, 1.0]) {
          canvas.drawLine(
            Offset(_x + side * 4, 50),
            Offset(_x + side * 4, 90),
            strokePaint(p.accent, 1.4),
          );
          for (final y in const [66.0, 72.0, 78.0]) {
            canvas.drawCircle(
              Offset(_x + side * 8.5, y),
              1.4,
              fillPaint(p.accent),
            );
          }
        }
      });
      onSleeves(() => _cuffs(canvas, p.accent));
    case 'outfit_sakura_kimono':
      dye(p.primary, p.primary, p.primary);
      everywhere(() {
        for (final (x, y, r) in const [
          (30.0, 20.0, 3.0),
          (64.0, 30.0, 3.4),
          (25.0, 42.0, 2.6),
          (22.0, 64.0, 3.0),
          (19.0, 79.0, 2.6),
          (72.0, 56.0, 3.0),
          (80.0, 60.0, 2.6),
          (36.0, 78.5, 2.8),
          (60.0, 79.0, 3.0),
          (35.0, 63.0, 2.4),
        ]) {
          _blossom(canvas, Offset(x, y), r, kMascotPaper, p.accent);
        }
      });
      onTorso(() {
        _lapels(canvas, kMascotPaper, p.accent);
        _obi(canvas, p.accent, pale);
      });
    case 'outfit_shadow_cloak':
      dye(p.primary, p.primary, p.primary);
      onTorso(
        () => canvas.drawLine(
          const Offset(_x, 56),
          const Offset(_x, 90),
          strokePaint(p.accent, 1.3),
        ),
      );
    case 'outfit_checker_haori' || 'outfit_breath_checker':
      dye(p.primary, p.primary, kMascotInk);
      onTorso(() => _openCoat(canvas, p.primary, kMascotPaper));
      everywhere(() {
        for (var r = 0; r < 20; r++) {
          for (var c = r % 2; c < 20; c += 2) {
            final cell = Rect.fromLTWH(c * 5.0, r * 5.0, 5, 5);
            // The shirt under the open front stays plain.
            if (r > 11 && cell.center.dx > 41 && cell.center.dx < 54) continue;
            canvas.drawRect(cell, fillPaint(p.accent));
          }
        }
      });
      onTorso(() {
        for (final side in const [-1.0, 1.0]) {
          canvas.drawLine(
            Offset(_x + side * 7, 52),
            Offset(_x + side * 6, 90),
            strokePaint(kMascotPaper, 1.8),
          );
        }
        canvas.drawRect(
          const Rect.fromLTRB(_x - 6, 71, _x + 6, 74.5),
          fillPaint(kMascotPaper),
        );
      });
    case 'outfit_wave_happi':
      dye(p.primary, p.primary, p.primary);
      clipped(canvas, MascotRegion.sleeves, () => _waves(canvas, p.accent, 48));
      onTorso(() {
        _waves(canvas, p.accent, 72);
        _lapels(canvas, kMascotPaper, p.accent);
      });
    case 'outfit_storm_coat':
      dye(p.primary, p.primary, p.primary);
      everywhere(() {
        for (final (x, y, s) in const [
          (28.0, 26.0, 0.8),
          (64.0, 42.0, 0.9),
          (36.0, 72.0, 1.2),
          (59.0, 64.0, 1.0),
          (22.0, 68.0, 0.9),
          (76.0, 57.0, 0.9),
        ]) {
          _cloud(canvas, Offset(x, y), s, p.accent);
        }
      });
      onTorso(
        () => canvas.drawLine(
          const Offset(_x, 56),
          const Offset(_x, 90),
          strokePaint(deep, 1.2),
        ),
      );
    case 'outfit_sailor_uniform':
      dye(p.primary, kMascotPaper, kMascotPaper);
      onTorso(() {
        final bib = Path()
          ..moveTo(28, 48)
          ..lineTo(67, 48)
          ..lineTo(64, 62)
          ..lineTo(_x, 72)
          ..lineTo(31, 62)
          ..close();
        canvas
          ..drawPath(bib, fillPaint(p.primary))
          ..drawPath(
            Path()
              ..moveTo(32.6, 56)
              ..lineTo(33, 61)
              ..lineTo(_x, 69.4)
              ..lineTo(62, 61)
              ..lineTo(62.4, 56),
            strokePaint(kMascotPaper, 0.9),
          );
        hem(p.primary);
      });
      onSleeves(() => _cuffs(canvas, p.primary));
    case 'outfit_gakuran':
      dye(p.primary, p.primary, p.primary);
      onTorso(() {
        canvas.drawLine(
          const Offset(_x, 56),
          const Offset(_x, 90),
          strokePaint(deep, 1.2),
        );
        for (final y in const [61.0, 66.5, 72.0, 77.5]) {
          sticker(canvas, circlePath(Offset(_x, y), 1.5), p.accent, 0.7);
        }
      });
      onSleeves(() => _cuffs(canvas, p.accent, 0.35));
    case 'outfit_shinobi_vest':
      dye(const Color(0xFF26324A), const Color(0xFF26324A), p.primary);
      onTorso(() {
        canvas.drawLine(
          const Offset(_x, 56),
          const Offset(_x, 90),
          strokePaint(p.accent, 1.3),
        );
        for (final side in const [-1.0, 1.0]) {
          for (final y in const [61.5, 68.5]) {
            final pocket = Rect.fromCenter(
              center: Offset(_x + side * 9.5, y),
              width: 9,
              height: 5.6,
            );
            sticker(canvas, roundedBox(pocket, 1.4), p.accent, 0.9);
            canvas.drawLine(
              pocket.centerLeft,
              pocket.centerRight,
              strokePaint(kMascotInk, 0.6),
            );
          }
        }
      });
    case 'outfit_spirit_robe':
      dye(p.primary, p.primary, p.primary);
      onTorso(() {
        _lapels(canvas, kMascotPaper, deep);
        _obi(canvas, kMascotPaper, p.accent);
      });
      onSleeves(() => _cuffs(canvas, kMascotPaper, 0.5));
    case 'outfit_dojo_gi':
      dye(p.primary, p.primary, p.primary);
      onTorso(() {
        _lapels(canvas, pale, deep);
        _obi(canvas, p.accent, p.accent);
        sticker(
          canvas,
          polygon(const [
            Offset(_x - 1, 73),
            Offset(_x + 2, 73),
            Offset(_x + 6, 82),
            Offset(_x + 2, 83),
          ]),
          p.accent,
          0.9,
        );
      });
      onSleeves(() => _cuffs(canvas, p.accent));
    case 'outfit_mecha_suit':
      dye(p.primary, p.primary, p.primary);
      onTorso(() {
        for (final side in const [-1.0, 1.0]) {
          canvas.drawPath(
            polygon([
              Offset(_x + side * 30, 50),
              Offset(_x + side * 10, 56),
              Offset(_x + side * 7, 70),
              Offset(_x + side * 12, 90),
              Offset(_x + side * 30, 90),
            ]),
            fillPaint(p.accent),
          );
        }
        sticker(
          canvas,
          circlePath(const Offset(_x, 64), 3.8),
          const Color(0xFF67E8F9),
          1.1,
        );
        canvas.drawCircle(
          const Offset(_x - 1.2, 62.8),
          1.1,
          fillPaint(kMascotPaper),
        );
        for (final y in const [71.0, 74.0, 77.0]) {
          canvas.drawLine(
            Offset(_x - 4, y),
            Offset(_x + 4, y),
            strokePaint(kMascotInk, 0.8),
          );
        }
      });
      onSleeves(() {
        _cuffs(canvas, p.accent);
        canvas
          ..drawLine(
            const Offset(16, 70),
            const Offset(33, 76),
            strokePaint(const Color(0xFF67E8F9), 1.3),
          )
          ..drawLine(
            const Offset(70, 50),
            const Offset(74, 68),
            strokePaint(const Color(0xFF67E8F9), 1.3),
          );
      });
    case 'outfit_cafe_apron':
      dye(p.primary, p.primary, p.primary);
      onTorso(() {
        final apron = Path()
          ..moveTo(39, 56)
          ..lineTo(55.6, 56)
          ..lineTo(57, 69)
          ..quadraticBezierTo(66, 72, 64, 90)
          ..lineTo(30, 90)
          ..quadraticBezierTo(29, 72, 37.6, 69)
          ..close();
        sticker(canvas, apron, kMascotPaper, 1);
        for (var x = 31.0; x < 66; x += 4) {
          sticker(canvas, circlePath(Offset(x, 82.4), 2.4), kMascotPaper, 0.7);
        }
        canvas.drawLine(
          const Offset(26, 69.5),
          const Offset(69, 69.5),
          strokePaint(p.accent, 2),
        );
        sticker(
          canvas,
          roundedBox(const Rect.fromLTWH(_x - 5, 73, 10, 6), 2),
          p.accent,
          0.9,
        );
      });
      onSleeves(() => _cuffs(canvas, kMascotPaper));
    case 'outfit_star_mage':
      dye(p.primary, p.primary, p.primary);
      everywhere(() {
        for (final (x, y, r) in const [
          (29.0, 28.0, 2.0),
          (66.0, 34.0, 2.4),
          (38.0, 9.0, 1.6),
          (25.0, 62.0, 2.4),
          (19.0, 73.0, 1.8),
          (72.0, 54.0, 2.0),
          (80.0, 58.0, 2.4),
          (37.0, 66.0, 2.0),
          (59.0, 74.0, 2.4),
        ]) {
          canvas.drawPath(
            starPath(Offset(x, y), r, points: 4),
            fillPaint(p.accent),
          );
        }
      });
      onTorso(() {
        // A crescent moon.
        canvas
          ..drawCircle(const Offset(_x, 67), 5, fillPaint(p.accent))
          ..drawCircle(const Offset(_x + 2.2, 65.8), 4.2, fillPaint(p.primary));
        hem(p.accent);
      });
      onSleeves(() => _cuffs(canvas, p.accent));
    case 'outfit_sea_rover':
      dye(p.primary, kMascotPaper, kMascotPaper);
      onTorso(() {
        for (var y = 60.0; y < 82; y += 5) {
          canvas.drawLine(
            Offset(28, y),
            Offset(68, y),
            strokePaint(const Color(0xFF60A5FA), 1.4),
          );
        }
        _openCoat(canvas, p.primary, p.accent);
        _obi(canvas, p.accent, p.accent);
        for (final y in const [60.0, 65.0]) {
          for (final side in const [-1.0, 1.0]) {
            canvas.drawCircle(
              Offset(_x + side * 9.6, y),
              1.1,
              fillPaint(p.accent),
            );
          }
        }
      });
    case 'outfit_star_knight':
      dye(p.primary, p.primary, p.primary);
      onTorso(() {
        canvas
          ..drawPath(
            Path()
              ..moveTo(33, 54)
              ..quadraticBezierTo(_x, 84, 62, 54)
              ..lineTo(62, 48)
              ..lineTo(33, 48)
              ..close(),
            fillPaint(pale),
          )
          ..drawPath(
            Path()
              ..moveTo(33, 54)
              ..quadraticBezierTo(_x, 84, 62, 54),
            strokePaint(p.accent, 1.4),
          );
        sticker(
          canvas,
          polygon(const [
            Offset(_x, 59),
            Offset(_x + 3.4, 63.4),
            Offset(_x, 68),
            Offset(_x - 3.4, 63.4),
          ]),
          const Color(0xFF38BDF8),
          0.9,
        );
        _belt(canvas, kMascotInk, p.accent);
      });
      onSleeves(() => _cuffs(canvas, p.accent));
    case 'outfit_dragon_onesie' || 'outfit_neko_onesie':
      dye(p.primary, p.primary, p.primary);
      onTorso(() {
        final belly = Rect.fromCenter(
          center: const Offset(_x, 74),
          width: 25,
          height: 32,
        );
        canvas.drawOval(belly, fillPaint(pale));
        if (key == 'outfit_dragon_onesie') {
          for (var y = 62.0; y < 90; y += 4.5) {
            canvas.drawPath(
              Path()
                ..moveTo(36, y)
                ..quadraticBezierTo(_x, y + 3, 58.6, y),
              strokePaint(p.accent, 0.9),
            );
          }
        }
      });
      everywhere(() {
        if (key == 'outfit_dragon_onesie') {
          // Crest plates along the hood.
          for (final (x, y) in const [(40.0, 7.5), (_x, 6.0), (54.6, 7.5)]) {
            sticker(
              canvas,
              polygon([
                Offset(x - 3, y + 4),
                Offset(x, y - 3),
                Offset(x + 3, y + 4),
              ]),
              p.accent,
              0.9,
            );
          }
        } else {
          for (final (from, to) in const [
            (Offset(22, 32), Offset(27, 33)),
            (Offset(21, 37), Offset(26, 37)),
            (Offset(73, 32), Offset(68, 33)),
            (Offset(74, 37), Offset(69, 37)),
            (Offset(18, 66), Offset(25, 68)),
            (Offset(16, 72), Offset(23, 74)),
            (Offset(76, 66), Offset(74, 60)),
            (Offset(82, 62), Offset(78, 57)),
          ]) {
            canvas.drawLine(from, to, strokePaint(deep, 2));
          }
        }
      });
      onSleeves(() => _cuffs(canvas, pale));
    case 'outfit_arcade_track':
      dye(p.primary, p.primary, p.primary);
      onTorso(() {
        canvas
          ..drawRect(const Rect.fromLTRB(20, 62, 80, 69), fillPaint(p.accent))
          ..drawLine(
            const Offset(20, 71),
            const Offset(80, 71),
            strokePaint(kMascotPaper, 1.2),
          )
          ..drawLine(
            const Offset(_x, 56),
            const Offset(_x, 90),
            strokePaint(kMascotPaper, 1.2),
          );
        hem(p.accent);
      });
      onSleeves(() {
        for (final d in const [0.0, 2.8]) {
          canvas
            ..drawPath(
              Path()
                ..moveTo(27 - d, 56)
                ..quadraticBezierTo(17 - d, 68, 20 - d, 84),
              strokePaint(d == 0 ? kMascotPaper : p.accent, 1.5),
            )
            ..drawPath(
              Path()
                ..moveTo(62, 60 + d)
                ..quadraticBezierTo(76, 66 + d, 84, 52 + d),
              strokePaint(d == 0 ? kMascotPaper : p.accent, 1.5),
            );
        }
      });
    default:
      dye(p.primary, p.primary, pale);
      onTorso(() => hem(p.accent));
      onSleeves(() => _cuffs(canvas, p.accent));
  }
}

void _vNeck(Canvas canvas, Color shirt, Color edge) => canvas
  ..drawPath(
    polygon(const [Offset(36, 48), Offset(58.6, 48), Offset(_x, 74)]),
    fillPaint(shirt),
  )
  ..drawPath(
    Path()
      ..moveTo(36, 48)
      ..lineTo(_x, 74)
      ..lineTo(58.6, 48),
    strokePaint(edge, 1.6),
  );

void _tie(Canvas canvas, Color color) => sticker(
  canvas,
  polygon(const [
    Offset(_x - 2, 57),
    Offset(_x + 2, 57),
    Offset(_x + 1.3, 60),
    Offset(_x + 2.6, 68),
    Offset(_x, 71.5),
    Offset(_x - 2.6, 68),
    Offset(_x - 1.3, 60),
  ]),
  color,
  0.9,
);

void _belt(Canvas canvas, Color leather, Color buckle) {
  canvas.drawPath(
    Path()
      ..moveTo(26, 74)
      ..quadraticBezierTo(_x, 78.5, 69, 74),
    strokePaint(leather, 4),
  );
  sticker(
    canvas,
    roundedBox(const Rect.fromLTWH(_x - 3, 73.4, 6, 5.4), 1.2),
    buckle,
    0.9,
  );
}

/// Left over right, the way a kimono is worn.
void _lapels(Canvas canvas, Color inner, Color edge) {
  canvas.drawPath(
    polygon(const [Offset(38, 50), Offset(57, 50), Offset(_x, 67)]),
    fillPaint(inner),
  );
  void band(Offset from, Offset to) => canvas
    ..drawLine(from, to, strokePaint(kMascotInk, 4.2))
    ..drawLine(from, to, strokePaint(edge, 3));
  band(const Offset(36, 50), const Offset(51, 72));
  band(const Offset(59, 50), const Offset(42, 72));
}

void _obi(Canvas canvas, Color sash, Color knot) {
  final band = Path()
    ..moveTo(24, 68.5)
    ..quadraticBezierTo(_x, 72.5, 71, 68.5)
    ..lineTo(71, 75.5)
    ..quadraticBezierTo(_x, 79.5, 24, 75.5)
    ..close();
  sticker(canvas, band, sash, 1);
  sticker(
    canvas,
    roundedBox(const Rect.fromLTWH(_x - 2.6, 71, 5.2, 6.6), 1.6),
    knot,
    0.9,
  );
}

void _openCoat(Canvas canvas, Color cloth, Color edge) {
  for (final side in const [-1.0, 1.0]) {
    canvas
      ..drawPath(
        polygon([
          Offset(_x + side * 7, 50),
          Offset(_x + side * 6, 92),
          Offset(_x + side * 30, 92),
          Offset(_x + side * 30, 50),
        ]),
        fillPaint(cloth),
      )
      ..drawLine(
        Offset(_x + side * 7, 50),
        Offset(_x + side * 6, 92),
        strokePaint(edge, 1.8),
      );
  }
}

/// The ends of both sleeves, along the cuff seams of the drawing.
void _cuffs(Canvas canvas, Color color, [double size = 1]) => canvas
  ..drawLine(
    const Offset(13, 84.5),
    const Offset(29, 88.5),
    strokePaint(color, 7 * size),
  )
  ..drawLine(
    const Offset(74.5, 46.4),
    const Offset(86.5, 50.4),
    strokePaint(color, 5.6 * size),
  );

void _flames(Canvas canvas, Color color) {
  for (var x = 27.0; x < 72; x += 6.4) {
    canvas.drawPath(flamePath(Offset(x, 82), 4), fillPaint(color));
  }
}

void _flameCuffs(Canvas canvas, Color color) {
  for (final (x, y) in const [
    (14.0, 82.0),
    (20.0, 84.0),
    (26.0, 85.0),
    (31.0, 86.0),
  ]) {
    canvas.drawPath(flamePath(Offset(x, y), 4), fillPaint(color));
  }
  _cuffs(canvas, color, 0.9);
}

/// Seigaiha: rows of overlapping ripples, from [top] down.
void _waves(Canvas canvas, Color color, double top) {
  var row = 0;
  for (var y = top; y < 96; y += 3.2, row++) {
    for (var x = 6.0 + (row.isOdd ? 3.2 : 0); x < 96; x += 6.4) {
      for (final r in const [3.1, 1.6]) {
        canvas.drawArc(
          Rect.fromCircle(center: Offset(x, y + 3), radius: r),
          math.pi,
          math.pi,
          false,
          strokePaint(color, 0.8),
        );
      }
    }
  }
}

void _blossom(Canvas canvas, Offset at, double r, Color petal, Color heart) {
  for (var i = 0; i < 5; i++) {
    canvas.drawCircle(
      at + Offset.fromDirection(-math.pi / 2 + i * 2 * math.pi / 5, r * 0.6),
      r * 0.5,
      fillPaint(petal),
    );
  }
  canvas.drawCircle(at, r * 0.28, fillPaint(heart));
}

/// A curled storm cloud with a pale rim.
void _cloud(Canvas canvas, Offset at, double s, Color color) {
  final cloud = Path();
  for (final (x, y, r) in const [
    (-4.0, 0.6, 2.4),
    (-1.0, -1.4, 3.2),
    (2.6, -0.2, 2.8),
    (5.0, 1.2, 1.8),
  ]) {
    cloud.addOval(
      Rect.fromCircle(center: at + Offset(x, y) * s, radius: r * s),
    );
  }
  cloud.addRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(
        at.dx - 6 * s,
        at.dy + 0.6 * s,
        at.dx + 6.6 * s,
        at.dy + 3 * s,
      ),
      Radius.circular(1.2 * s),
    ),
  );
  canvas
    ..drawPath(cloud, strokePaint(kMascotPaper, 1.6 * s))
    ..drawPath(cloud, fillPaint(color))
    ..drawArc(
      Rect.fromCircle(center: at + Offset(-0.8, -0.8) * s, radius: 1.7 * s),
      0,
      4.4,
      false,
      strokePaint(kMascotPaper, 0.7 * s),
    );
}
