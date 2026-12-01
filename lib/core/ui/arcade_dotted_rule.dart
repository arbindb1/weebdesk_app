import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// Row of small round dots, like a ticket perforation. Fills available width.
class ArcadeDottedRule extends StatelessWidget {
  const ArcadeDottedRule({super.key, this.color});

  /// Defaults to the divider token.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 4,
      child: CustomPaint(
        painter: _DotsPainter(color ?? context.arcade.divider),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);

  final Color color;

  static const double _dot = 4;
  static const double _gap = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final cy = size.height / 2;
    for (var x = _dot / 2; x <= size.width - _dot / 2; x += _dot + _gap) {
      canvas.drawCircle(Offset(x, cy), _dot / 2, paint);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}
