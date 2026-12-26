import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/match_models.dart';
import '../match_style.dart';

/// Elo over the last ranked matches. With fewer than 2 points it shows a flat
/// baseline and a hint instead.
class EloSparklineChart extends StatelessWidget {
  const EloSparklineChart({super.key, required this.trend});

  final List<EloTrendPoint> trend;

  static const double height = 110;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final empty = trend.length < 2;

    return ArcadeTile(
      key: const Key('elo-sparkline'),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ELO TREND', style: text.labelSmall),
          const SizedBox(height: 6),
          SizedBox(
            height: height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: Semantics(
                    label: empty
                        ? 'No Elo graph yet'
                        : 'Elo trend over ${trend.length} matches',
                    child: CustomPaint(
                      painter: _SparklinePainter(
                        points: trend,
                        line: t.ink,
                        fill: t.aniGrid,
                        label: t.inkMuted,
                        labelStyle: text.labelSmall!,
                      ),
                    ),
                  ),
                ),
                if (empty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: t.pillRadius,
                      border: t.outline,
                    ),
                    child: Text(
                      'Ranked 1v1 unlocks your live Elo graph',
                      style: text.labelMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.points,
    required this.line,
    required this.fill,
    required this.label,
    required this.labelStyle,
  });

  final List<EloTrendPoint> points;
  final Color line;
  final Color fill;
  final Color label;
  final TextStyle labelStyle;

  static const double _padX = 8;
  static const double _padTop = 14;
  static const double _padBottom = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (points.length < 2) {
      final y = size.height / 2;
      canvas.drawLine(
        Offset(_padX, y),
        Offset(size.width - _padX, y),
        linePaint..color = line.withValues(alpha: 0.3),
      );
      return;
    }

    final values = [for (final p in points) p.eloAfter];
    var lo = values.reduce((a, b) => a < b ? a : b);
    var hi = values.reduce((a, b) => a > b ? a : b);
    if (hi == lo) {
      hi += 1;
      lo -= 1;
    }
    final w = size.width - _padX * 2;
    final h = size.height - _padTop - _padBottom;
    Offset at(int i) => Offset(
      _padX + w * i / (points.length - 1),
      _padTop + h * (1 - (values[i] - lo) / (hi - lo)),
    );
    final pts = [for (var i = 0; i < points.length; i++) at(i)];

    // Smooth line through the points (horizontal-tangent cubic segments).
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      final mid = (a.dx + b.dx) / 2;
      path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }

    final area = Path.from(path)
      ..lineTo(pts.last.dx, size.height - _padBottom)
      ..lineTo(pts.first.dx, size.height - _padBottom)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [fill.withValues(alpha: 0.55), fill.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(path, linePaint);

    for (var i = 0; i < pts.length; i++) {
      final delta = points[i].eloDelta;
      final color = delta > 0
          ? kWinColor
          : (delta < 0 ? kLossColor : kDrawColor);
      canvas.drawCircle(pts[i], 4.5, Paint()..color = color);
      canvas.drawCircle(
        pts[i],
        4.5,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    _drawLabel(canvas, '$hi', Offset(_padX, 0));
    _drawLabel(canvas, '$lo', Offset(_padX, size.height - 12));
  }

  void _drawLabel(Canvas canvas, String s, Offset o) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: labelStyle.copyWith(color: label, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o);
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.points != points || old.line != line || old.fill != fill;
}
