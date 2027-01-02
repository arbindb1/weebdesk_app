import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Shared geometry. Every layer is drawn on a 100 x 100 canvas, and anything
/// that matters stays inside its inscribed circle.
const Offset kMascotCenter = Offset(50, 50);

const Color kMascotInk = ArcadePalette.ink;
const Color kMascotPaper = ArcadePalette.surface;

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

Path roundedBox(Rect rect, double radius) =>
    Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));

/// A teardrop flame, [r] wide each way from [at].
Path flamePath(Offset at, double r) => Path()
  ..moveTo(at.dx, at.dy - r * 1.5)
  ..quadraticBezierTo(at.dx + r * 0.2, at.dy - r * 0.6, at.dx + r, at.dy)
  ..quadraticBezierTo(at.dx + r, at.dy + r, at.dx, at.dy + r)
  ..quadraticBezierTo(at.dx - r, at.dy + r, at.dx - r, at.dy)
  ..quadraticBezierTo(at.dx - r * 0.4, at.dy - r * 0.6, at.dx, at.dy - r * 1.5)
  ..close();

/// [sticker] with the white cut-out edge of the artwork round it. For shapes
/// that make up the silhouette.
void outlined(Canvas canvas, Path path, Color color, [double width = 1.5]) {
  canvas.drawPath(path, strokePaint(const Color(0xFFFFFFFF), width + 2.2));
  sticker(canvas, path, color, width);
}
