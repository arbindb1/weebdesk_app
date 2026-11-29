import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/anigrid_board.dart';
import '../../domain/anigrid_puzzle.dart';
import 'anigrid_board_view.dart';
import 'anigrid_score_hero.dart';
import 'grid_corner_stat.dart';
import 'grid_poster.dart';

/// 9:16 filled grid with the Rarity Score. Pure; wrap in a [ShareCardFrame]
/// for preview or export.
class AniGridShareCard extends StatelessWidget {
  const AniGridShareCard({
    super.key,
    required this.puzzle,
    required this.board,
    required this.dateKey,
  });

  final AniGridPuzzle puzzle;
  final AniGridBoard board;
  final String dateKey;

  /// Posters to precache before capture.
  List<ImageProvider> get images => [
    for (final p in board.cells.whereType<GridPlacement>())
      ?GridPoster.providerFor(p.anime),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final number = puzzle.number > 0 ? '#${puzzle.number}' : dateKey;

    return Padding(
      key: const Key('anigrid-share-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text('ANIGRID', style: text.displayMedium, maxLines: 1),
              ),
              Text(number, style: text.labelMedium!.tabular),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: AniGridBoardView(
              puzzle: puzzle,
              board: board,
              accent: t.aniGrid,
              corner: GridCornerStat(
                value: '${board.guessesUsed}',
                caption: 'guesses',
                semanticLabel: '${board.guessesUsed} guesses used',
              ),
            ),
          ),
          const SizedBox(height: 12),
          AniGridScoreHero(board: board, big: true),
        ],
      ),
    );
  }
}
