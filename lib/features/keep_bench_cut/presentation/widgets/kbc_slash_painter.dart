import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Bold diagonal slash, drawn from top right to bottom left as [progress]
/// goes from 0 to 1.
class KbcSlashPainter extends CustomPainter {
  const KbcSlashPainter({
    required this.progress,
    required this.color,
    required this.edge,
  });

  final double progress;
  final Color color;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final start = Offset(size.width * 0.94, size.height * 0.06);
    final end = Offset(
      lerpDouble(start.dx, size.width * 0.06, progress)!,
      lerpDouble(start.dy, size.height * 0.94, progress)!,
    );
    final width = size.shortestSide * 0.08;
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(start, end, stroke(edge, width + 4))
      ..drawLine(start, end, stroke(color, width));
  }

  @override
  bool shouldRepaint(KbcSlashPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.edge != edge;
}
