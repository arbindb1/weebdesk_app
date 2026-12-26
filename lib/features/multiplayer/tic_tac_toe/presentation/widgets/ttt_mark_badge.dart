import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';

/// X is cyan/indigo, O is coral/amber.
const Color kTttXColor = Color(0xFF3B5BFF);
const Color kTttOColor = Color(0xFFFF6A3D);

Color tttMarkColor(String? mark) => mark == 'O' ? kTttOColor : kTttXColor;

/// Round `X` / `O` chip.
class TttMarkBadge extends StatelessWidget {
  const TttMarkBadge({super.key, required this.mark, this.size = 20});

  final String? mark;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final color = tttMarkColor(mark);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: t.ink, width: 1.5),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 6),
        ],
      ),
      child: Text(
        mark ?? '?',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.6,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
    );
  }
}
