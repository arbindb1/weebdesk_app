import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../../core/ui/arcade_section_title.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../blind_rank/presentation/widgets/card_export_buttons.dart';
import '../../application/character_wordle_controller.dart';
import 'wordle_board_view.dart';
import 'wordle_result_hero.dart';
import 'wordle_share_card.dart';

/// End state: result, the full board, then the share card with Save + Share.
class WordleResultView extends ConsumerWidget {
  const WordleResultView({super.key, required this.session});

  final WordleSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final board = session.board;
    final streak = ref
        .watch(arcadeStateControllerProvider)
        .bonus(ArcadeMode.characterWordle.name)
        .streak;
    final card = WordleShareCard(
      board: board,
      puzzleNumber: session.puzzle!.number,
      dateKey: session.dateKey,
      streak: streak,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
            children: [
              WordleResultHero(board: board, answer: session.answer),
              const SizedBox(height: 16),
              WordleBoardView(board: board, animateLatest: true),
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
                filePrefix: 'character_wordle',
                accent: t.characterWordle,
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 12),
          child: NextGameButton(
            current: ArcadeMode.characterWordle,
            accent: t.characterWordle,
          ),
        ),
      ],
    );
  }
}
