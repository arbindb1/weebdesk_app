import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// White corner tile with a big number over a tiny caption, e.g. "9 / LEFT".
class GridCornerStat extends StatelessWidget {
  const GridCornerStat({
    super.key,
    required this.value,
    required this.caption,
    required this.semanticLabel,
  });

  final String value;
  final String caption;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(t.radius / 2),
          border: Border.all(color: t.ink, width: 2),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value, style: text.headlineSmall!.tabular),
              Text(
                caption.toUpperCase(),
                style: text.labelSmall!.copyWith(fontSize: 9, height: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
