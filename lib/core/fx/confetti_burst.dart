import 'dart:math';

import 'package:flutter/material.dart';

/// One-shot confetti shower drawn from [progress] (0 → 1). Pure painter:
/// the same [seed] always draws the same burst.
class ConfettiBurst extends StatelessWidget {
  const ConfettiBurst({
    super.key,
    required this.progress,
    required this.colors,
    required this.seed,
  });

  final Animation<double> progress;
  final List<Color> colors;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(progress, colors, seed),
        ),
      ),
    );
  }
}

class _Piece {
  _Piece(Random r, this.color)
    : x = r.nextDouble(),
      vx = (r.nextDouble() - 0.5) * 260,
      vy = 120 + r.nextDouble() * 260,
      spin = (r.nextDouble() - 0.5) * 14,
      w = 7 + r.nextDouble() * 6,
      h = 10 + r.nextDouble() * 8,
      delay = r.nextDouble() * 0.25;

  final double x;
  final double vx;
  final double vy;
  final double spin;
  final double w;
  final double h;
  final double delay;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress, List<Color> colors, int seed)
    : _pieces = _make(colors, seed),
      super(repaint: progress);

  static const int _count = 90;

  /// Seconds of simulated fall over the whole animation.
  static const double _duration = 1.8;
  static const double _gravity = 520;

  final Animation<double> progress;
  final List<_Piece> _pieces;

  static List<_Piece> _make(List<Color> colors, int seed) {
    final r = Random(seed);
    return [
      for (var i = 0; i < _count; i++) _Piece(r, colors[i % colors.length]),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value;
    if (p <= 0 || p >= 1) return;
    final paint = Paint();
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFF141414);

    for (final piece in _pieces) {
      final local = ((p - piece.delay) / (1 - piece.delay)).clamp(0.0, 1.0);
      if (local == 0) continue;
      final t = local * _duration;
      final dx = piece.x * size.width + piece.vx * t;
      final dy = -24 + piece.vy * t + 0.5 * _gravity * t * t;
      if (dy > size.height + 24) continue;

      final fade = local > 0.8 ? (1 - local) / 0.2 : 1.0;
      paint.color = piece.color.withValues(alpha: fade);
      border.color = border.color.withValues(alpha: fade);

      canvas
        ..save()
        ..translate(dx, dy)
        ..rotate(piece.spin * t);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: piece.w, height: piece.h),
        const Radius.circular(2),
      );
      canvas
        ..drawRRect(rect, paint)
        ..drawRRect(rect, border)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old._pieces != _pieces;
}
