import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'background_scenes_art.dart';
import 'mascot_brush.dart';
import 'mascot_palette.dart';

const Rect _all = Rect.fromLTWH(0, 0, 100, 100);

void paintBackground(Canvas canvas, String key, MascotPalette p) {
  if (paintScene(canvas, key, p)) return;
  switch (key) {
    case 'bg_sakura_drift':
      _linear(canvas, kMascotPaper, p.primary);
      for (final (x, y, r, a) in const [
        (18.0, 20.0, 5.0, 0.4),
        (80.0, 16.0, 6.0, 1.9),
        (86.0, 52.0, 4.0, 0.9),
        (12.0, 62.0, 6.0, 2.6),
        (70.0, 84.0, 4.0, 0.2),
        (38.0, 10.0, 3.0, 1.2),
      ]) {
        _petal(canvas, Offset(x, y), r, a, p.accent);
      }
    case 'bg_neon_district':
      _linear(canvas, p.primary, Color.lerp(p.primary, p.accent, 0.35)!);
      final tower = fillPaint(const Color(0x99000000));
      for (final (x, w, h) in const [
        (4.0, 14.0, 30.0),
        (20.0, 10.0, 18.0),
        (66.0, 12.0, 24.0),
        (80.0, 16.0, 36.0),
      ]) {
        canvas.drawRect(Rect.fromLTWH(x, 70 - h, w, h), tower);
      }
      final grid = strokePaint(p.accent.withValues(alpha: 0.75), 0.8);
      for (var y = 70.0; y <= 100; y += 6 + (y - 70) / 3) {
        canvas.drawLine(Offset(0, y), Offset(100, y), grid);
      }
      for (var x = -5; x <= 5; x++) {
        canvas.drawLine(
          Offset(50 + x * 7.0, 70),
          Offset(50 + x * 22.0, 100),
          grid,
        );
      }
    case 'bg_starfall_shrine':
      _linear(canvas, p.primary, Color.lerp(p.primary, p.accent, 0.45)!);
      final gate = fillPaint(const Color(0x66000000));
      canvas
        ..drawRect(const Rect.fromLTWH(10, 24, 80, 6), gate)
        ..drawRect(const Rect.fromLTWH(18, 36, 64, 4), gate)
        ..drawRect(const Rect.fromLTWH(20, 30, 6, 70), gate)
        ..drawRect(const Rect.fromLTWH(74, 30, 6, 70), gate);
      for (final (x, y, r) in const [
        (16.0, 14.0, 4.0),
        (84.0, 12.0, 5.0),
        (90.0, 46.0, 3.0),
        (10.0, 50.0, 3.0),
        (52.0, 12.0, 3.0),
      ]) {
        canvas.drawPath(
          starPath(Offset(x, y), r, points: 4),
          fillPaint(p.accent),
        );
      }
    case 'bg_monarch_aura':
      _radial(canvas, p.accent, p.primary);
      _rays(canvas, p.accent.withValues(alpha: 0.45), 14);
    case 'bg_guild_slate':
      _radial(canvas, p.accent, p.primary);
      final line = strokePaint(p.accent.withValues(alpha: 0.25), 3);
      for (var x = -100.0; x < 100; x += 18) {
        canvas.drawLine(Offset(x, 100), Offset(x + 100, 0), line);
      }
    default:
      _radial(canvas, p.primary, p.accent);
      _rays(canvas, kMascotPaper.withValues(alpha: 0.18), 10);
  }
}

void _linear(Canvas canvas, Color top, Color bottom) => canvas.drawRect(
  _all,
  Paint()
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [top, bottom],
    ).createShader(_all),
);

void _radial(Canvas canvas, Color center, Color edge) => canvas.drawRect(
  _all,
  Paint()
    ..shader = RadialGradient(
      radius: 0.72,
      colors: [center, edge],
    ).createShader(_all),
);

void _rays(Canvas canvas, Color color, int count) {
  final paint = fillPaint(color);
  for (var i = 0; i < count; i++) {
    final a = i * 2 * math.pi / count;
    canvas.drawPath(
      polygon([
        kMascotCenter,
        kMascotCenter + Offset.fromDirection(a, 75),
        kMascotCenter + Offset.fromDirection(a + math.pi / count * 0.7, 75),
      ]),
      paint,
    );
  }
}

void _petal(Canvas canvas, Offset at, double r, double angle, Color color) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(angle)
    ..drawPath(
      Path()
        ..moveTo(0, -r)
        ..quadraticBezierTo(r, -r * 0.3, 0, r)
        ..quadraticBezierTo(-r, -r * 0.3, 0, -r),
      fillPaint(color.withValues(alpha: 0.7)),
    )
    ..restore();
}
