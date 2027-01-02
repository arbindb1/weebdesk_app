part of 'cloth_art.dart';

const Color _skin = Color(0xFFFFE1CC);
const Color _bodysuit = Color(0xFF1E3A8A);

typedef _Draw = void Function(void Function() draw);

/// The cutting tools of [paintCloth], handed on as one piece.
class _Tailor {
  const _Tailor(
    this.canvas,
    this.dye,
    this.onTorso,
    this.onSleeves,
    this.everywhere,
    this.hem,
  );

  final Canvas canvas;
  final void Function(Color hood, Color sleeves, Color torso) dye;
  final _Draw onTorso;
  final _Draw onSleeves;
  final _Draw everywhere;
  final void Function(Color color) hem;
}

/// Outfits in the spirit of well-known heroes. False for a key drawn elsewhere.
bool _heroCloth(_Tailor t, String key, MascotPalette p) {
  final canvas = t.canvas;
  final deep = Color.lerp(p.primary, kMascotInk, 0.35)!;
  void zip(Color color, [double width = 1.2]) => canvas.drawLine(
    const Offset(_x, 54),
    const Offset(_x, 90),
    strokePaint(color, width),
  );

  switch (key) {
    case 'outfit_straw_captain':
      // An open vest over a bare chest, arms free.
      t.dye(p.primary, _skin, _skin);
      t.onTorso(() {
        final scar = strokePaint(const Color(0xFFD98873), 1.4);
        canvas
          ..drawLine(const Offset(_x - 4, 60), const Offset(_x + 4, 67), scar)
          ..drawLine(const Offset(_x + 4, 60), const Offset(_x - 4, 67), scar);
        for (final side in const [-1.0, 1.0]) {
          final panel = Path()
            ..moveTo(_x + side * 8, 48)
            ..quadraticBezierTo(_x + side * 6.6, 64, _x + side * 9, 92)
            ..lineTo(_x + side * 32, 92)
            ..lineTo(_x + side * 32, 48)
            ..close();
          sticker(canvas, panel, p.primary, 1.1);
          for (final y in const [59.0, 64.5]) {
            canvas.drawCircle(
              Offset(_x + side * 10.4, y),
              1.1,
              fillPaint(p.accent),
            );
          }
        }
        // Blue shorts under the sash.
        t.hem(const Color(0xFF2563EB));
        _obi(canvas, p.accent, p.accent);
      });
    case 'outfit_orange_shinobi':
      t.dye(p.primary, p.primary, p.primary);
      t.everywhere(
        () => canvas.drawPath(
          Path()
            ..moveTo(8, 44)
            ..lineTo(90, 44)
            ..lineTo(78, 62)
            ..quadraticBezierTo(66, 57, 61, 62)
            ..quadraticBezierTo(_x, 67, 33.6, 62)
            ..quadraticBezierTo(28, 58, 16, 66)
            ..close(),
          fillPaint(p.accent),
        ),
      );
      t.onTorso(() {
        zip(kMascotPaper, 1.4);
        canvas.drawCircle(const Offset(_x, 62), 1.5, fillPaint(kMascotPaper));
        t.hem(p.accent);
      });
      t.onSleeves(() => _cuffs(canvas, p.accent));
    case 'outfit_crimson_cloud':
      t.dye(p.primary, p.primary, p.primary);
      t.everywhere(() {
        for (final (x, y, s) in const [
          (29.0, 24.0, 0.8),
          (65.0, 40.0, 0.8),
          (37.0, 73.0, 1.3),
          (59.0, 64.0, 1.1),
          (21.0, 70.0, 1.0),
          (77.0, 57.0, 1.0),
        ]) {
          _cloud(canvas, Offset(x, y), s, p.accent);
        }
      });
      t.onTorso(() => zip(const Color(0xFF9CA3AF)));
      t.onSleeves(() => _cuffs(canvas, p.accent, 0.35));
    case 'outfit_thunder_haori':
      t.dye(p.primary, p.primary, const Color(0xFF3F2E2A));
      t.onTorso(() {
        zip(const Color(0xFF1F1715));
        _openCoat(canvas, p.primary, kMascotPaper);
      });
      t.everywhere(() {
        for (var row = 0; row < 12; row++) {
          for (var col = 0; col < 13; col++) {
            final at = Offset(col * 7.4 + (row.isOdd ? 3.7 : 0), 4 + row * 8.0);
            if (at.dy > 50 && at.dx > 41 && at.dx < 54) continue;
            canvas.drawPath(
              polygon([
                at + const Offset(0, -2.2),
                at + const Offset(2.2, 1.6),
                at + const Offset(-2.2, 1.6),
              ]),
              fillPaint(p.accent),
            );
          }
        }
        // The cloth darkens towards the hem.
        canvas.drawRect(
          const Rect.fromLTRB(0, 76, 100, 92),
          fillPaint(const Color(0x55EA580C)),
        );
      });
    case 'outfit_hemp_kimono':
      t.dye(p.primary, p.primary, p.primary);
      t.everywhere(() {
        final thread = strokePaint(kMascotPaper.withValues(alpha: 0.85), 0.6);
        for (var row = 0; row < 13; row++) {
          for (var col = 0; col < 12; col++) {
            final at = Offset(col * 8.6 + (row.isOdd ? 4.3 : 0), row * 7.5);
            for (var i = 0; i < 6; i++) {
              canvas.drawLine(
                at,
                at + Offset.fromDirection(i * math.pi / 3 + math.pi / 6, 4.4),
                thread,
              );
            }
          }
        }
      });
      t.onTorso(() {
        _lapels(canvas, kMascotPaper, p.accent);
        _obi(canvas, kMascotPaper, const Color(0xFFF97316));
        for (var x = 25.0; x < 71; x += 4) {
          canvas.drawRect(
            Rect.fromLTWH(x, 70 + ((x - 25) % 8 == 0 ? 0 : 3), 4, 3),
            fillPaint(p.accent.withValues(alpha: 0.75)),
          );
        }
      });
    case 'outfit_sorcerer_uniform':
      t.dye(p.primary, p.primary, p.primary);
      t.onTorso(() {
        canvas.drawPath(
          Path()
            ..moveTo(_x + 6, 50)
            ..quadraticBezierTo(_x + 3, 70, _x + 5, 90),
          strokePaint(deep, 1.3),
        );
        for (final y in const [60.0, 68.0]) {
          final at = Offset(_x + 7.6, y);
          sticker(canvas, circlePath(at, 2), p.accent, 0.8);
          canvas.drawArc(
            Rect.fromCircle(center: at, radius: 1),
            0,
            4.4,
            false,
            strokePaint(kMascotInk, 0.5),
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(30, 55)
            ..quadraticBezierTo(_x, 66, 64, 55),
          strokePaint(Color.lerp(p.primary, kMascotPaper, 0.2)!, 4),
        );
      });
    case 'outfit_scout_harness':
      t.dye(p.primary, p.primary, kMascotPaper);
      t.onTorso(() {
        for (final side in const [-1.0, 1.0]) {
          canvas.drawLine(
            Offset(_x + side * 7, 50),
            Offset(_x + side * 9, 90),
            strokePaint(p.accent, 1.8),
          );
          // A jacket that ends at the ribs.
          sticker(
            canvas,
            Path()
              ..moveTo(_x + side * 9.6, 48)
              ..lineTo(_x + side * 11, 71)
              ..lineTo(_x + side * 32, 73)
              ..lineTo(_x + side * 32, 48)
              ..close(),
            p.primary,
            1.1,
          );
        }
        canvas
          ..drawLine(
            const Offset(_x - 8, 64),
            const Offset(_x + 8, 64),
            strokePaint(p.accent, 1.8),
          )
          ..drawLine(
            const Offset(26, 77),
            const Offset(69, 77),
            strokePaint(p.accent, 2.6),
          );
      });
    case 'outfit_moon_guardian':
      t.dye(p.accent, kMascotPaper, p.primary);
      t.onTorso(() {
        final skirt = Path()
          ..moveTo(20, 72)
          ..quadraticBezierTo(_x, 78, 75, 72)
          ..lineTo(75, 92)
          ..lineTo(20, 92)
          ..close();
        sticker(canvas, skirt, p.accent, 1.1);
        for (var x = 31.0; x < 66; x += 5.4) {
          canvas.drawLine(
            Offset(x, 77),
            Offset(x + (x - _x) * 0.06, 88),
            strokePaint(Color.lerp(p.accent, kMascotInk, 0.35)!, 0.9),
          );
        }
        canvas
          ..drawPath(
            polygon(const [
              Offset(28, 48),
              Offset(67, 48),
              Offset(63, 60),
              Offset(_x, 67),
              Offset(32, 60),
            ]),
            fillPaint(p.accent),
          )
          ..drawPath(
            Path()
              ..moveTo(33, 57)
              ..lineTo(_x, 64)
              ..lineTo(61.6, 57),
            strokePaint(kMascotPaper, 0.9),
          );
        const red = Color(0xFFEF4444);
        for (final side in const [-1.0, 1.0]) {
          sticker(
            canvas,
            Path()
              ..moveTo(_x, 65)
              ..quadraticBezierTo(_x + side * 9, 58, _x + side * 9.6, 64)
              ..quadraticBezierTo(_x + side * 9, 71, _x, 65)
              ..close(),
            red,
            1,
          );
        }
        sticker(
          canvas,
          circlePath(const Offset(_x, 65), 2.3),
          const Color(0xFFFDE047),
          0.9,
        );
      });
      t.onSleeves(() => _cuffs(canvas, p.accent));
    case 'outfit_hero_jumpsuit':
      t.dye(p.primary, p.primary, p.primary);
      t.onTorso(() {
        for (final side in const [-1.0, 1.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(_x + side * 15, 50)
              ..quadraticBezierTo(_x + side * 9, 62, _x + side * 11, 72),
            strokePaint(kMascotPaper, 1.8),
          );
        }
        zip(deep, 1);
        _belt(canvas, p.accent, const Color(0xFFFBBF24));
      });
      t.onSleeves(() {
        _cuffs(canvas, kMascotPaper);
        canvas
          ..drawPath(
            Path()
              ..moveTo(28, 54)
              ..quadraticBezierTo(17, 68, 19, 82),
            strokePaint(kMascotPaper, 1.6),
          )
          ..drawPath(
            Path()
              ..moveTo(63, 58)
              ..quadraticBezierTo(75, 64, 82, 52),
            strokePaint(kMascotPaper, 1.6),
          );
      });
    case 'outfit_soul_captain':
      t.dye(p.accent, p.primary, p.accent);
      t.onTorso(() {
        _lapels(canvas, kMascotPaper, p.accent);
        _obi(canvas, kMascotPaper, kMascotPaper);
        for (final side in const [-1.0, 1.0]) {
          canvas
            ..drawPath(
              polygon([
                Offset(_x + side * 11, 48),
                Offset(_x + side * 12.4, 92),
                Offset(_x + side * 32, 92),
                Offset(_x + side * 32, 48),
              ]),
              fillPaint(p.primary),
            )
            ..drawLine(
              Offset(_x + side * 11, 48),
              Offset(_x + side * 12.4, 92),
              strokePaint(kMascotInk, 1.1),
            );
        }
        for (final (from, to) in const [(25.0, 34.4), (60.2, 70.0)]) {
          for (var x = from; x < to; x += 3.2) {
            canvas.drawPath(
              polygon([
                Offset(x, 90),
                Offset(x + 1.6, 81),
                Offset(x + 3.2, 90),
              ]),
              fillPaint(p.accent),
            );
          }
        }
      });
      t.onSleeves(() => _cuffs(canvas, p.accent, 0.35));
    case 'outfit_warrior_armor':
      t.dye(_bodysuit, _bodysuit, p.primary);
      t.onTorso(() {
        canvas
          ..drawPath(
            polygon(const [Offset(36, 46), Offset(58.6, 46), Offset(_x, 61)]),
            fillPaint(_bodysuit),
          )
          ..drawPath(
            Path()
              ..moveTo(30, 68)
              ..quadraticBezierTo(_x, 73, 64.6, 68),
            strokePaint(kMascotInk, 1),
          );
        final abs = roundedBox(const Rect.fromLTRB(_x - 9, 71, _x + 9, 82), 2);
        sticker(canvas, abs, p.accent, 1);
        for (final y in const [74.6, 78.4]) {
          canvas.drawLine(
            Offset(_x - 8.4, y),
            Offset(_x + 8.4, y),
            strokePaint(kMascotInk, 0.8),
          );
        }
        t.hem(p.accent);
      });
      t.onSleeves(() => _cuffs(canvas, kMascotPaper));
    default:
      return false;
  }
  return true;
}
