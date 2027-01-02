import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'mascot_anchors.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';

/// The mascot's own eye colours.
const MascotPalette kDefaultEyes = MascotPalette(
  Color(0xFF10B5C4),
  Color(0xFFFFF27A),
);

const Color _shine = Color(0xFFFEF3C7);
const Color _mouthFill = Color(0xFFB23A55);
const Color _tongue = Color(0xFFFF9E8A);
const Color _blush = Color(0xFFF87171);
const Color _tear = Color(0xFF7DD3FC);

const List<(Offset, double)> _eyes = [
  (MascotAnchor.leftEye, -1),
  (MascotAnchor.rightEye, 1),
];
const Offset _m = MascotAnchor.mouth;

/// Draws a whole face over the blank-face layer. A null [key] is the mascot's
/// usual smile, redrawn so that it can wear [eyesKey].
void paintExpression(
  Canvas canvas,
  String? key,
  String? eyesKey,
  MascotPalette eyes,
) {
  void open({
    double inner = -8,
    double outer = -8,
    Offset look = Offset.zero,
    double iris = 1,
    _Pupil? pupil,
  }) {
    for (final (at, side) in _eyes) {
      _openEye(
        canvas,
        at,
        side,
        // Mismatched eyes wear one colour each.
        eyesKey == 'eyes_odd'
            ? MascotPalette(side < 0 ? eyes.primary : eyes.accent, _shine)
            : eyes,
        inner: inner,
        outer: outer,
        look: look,
        iris: iris,
        pupil: pupil ?? _pupils[eyesKey] ?? _Pupil.glow,
      );
    }
  }

  switch (key) {
    case 'expr_joy':
      for (final (at, _) in _eyes) {
        _arcEye(canvas, at, up: true);
      }
      _bigLaugh(canvas);
    case 'expr_wink':
      final (left, side) = _eyes.first;
      _openEye(canvas, left, side, eyes, pupil: _pupils[eyesKey]);
      _arcEye(canvas, _eyes.last.$1, up: true);
      _smile(canvas, 5);
      _tongueOut(canvas);
    case 'expr_determined':
      open(inner: -1.6, outer: -5);
      _grin(canvas);
    case 'expr_angry':
      open(inner: -0.6, outer: -5, iris: 0.8);
      _clenched(canvas);
      _vein(canvas, const Offset(61.5, 20.5));
    case 'expr_tears':
      for (final (at, side) in _eyes) {
        canvas.drawPath(
          Path()
            ..moveTo(at.dx - 3.4, at.dy + 3)
            ..lineTo(at.dx + 3.4, at.dy + 3)
            ..quadraticBezierTo(
              at.dx + 2.6 + side,
              at.dy + 9,
              at.dx + 2 + side * 2,
              at.dy + 13,
            )
            ..lineTo(at.dx - 3 + side * 2, at.dy + 13)
            ..quadraticBezierTo(
              at.dx - 3 + side,
              at.dy + 9,
              at.dx - 3.4,
              at.dy + 3,
            )
            ..close(),
          fillPaint(_tear.withValues(alpha: 0.9)),
        );
      }
      open(inner: -5.6, outer: -3);
      for (final (at, _) in _eyes) {
        canvas.drawOval(
          Rect.fromCenter(
            center: at + const Offset(0, 4.2),
            width: 7.5,
            height: 2.6,
          ),
          fillPaint(_tear),
        );
      }
      _wobble(canvas);
    case 'expr_shocked':
      for (final (at, _) in _eyes) {
        sticker(canvas, _oval(at, 10.5, 12), kMascotPaper, 1.4);
        canvas.drawCircle(at, 1.5, fillPaint(kMascotInk));
      }
      sticker(canvas, _oval(_m + const Offset(0, 1.2), 5, 7), _mouthFill, 1.1);
      _sweat(canvas, const Offset(63, 25));
    case 'expr_smug':
      open(inner: -1.2, outer: -1.8, look: const Offset(1, 0));
      canvas.drawPath(
        Path()
          ..moveTo(_m.dx - 4, _m.dy + 0.6)
          ..quadraticBezierTo(_m.dx + 2, _m.dy + 2.6, _m.dx + 5, _m.dy - 1.8),
        strokePaint(kMascotInk, 1.3),
      );
    case 'expr_sleepy':
      for (final (at, _) in _eyes) {
        _arcEye(canvas, at, up: false);
      }
      sticker(canvas, _oval(_m + const Offset(0, 0.6), 3.4, 3), _mouthFill, 1);
      canvas.drawPath(
        flamePath(_m + const Offset(3.4, 4), 1.3),
        fillPaint(_tear),
      );
      _zzz(canvas);
    case 'expr_starry':
      open(pupil: _Pupil.star);
      _openSmile(canvas);
    case 'expr_heart_eyes':
      for (final (at, _) in _eyes) {
        sticker(canvas, _heart(at, 5.4), const Color(0xFFF43F5E), 1.2);
        canvas.drawOval(
          Rect.fromCenter(
            center: at + const Offset(-2, -2),
            width: 2.2,
            height: 1.5,
          ),
          fillPaint(kMascotPaper),
        );
      }
      _openSmile(canvas);
    case 'expr_dizzy':
      for (final (at, _) in _eyes) {
        sticker(canvas, _oval(at, 10.5, 10.5), kMascotPaper, 1.2);
        final spiral = Path()..moveTo(at.dx, at.dy);
        for (var a = 0.0; a < 5 * math.pi; a += 0.3) {
          final p = at + Offset.fromDirection(a, a * 0.28);
          spiral.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(spiral, strokePaint(kMascotInk, 0.9));
      }
      _wobble(canvas);
    case 'expr_pout':
      open(inner: -2.6, outer: -2.2, look: const Offset(-1.6, 0));
      for (final cheek in const [
        MascotAnchor.leftCheek,
        MascotAnchor.rightCheek,
      ]) {
        canvas.drawOval(
          Rect.fromCenter(center: cheek, width: 10, height: 6.5),
          fillPaint(_blush.withValues(alpha: 0.55)),
        );
      }
      canvas.drawPath(
        Path()
          ..moveTo(_m.dx - 2.2, _m.dy + 1.6)
          ..quadraticBezierTo(_m.dx, _m.dy - 1.8, _m.dx + 2.2, _m.dy + 1.6),
        strokePaint(kMascotInk, 1.3),
      );
    case 'expr_shy':
      open(inner: -4, outer: -2.6, look: const Offset(0.8, 1.6));
      canvas.drawPath(
        roundedBox(const Rect.fromLTRB(31, 38.6, 64, 44), 2.7),
        fillPaint(_blush.withValues(alpha: 0.4)),
      );
      for (var x = 33.5; x < 62; x += 3) {
        if (x > 42 && x < 53) continue;
        canvas.drawLine(
          Offset(x + 0.8, 40),
          Offset(x - 0.8, 43),
          strokePaint(const Color(0xFFDC2626), 0.7),
        );
      }
      _wobble(canvas, 0.7);
    case 'expr_deadpan':
      open(inner: -0.8, outer: -0.8);
      canvas.drawLine(
        _m + const Offset(-3, 0.4),
        _m + const Offset(3, 0.4),
        strokePaint(kMascotInk, 1.3),
      );
    case 'expr_villain':
      // The upper face falls into shadow.
      clipped(
        canvas,
        MascotRegion.face,
        () => canvas.drawRect(
          const Rect.fromLTRB(20, 10, 75, 37),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xB32A174A), Color(0x002A174A)],
            ).createShader(const Rect.fromLTRB(20, 10, 75, 37)),
        ),
      );
      for (final (at, _) in _eyes) {
        canvas.drawCircle(
          at,
          7,
          fillPaint(eyes.primary.withValues(alpha: 0.35)),
        );
      }
      open(inner: -0.4, outer: -4.4, pupil: _Pupil.slit);
      _grin(canvas, 6.5);
    case 'expr_squee':
      for (final (at, side) in _eyes) {
        canvas.drawPath(
          Path()
            ..moveTo(at.dx + side * 4.6, at.dy - 3.8)
            ..lineTo(at.dx - side * 3.6, at.dy)
            ..lineTo(at.dx + side * 4.6, at.dy + 3.8),
          strokePaint(kMascotInk, 1.9),
        );
      }
      _bigLaugh(canvas);
    default:
      open();
      _openSmile(canvas);
  }
}

