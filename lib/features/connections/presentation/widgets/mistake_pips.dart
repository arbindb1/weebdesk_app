import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// "Mistakes left" with one filled pip per remaining mistake.
class MistakePips extends StatelessWidget {
  const MistakePips({
    super.key,
    required this.left,
    required this.total,
    this.showLabel = true,
  });

  final int left;
  final int total;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      label: '$left of $total mistakes left',
      excludeSemantics: true,
      child: Row(
        key: const Key('connections-pips'),
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showLabel) ...[
            Flexible(
              child: Text(
                'MISTAKES LEFT',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.arcadeText.labelSmall,
              ),
            ),
            const SizedBox(width: 8),
          ],
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            Container(
              key: Key('connections-pip-$i-${i < left ? 'on' : 'off'}'),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                // Filled vs hollow: shape, not just color, shows what is left.
                color: i < left ? t.ink : t.surface,
                shape: BoxShape.circle,
                border: Border.all(color: t.ink, width: 2),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
