import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../domain/bomb_fuse.dart';

/// Sticker bomb whose heartbeat and color follow the [BombStage].
class BombVisual extends StatefulWidget {
  const BombVisual({super.key, required this.stage});

  final BombStage stage;

  @override
  State<BombVisual> createState() => _BombVisualState();
}

class _BombVisualState extends State<BombVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _beat();
  }

  @override
  void didUpdateWidget(BombVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage != widget.stage) _beat();
  }

  /// One swell and one shrink per haptic tick.
  void _beat() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse
        ..stop()
        ..value = 0;
      return;
    }
    _pulse.repeat(reverse: true, period: widget.stage.beat ~/ 2);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final (fill, swell) = switch (widget.stage) {
      BombStage.calm => (t.posterSnipe, 0.05),
      BombStage.fast => (t.connections, 0.09),
      BombStage.frantic => (t.redFlag, 0.14),
    };

    return ScaleTransition(
      scale: Tween<double>(
        begin: 1 - swell,
        end: 1,
      ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
      child: AspectRatio(
        aspectRatio: 1,
        child: CustomPaint(
          painter: _BombPainter(fill: fill, ink: t.ink, spark: t.dailyDrop),
        ),
      ),
    );
  }
}

class _BombPainter extends CustomPainter {
  const _BombPainter({
    required this.fill,
    required this.ink,
    required this.spark,
  });

  final Color fill;
  final Color ink;
  final Color spark;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(2, s * 0.025)
      ..strokeCap = StrokeCap.round;
    final center = Offset(s * 0.45, s * 0.6);
    final radius = s * 0.34;

    // Hard sticker shadow, then the body.
    canvas.drawCircle(
      center + Offset(s * 0.03, s * 0.03),
      radius,
      Paint()..color = ink,
    );
    canvas.drawCircle(center, radius, Paint()..color = fill);
    canvas.drawCircle(center, radius, line);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.7),
      pi * 1.05,
      pi * 0.35,
      false,
      line,
    );

    // Cap on the upper right.
    canvas.save();
    canvas.translate(s * 0.68, s * 0.36);
    canvas.rotate(pi / 4);
    final cap = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * 0.2, height: s * 0.13),
      Radius.circular(s * 0.02),
    );
    canvas.drawRRect(cap, Paint()..color = fill);
    canvas.drawRRect(cap, line);
    canvas.restore();

    final tip = Offset(s * 0.86, s * 0.14);
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.72, s * 0.31)
        ..quadraticBezierTo(s * 0.72, s * 0.12, tip.dx, tip.dy),
      line,
    );

    final star = Path();
    for (var i = 0; i < 16; i++) {
      final r = i.isEven ? s * 0.12 : s * 0.05;
      final a = i * pi / 8;
      final point = tip + Offset(cos(a) * r, sin(a) * r);
      i == 0
          ? star.moveTo(point.dx, point.dy)
          : star.lineTo(point.dx, point.dy);
    }
    star.close();
    canvas.drawPath(star, Paint()..color = spark);
    canvas.drawPath(star, line);
  }

  @override
  bool shouldRepaint(_BombPainter old) =>
      old.fill != fill || old.ink != ink || old.spark != spark;
}
