import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/seal_game.dart';

/// The foe, its name and its health pips. It flinches when [hurt].
class FoeView extends StatelessWidget {
  const FoeView({
    super.key,
    required this.foe,
    required this.size,
    required this.hurt,
  });

  final Foe foe;
  final double size;
  final bool hurt;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final quick = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final color = switch (foe.kind) {
      FoeKind.slime => t.groupPurple,
      FoeKind.wisp => t.groupBlue,
      FoeKind.kappa => t.groupGreen,
      FoeKind.oni => t.redFlag,
    };
    return Semantics(
      label: '${foe.kind.label}, ${foe.hp} of ${foe.maxHp} health',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSlide(
            duration: quick,
            offset: Offset(hurt ? 0.12 : 0, 0),
            child: AnimatedOpacity(
              duration: quick,
              opacity: foe.hp <= 0 ? 0.15 : 1,
              child: CustomPaint(
                size: Size.square(size),
                painter: _FoePainter(
                  kind: foe.kind,
                  color: color,
                  ink: t.ink,
                  paper: t.surface,
                  hurt: hurt,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < foe.maxHp; i++)
                Container(
                  width: 11,
                  height: 11,
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  decoration: BoxDecoration(
                    color: i < foe.hp ? t.redFlag : t.canvas,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: t.ink, width: 1.5),
                  ),
                ),
            ],
          ),
          Text(
            foe.isBoss ? 'BOSS: ${foe.kind.label}' : foe.kind.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.arcadeText.labelMedium,
          ),
        ],
      ),
    );
  }
}

class _FoePainter extends CustomPainter {
  const _FoePainter({
    required this.kind,
    required this.color,
    required this.ink,
    required this.paper,
    required this.hurt,
  });

  final FoeKind kind;
  final Color color;
  final Color ink;
  final Color paper;
  final bool hurt;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void shape(Path path, Color fill) => canvas
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(path, line);

    canvas.drawOval(
      const Rect.fromLTWH(18, 88, 64, 9),
      Paint()..color = ink.withValues(alpha: 0.15),
    );
    switch (kind) {
      case FoeKind.slime:
        shape(
          Path()
            ..moveTo(12, 86)
            ..cubicTo(6, 50, 34, 42, 50, 18)
            ..cubicTo(66, 42, 94, 50, 88, 86)
            ..quadraticBezierTo(50, 96, 12, 86)
            ..close(),
          color,
        );
        canvas.drawOval(
          const Rect.fromLTWH(26, 46, 12, 8),
          Paint()..color = paper.withValues(alpha: 0.8),
        );
      case FoeKind.wisp:
        shape(
          Path()
            ..moveTo(50, 6)
            ..cubicTo(60, 30, 88, 38, 82, 64)
            ..cubicTo(78, 88, 62, 92, 50, 92)
            ..cubicTo(38, 92, 22, 88, 18, 64)
            ..cubicTo(14, 44, 36, 40, 36, 24)
            ..quadraticBezierTo(46, 24, 50, 6)
            ..close(),
          color,
        );
        canvas.drawOval(
          const Rect.fromLTWH(32, 46, 36, 38),
          Paint()..color = paper.withValues(alpha: 0.55),
        );
      case FoeKind.kappa:
        shape(Path()..addOval(const Rect.fromLTWH(14, 26, 72, 66)), color);
        shape(
          Path()
            ..moveTo(18, 38)
            ..lineTo(28, 20)
            ..lineTo(38, 28)
            ..lineTo(50, 14)
            ..lineTo(62, 28)
            ..lineTo(72, 20)
            ..lineTo(82, 38)
            ..quadraticBezierTo(50, 26, 18, 38)
            ..close(),
          ink,
        );
        shape(Path()..addOval(const Rect.fromLTWH(32, 12, 36, 12)), paper);
      case FoeKind.oni:
        for (final side in const [-1.0, 1.0]) {
          shape(
            Path()
              ..moveTo(50 + side * 12, 30)
              ..quadraticBezierTo(50 + side * 18, 12, 50 + side * 36, 2)
              ..quadraticBezierTo(50 + side * 38, 24, 50 + side * 30, 38)
              ..close(),
            paper,
          );
        }
        shape(
          Path()..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(12, 26, 76, 66),
              const Radius.circular(30),
            ),
          ),
          color,
        );
    }

    final boss = kind == FoeKind.oni;
    for (final side in const [-1.0, 1.0]) {
      final x = 50 + side * 15;
      if (hurt) {
        canvas.drawPath(
          Path()
            ..moveTo(x + side * 6, 52)
            ..lineTo(x - side * 4, 58)
            ..lineTo(x + side * 6, 64),
          line,
        );
      } else {
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset(x, 58), width: 13, height: 16),
            Paint()..color = paper,
          )
          ..drawOval(
            Rect.fromCenter(center: Offset(x, 58), width: 13, height: 16),
            line,
          )
          ..drawCircle(Offset(x - 1.5, 59), 3.4, Paint()..color = ink);
        if (boss) {
          canvas.drawLine(
            Offset(x + side * 10, 43),
            Offset(x - side * 7, 51),
            line,
          );
        }
      }
    }
    final mouth = Path()
      ..moveTo(38, 74)
      ..quadraticBezierTo(50, hurt ? 68 : 82, 62, 74);
    canvas.drawPath(mouth, line);
    if (boss && !hurt) {
      for (final x in const [42.0, 58.0]) {
        shape(
          Path()
            ..moveTo(x - 3.5, 76)
            ..lineTo(x, 67)
            ..lineTo(x + 3.5, 76)
            ..close(),
          paper,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_FoePainter old) =>
      old.kind != kind || old.hurt != hurt || old.color != color;
}