/// Brows go over the fringe, the anime way.
void paintBrows(Canvas canvas, String? key) {
  // Inner end, outer end: how far each is moved from the resting height.
  final (double inner, double outer) = switch (key) {
    'expr_angry' || 'expr_villain' => (4.6, -1.6),
    'expr_determined' => (3.4, -1),
    'expr_tears' || 'expr_shy' => (-1.8, 1.8),
    'expr_shocked' => (-2.6, -1.6),
    'expr_smug' => (0.4, -0.6),
    'expr_pout' => (2.4, 0.4),
    'expr_deadpan' || 'expr_sleepy' => (1, 1),
    'expr_joy' || 'expr_squee' || 'expr_starry' => (-1.4, -0.6),
    _ => (-0.4, 0.6),
  };
  for (final (at, side) in const [
    (MascotAnchor.leftBrow, -1.0),
    (MascotAnchor.rightBrow, 1.0),
  ]) {
    final from = at + Offset(-side * 1.7, inner * 0.8);
    final to = at + Offset(side * 1.7, outer * 0.8);
    canvas
      ..drawLine(from, to, strokePaint(kMascotInk, 3.9))
      ..drawLine(from, to, strokePaint(const Color(0xFF7A5566), 2.5));
  }
}

enum _Pupil { glow, slit, rings, star, heart, commas, sky, pale }

