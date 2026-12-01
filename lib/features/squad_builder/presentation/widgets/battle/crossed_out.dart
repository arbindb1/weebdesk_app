import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';

/// The loser's look: grayscale, washed out, and crossed through in red.
/// [progress] draws the X from 0 to 1.
class CrossedOut extends StatelessWidget {
  const CrossedOut({super.key, required this.progress, required this.child});

  final Animation<double> progress;
  final Widget child;

  static const ColorFilter _grayscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return CustomPaint(
      foregroundPainter: _CrossPainter(
        progress: progress,
        color: t.redFlag,
        outline: t.ink,
      ),
      child: ColorFiltered(
        colorFilter: _grayscale,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(color: t.canvas.withValues(alpha: 0.45)),
          child: child,
        ),
      ),
    );
  }
}

class _CrossPainter extends CustomPainter {
  _CrossPainter({
    required this.progress,
    required this.color,
    required this.outline,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final value = progress.value;
    if (value <= 0) return;

    final width = (size.shortestSide * 0.09).clamp(3.0, 12.0);
    final box = (Offset.zero & size).deflate(size.shortestSide * 0.1);
    // One stroke per half of the animation.
    final strokes = [
      (box.topLeft, box.bottomRight, (value * 2).clamp(0.0, 1.0)),
      (box.topRight, box.bottomLeft, (value * 2 - 1).clamp(0.0, 1.0)),
    ];

    // Ink underneath keeps the red readable over any photo.
    for (final (fill, strokeWidth) in [(outline, width + 3), (color, width)]) {
      final paint = Paint()
        ..color = fill
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      for (final (from, to, drawn) in strokes) {
        if (drawn > 0) {
          canvas.drawLine(from, Offset.lerp(from, to, drawn)!, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CrossPainter old) =>
      old.progress != progress || old.color != color || old.outline != outline;
}
