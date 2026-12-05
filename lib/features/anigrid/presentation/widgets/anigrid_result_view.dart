import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/ui/arcade_section_title.dart';
import '../../../blind_rank/presentation/widgets/card_export_buttons.dart';
import '../../application/anigrid_controller.dart';
import 'anigrid_board_view.dart';
import 'anigrid_score_hero.dart';
import 'anigrid_share_card.dart';
import 'grid_corner_stat.dart';

/// End state: score, the filled board, then the share card with Save + Share.
class AniGridResultView extends StatelessWidget {
  const AniGridResultView({super.key, required this.session});

  final AniGridSession session;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final board = session.board;
    final puzzle = session.puzzle!;
    final card = AniGridShareCard(
      puzzle: puzzle,
      board: board,
      dateKey: session.dateKey,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
            children: [
              AniGridScoreHero(board: board),
              const SizedBox(height: 20),
              AniGridBoardView(
                puzzle: puzzle,
                board: board,
                accent: t.aniGrid,
                corner: GridCornerStat(
                  value: '${board.guessesUsed}',
                  caption: 'guesses',
                  semanticLabel: '${board.guessesUsed} guesses used',
                ),
              ),
              const SizedBox(height: 24),
              const ArcadeSectionTitle('Share card'),
              const SizedBox(height: 16),
              Center(
                child: SizedBox(
                  height: 420,
                  child: AspectRatio(
                    aspectRatio: 9 / 16,
                    child: Container(
                      foregroundDecoration: BoxDecoration(
                        borderRadius: t.borderRadius,
                        border: t.outline,
                      ),
                      decoration: BoxDecoration(borderRadius: t.borderRadius),
                      clipBehavior: Clip.antiAlias,
                      child: FittedBox(child: ShareCardFrame(child: card)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CardExportButtons(
                card: card,
                filePrefix: 'anigrid',
                accent: t.aniGrid,
                precache: card.images,
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 12),
          child: NextGameButton(current: ArcadeMode.aniGrid, accent: t.aniGrid),
        ),
      ],
    );
  }
}
