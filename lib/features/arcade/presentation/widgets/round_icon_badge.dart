import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// White circle with an ink outline holding an icon.
class RoundIconBadge extends StatelessWidget {
  const RoundIconBadge({super.key, required this.icon, this.size = 52});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: t.surface,
        shape: BoxShape.circle,
        border: Border.all(color: t.ink, width: t.borderWidth),
      ),
      child: Icon(icon, color: t.ink, size: size * 0.5),
    );
  }
}
