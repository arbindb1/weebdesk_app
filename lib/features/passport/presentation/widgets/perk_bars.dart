import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/character_matcher.dart';

/// Four horizontal perk bars that fill in on first show.
class PerkBars extends StatelessWidget {
  const PerkBars({super.key, required this.perks, this.dense = false});

  final PerkScores perks;

  /// Tighter rows for the 9:16 export card.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final rows = <(String, int, Color)>[
      ('IQ', perks.iq, t.aniGrid),
      ('CHAOS', perks.chaos, t.redFlag),
      ('GREED', perks.greed, t.dailyDrop),
      ('HEART', perks.heart, t.blindRank),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, r) in rows.indexed) ...[
          if (i > 0) SizedBox(height: dense ? 6 : 8),
          _PerkBar(label: r.$1, value: r.$2, color: r.$3),
        ],
      ],
    );
  }
}

class _PerkBar extends StatelessWidget {
  const _PerkBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 700);

    return Semantics(
      label: '$label $value out of 100',
      excludeSemantics: true,
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              label,
              maxLines: 1,
              style: text.labelMedium!.copyWith(letterSpacing: 0.8),
            ),
          ),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: value / 100),
              duration: duration,
              curve: Curves.easeOutCubic,
              builder: (context, fill, _) => Container(
                height: 14,
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: t.pillRadius,
                  border: Border.all(color: t.ink, width: t.borderWidth),
                ),
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: fill.clamp(0.0, 1.0),
                  child: ColoredBox(color: color),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '$value',
              textAlign: TextAlign.end,
              style: text.labelMedium!.tabular,
            ),
          ),
        ],
      ),
    );
  }
}