const Map<String, _Pupil> _pupils = {
  'eyes_dragon_slit': _Pupil.slit,
  'eyes_ripple': _Pupil.rings,
  'eyes_star_pupil': _Pupil.star,
  'eyes_love': _Pupil.heart,
  'eyes_copy_wheel': _Pupil.commas,
  'eyes_endless_sky': _Pupil.sky,
  'eyes_all_seeing': _Pupil.pale,
};

/// One big manga eye. [inner] and [outer] are where the upper lid crosses,
/// measured from the centre; -8 is fully open.
void _openEye(
  Canvas canvas,
  Offset at,
  double side,
  MascotPalette p, {
  double inner = -8,
  double outer = -8,
  Offset look = Offset.zero,
  double iris = 1,
  _Pupil? pupil,
}) {
  final wide = inner <= -8 && outer <= -8;
  Offset rel(double x, double y) => at + Offset(side * x, y);
  final lid = Path()
    ..moveTo(rel(-8, inner - 0.4).dx, rel(-8, inner - 0.4).dy)
    ..lineTo(rel(8.5, outer).dx, rel(8.5, outer).dy)
    ..lineTo(rel(8.5, 9).dx, rel(8.5, 9).dy)
    ..lineTo(rel(-8, 9).dx, rel(-8, 9).dy)
    ..close();

  canvas
    ..save()
    ..clipPath(lid)
    ..drawOval(
      Rect.fromCenter(center: rel(0.7, 0.2), width: 11.4, height: 11.6),
      fillPaint(kMascotPaper),
    );
  final c = at + look;
  final ball = Rect.fromCenter(center: c, width: 8.2 * iris, height: 10 * iris);
  canvas
    ..drawOval(
      ball,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(p.primary, kMascotInk, 0.35)!,
            p.primary,
            Color.lerp(p.primary, kMascotPaper, 0.45)!,
          ],
          stops: const [0, 0.45, 1],
        ).createShader(ball),
    )
    ..drawOval(ball, strokePaint(kMascotInk, 0.9));
  switch (pupil ?? _Pupil.glow) {
    case _Pupil.glow:
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: c + const Offset(0, -0.4),
            width: 2.6,
            height: 3.8,
          ),
          fillPaint(p.accent),
        )
        ..drawOval(
          Rect.fromCenter(
            center: c + Offset(0, 3.3 * iris),
            width: 3.8,
            height: 1.7,
          ),
          fillPaint(p.accent),
        );
    case _Pupil.slit:
      canvas
        ..drawOval(
          Rect.fromCenter(center: c, width: 3.4, height: 8 * iris),
          fillPaint(p.accent.withValues(alpha: 0.7)),
        )
        ..drawOval(
          Rect.fromCenter(center: c, width: 1.5, height: 7 * iris),
          fillPaint(kMascotInk),
        );
    case _Pupil.rings:
      for (final r in const [3.2, 1.9]) {
        canvas.drawCircle(c, r * iris, strokePaint(p.accent, 0.6));
      }
      canvas.drawCircle(c, 0.9, fillPaint(kMascotInk));
    case _Pupil.star:
      canvas.drawPath(starPath(c, 3.6), fillPaint(p.accent));
    case _Pupil.commas:
      // Three commas chasing each other round the pupil.
      canvas
        ..drawCircle(c, 2.7 * iris, strokePaint(kMascotInk, 0.5))
        ..drawCircle(c, 1.1, fillPaint(kMascotInk));
      for (var i = 0; i < 3; i++) {
        final a = -math.pi / 2 + i * 2 * math.pi / 3;
        canvas
          ..drawCircle(
            c + Offset.fromDirection(a, 2.7 * iris),
            0.95,
            fillPaint(kMascotInk),
          )
          ..drawArc(
            Rect.fromCircle(center: c, radius: 3.1 * iris),
            a,
            0.75,
            false,
            strokePaint(kMascotInk, 0.7),
          );
      }
    case _Pupil.sky:
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        canvas.drawLine(
          c + Offset.fromDirection(a, 1.4),
          c + Offset.fromDirection(a, 3.6 * iris),
          strokePaint(p.accent, 0.6),
        );
      }
      canvas.drawCircle(c, 1.3, fillPaint(kMascotPaper));
    case _Pupil.pale:
      canvas.drawCircle(c, 2.6 * iris, strokePaint(p.accent, 0.7));
    case _Pupil.heart:
      canvas.drawPath(_heart(c, 2.8), fillPaint(p.accent));
  }
  canvas
    ..drawCircle(c + const Offset(-1.6, -2.5), 1.15, fillPaint(kMascotPaper))
    ..drawCircle(c + const Offset(1.9, 1.6), 0.55, fillPaint(kMascotPaper))
    ..restore();

  final ink = fillPaint(kMascotInk);
  if (wide) {
    canvas.drawPath(
      Path()
        ..moveTo(rel(-4.6, -3).dx, rel(-4.6, -3).dy)
        ..cubicTo(
          rel(-2.4, -7.4).dx,
          rel(-2.4, -7.4).dy,
          rel(6, -8.4).dx,
          rel(6, -8.4).dy,
          rel(6.8, -0.8).dx,
          rel(6.8, -0.8).dy,
        )
        ..lineTo(rel(8.2, -1.2).dx, rel(8.2, -1.2).dy)
        ..lineTo(rel(7, 0.8).dx, rel(7, 0.8).dy)
        ..quadraticBezierTo(
          rel(7, 3).dx,
          rel(7, 3).dy,
          rel(5.9, 4.4).dx,
          rel(5.9, 4.4).dy,
        )
        ..cubicTo(
          rel(6.4, -2).dx,
          rel(6.4, -2).dy,
          rel(3, -6).dx,
          rel(3, -6).dy,
          rel(-4.6, -3).dx,
          rel(-4.6, -3).dy,
        )
        ..close(),
      ink,
    );
  } else {
    final from = rel(-4.6, inner + (outer - inner) * 0.2);
    final to = rel(6.6, inner + (outer - inner) * 0.9);
    canvas
      ..drawLine(from, to, strokePaint(kMascotInk, 2.1))
      ..drawLine(to, rel(8.2, outer - 1.4), strokePaint(kMascotInk, 1.2))
      ..drawLine(to, rel(6.4, 2.6), strokePaint(kMascotInk, 1.1));
  }
}

