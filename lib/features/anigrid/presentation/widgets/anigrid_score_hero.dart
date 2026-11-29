import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/anigrid_board.dart';

/// Accent block with the total Rarity Score and cells filled.
class AniGridScoreHero extends StatelessWidget {
  const AniGridScoreHero({super.key, required this.board, this.big = false});

  final AniGridBoard board;

  /// Larger type for the share card.
  final bool big;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: big ? 10 : 14),
      decoration: BoxDecoration(
        color: t.aniGrid,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('RARITY SCORE', style: text.labelMedium),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${board.rarityScoreRounded}',
                    key: const Key('anigrid-score'),
                    style:
                        (big ? text.displayMedium : text.displaySmall)!.tabular,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${board.correctCount}/${board.cells.length}',
            style: text.headlineSmall!.tabular,
            semanticsLabel:
                '${board.correctCount} of ${board.cells.length} cells',
          ),
        ],
      ),
    );
  }
}
