import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// Rounded-square manga frame: pastel fill, 2px ink border, 2px offset shadow.
/// Matches [ArcadeSticker] proportions so mixed tiles read as one set.
class ArcadeIconFrame extends StatelessWidget {
  const ArcadeIconFrame({
    super.key,
    required this.color,
    required this.child,
    this.size = 44,
  });

  final Color color;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * 0.26),
          border: Border.all(color: t.ink, width: 2),
          boxShadow: [BoxShadow(color: t.ink, offset: const Offset(2, 2))],
        ),
        child: child,
      ),
    );
  }
}
