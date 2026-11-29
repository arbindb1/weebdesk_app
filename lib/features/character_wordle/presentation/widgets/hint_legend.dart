import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/attribute_hint.dart';
import 'hint_tile.dart';

/// Key for the tile colors and arrows.
class HintLegend extends StatelessWidget {
  const HintLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText.labelSmall;

    Widget swatch(HintMatch m, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: m.fill(t),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: t.ink, width: 1.5),
          ),
          child: Icon(m.icon, size: 12, color: t.ink),
        ),
        const SizedBox(width: 4),
        Text(label, style: text),
      ],
    );

    return Wrap(
      spacing: 12,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        swatch(HintMatch.exact, 'Exact'),
        swatch(HintMatch.close, 'Close'),
        swatch(HintMatch.miss, 'Miss'),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.arrow_upward_rounded, size: 14, color: t.ink),
            Icon(Icons.arrow_downward_rounded, size: 14, color: t.ink),
            const SizedBox(width: 4),
            Flexible(child: Text('Mystery higher / lower', style: text)),
          ],
        ),
      ],
    );
  }
}
