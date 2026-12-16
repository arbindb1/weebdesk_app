import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Shared geometry. Every layer is drawn on a 100 x 100 canvas, and anything
/// that matters stays inside its inscribed circle.
const Offset kMascotCenter = Offset(50, 50);

const Color kMascotInk = ArcadePalette.ink;
const Color kMascotPaper = ArcadePalette.surface;

/// The mochi body, shared by the base and everything that wraps it.
Path mascotBodyPath() => Path()
  ..moveTo(50, 27)
  ..cubicTo(70, 27, 80, 46, 80, 64)
  ..cubicTo(80, 82, 68, 90, 50, 90)
  ..cubicTo(32, 90, 20, 82, 20, 64)
  ..cubicTo(20, 46, 30, 27, 50, 27)
  ..close();

Paint fillPaint(Color color) => Paint()..color = color;

Paint strokePaint(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Sticker look: flat fill plus an ink outline.
void sticker(Canvas canvas, Path path, Color color, [double width = 2]) {
  canvas
    ..drawPath(path, fillPaint(color))
    ..drawPath(path, strokePaint(kMascotInk, width));
}

Path polygon(List<Offset> points) => Path()..addPolygon(points, true);

Path circlePath(Offset center, double radius) =>
    Path()..addOval(Rect.fromCircle(center: center, radius: radius));

Path starPath(Offset center, double radius, {int points = 5}) {
  final inner = points == 4 ? radius * 0.34 : radius * 0.46;
  return polygon([
    for (var i = 0; i < points * 2; i++)
      center +
          Offset.fromDirection(
            -math.pi / 2 + i * math.pi / points,
            i.isEven ? radius : inner,
          ),
  ]);
}