/// A closed eye: `^` when happy, a resting curve when not.
void _arcEye(Canvas canvas, Offset at, {required bool up}) {
  final d = up ? -1.0 : 1.0;
  canvas.drawPath(
    Path()
      ..moveTo(at.dx - 5, at.dy - d * 1.8)
      ..quadraticBezierTo(at.dx, at.dy + d * 6.4, at.dx + 5, at.dy - d * 1.8),
    strokePaint(kMascotInk, 2),
  );
}

Path _oval(Offset at, double w, double h) =>
    Path()..addOval(Rect.fromCenter(center: at, width: w, height: h));

Path _heart(Offset at, double r) => Path()
  ..moveTo(at.dx, at.dy + r)
  ..cubicTo(
    at.dx - r * 1.8,
    at.dy - r * 0.2,
    at.dx - r * 0.9,
    at.dy - r * 1.3,
    at.dx,
    at.dy - r * 0.35,
  )
  ..cubicTo(
    at.dx + r * 0.9,
    at.dy - r * 1.3,
    at.dx + r * 1.8,
    at.dy - r * 0.2,
    at.dx,
    at.dy + r,
  )
  ..close();

void _filledMouth(Canvas canvas, Path shape, Offset tongue, double r) {
  canvas
    ..save()
    ..clipPath(shape)
    ..drawPath(shape, fillPaint(_mouthFill))
    ..drawCircle(tongue, r, fillPaint(_tongue))
    ..restore()
    ..drawPath(shape, strokePaint(kMascotInk, 1.1));
}

/// The mascot's own cat smile.
void _openSmile(Canvas canvas) {
  _filledMouth(
    canvas,
    Path()
      ..moveTo(_m.dx - 3.4, _m.dy - 1)
      ..quadraticBezierTo(_m.dx - 1.4, _m.dy - 0.2, _m.dx, _m.dy - 1.5)
      ..quadraticBezierTo(_m.dx + 1.4, _m.dy - 0.2, _m.dx + 3.4, _m.dy - 1)
      ..quadraticBezierTo(_m.dx + 3, _m.dy + 3.7, _m.dx, _m.dy + 3.7)
      ..quadraticBezierTo(_m.dx - 3, _m.dy + 3.7, _m.dx - 3.4, _m.dy - 1)
      ..close(),
    _m + const Offset(0, 3.6),
    2.8,
  );
  canvas.drawPath(
    Path()
      ..moveTo(_m.dx - 3.8, _m.dy - 1.5)
      ..quadraticBezierTo(_m.dx - 1.6, _m.dy + 0.2, _m.dx, _m.dy - 1.5)
      ..quadraticBezierTo(_m.dx + 1.6, _m.dy + 0.2, _m.dx + 3.8, _m.dy - 1.5),
    strokePaint(kMascotInk, 1.1),
  );
}

void _bigLaugh(Canvas canvas) => _filledMouth(
  canvas,
  Path()
    ..moveTo(_m.dx - 5.4, _m.dy - 1.8)
    ..quadraticBezierTo(_m.dx, _m.dy - 0.4, _m.dx + 5.4, _m.dy - 1.8)
    ..quadraticBezierTo(_m.dx + 4.6, _m.dy + 5, _m.dx, _m.dy + 5)
    ..quadraticBezierTo(_m.dx - 4.6, _m.dy + 5, _m.dx - 5.4, _m.dy - 1.8)
    ..close(),
  _m + const Offset(0, 5),
  3.6,
);

void _smile(Canvas canvas, double w) => canvas.drawPath(
  Path()
    ..moveTo(_m.dx - w, _m.dy - 1.2)
    ..quadraticBezierTo(_m.dx, _m.dy + 2.6, _m.dx + w, _m.dy - 1.2),
  strokePaint(kMascotInk, 1.3),
);

void _tongueOut(Canvas canvas) {
  sticker(
    canvas,
    Path()
      ..moveTo(_m.dx + 0.2, _m.dy + 0.6)
      ..lineTo(_m.dx + 3.8, _m.dy - 0.2)
      ..quadraticBezierTo(_m.dx + 4.4, _m.dy + 4, _m.dx + 2.2, _m.dy + 4)
      ..quadraticBezierTo(_m.dx + 0.4, _m.dy + 4, _m.dx + 0.2, _m.dy + 0.6)
      ..close(),
    _tongue,
    0.9,
  );
}

/// Teeth showing, one fang.
void _grin(Canvas canvas, [double w = 5]) {
  sticker(
    canvas,
    Path()
      ..moveTo(_m.dx - w, _m.dy - 1.6)
      ..quadraticBezierTo(_m.dx, _m.dy + 0.4, _m.dx + w, _m.dy - 1.6)
      ..quadraticBezierTo(_m.dx + w * 0.6, _m.dy + 3.4, _m.dx, _m.dy + 3.4)
      ..quadraticBezierTo(_m.dx - w * 0.6, _m.dy + 3.4, _m.dx - w, _m.dy - 1.6)
      ..close(),
    kMascotPaper,
    1.1,
  );
  canvas.drawPath(
    Path()
      ..moveTo(_m.dx - w * 0.78, _m.dy + 0.8)
      ..quadraticBezierTo(_m.dx, _m.dy + 2.2, _m.dx + w * 0.78, _m.dy + 0.8),
    strokePaint(kMascotInk, 0.6),
  );
}

void _clenched(Canvas canvas) {
  final box = roundedBox(
    Rect.fromCenter(center: _m + const Offset(0, 0.8), width: 9.4, height: 4.6),
    1.8,
  );
  sticker(canvas, box, kMascotPaper, 1.1);
  final line = strokePaint(kMascotInk, 0.6);
  canvas.drawLine(
    _m + const Offset(-4.4, 0.8),
    _m + const Offset(4.4, 0.8),
    line,
  );
  for (final x in const [-2.4, 0.0, 2.4]) {
    canvas.drawLine(_m + Offset(x, -1.3), _m + Offset(x, 2.9), line);
  }
}

void _wobble(Canvas canvas, [double s = 1]) => canvas.drawPath(
  Path()
    ..moveTo(_m.dx - 4.4 * s, _m.dy + 1.4)
    ..quadraticBezierTo(
      _m.dx - 3.2 * s,
      _m.dy - 1,
      _m.dx - 1.6 * s,
      _m.dy + 0.6,
    )
    ..quadraticBezierTo(_m.dx, _m.dy + 2, _m.dx + 1.6 * s, _m.dy + 0.6)
    ..quadraticBezierTo(
      _m.dx + 3.2 * s,
      _m.dy - 1,
      _m.dx + 4.4 * s,
      _m.dy + 1.4,
    ),
  strokePaint(kMascotInk, 1.3),
);

void _vein(Canvas canvas, Offset at) {
  for (var i = 0; i < 4; i++) {
    final a = i * math.pi / 2 + math.pi / 4;
    final c = at + Offset.fromDirection(a, 1);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + 2.2 * math.cos(a - 0.9), c.dy + 2.2 * math.sin(a - 0.9))
        ..quadraticBezierTo(
          c.dx,
          c.dy,
          c.dx + 2.2 * math.cos(a + 0.9),
          c.dy + 2.2 * math.sin(a + 0.9),
        ),
      strokePaint(const Color(0xFFDC2626), 1.1),
    );
  }
}

void _sweat(Canvas canvas, Offset at) =>
    sticker(canvas, flamePath(at, 1.9), _tear, 0.8);

void _zzz(Canvas canvas) {
  for (final (at, s) in const [(Offset(68, 24), 1.0), (Offset(74, 17), 1.5)]) {
    final z = Path()
      ..moveTo(at.dx - 1.8 * s, at.dy - 2 * s)
      ..lineTo(at.dx + 1.8 * s, at.dy - 2 * s)
      ..lineTo(at.dx - 1.8 * s, at.dy + 2 * s)
      ..lineTo(at.dx + 1.8 * s, at.dy + 2 * s);
    canvas
      ..drawPath(z, strokePaint(kMascotPaper, 3.2))
      ..drawPath(z, strokePaint(const Color(0xFF6366F1), 1.5));
  }
}
