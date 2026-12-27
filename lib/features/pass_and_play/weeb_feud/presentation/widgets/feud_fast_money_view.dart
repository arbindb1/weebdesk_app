import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/fx/arcade_fx.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_tile.dart';
import '../../application/weeb_feud_controller.dart';
import '../../application/weeb_feud_state.dart';
import 'feud_answer_tile.dart';

/// The winners' finale: one guess per question, marked by the host. A question
/// with nothing marked scores nothing.
class FeudFastMoneyView extends StatelessWidget {
  const FeudFastMoneyView({
    super.key,
    required this.game,
    required this.controller,
    required this.accent,
  });

  final WeebFeudState game;
  final WeebFeudController controller;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final gutter = context.arcade.gutter;
    final text = context.arcadeText;
    final question = game.fastMoney[game.fastIndex];
    final picked = game.fastPicks[game.fastIndex];
    final last = game.fastIndex == game.fastMoney.length - 1;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: Column(
            spacing: 4,
            children: [
              Text(
                'Fast Money · ${game.teamName(game.winner!)}',
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Question ${game.fastIndex + 1} / '
                      '${game.fastMoney.length}',
                      style: text.titleMedium,
                    ),
                  ),
                  Text(
                    'Total ${game.fastScore}',
                    style: text.titleLarge!.tabular,
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey(game.fastIndex),
            padding: EdgeInsets.fromLTRB(gutter, 10, gutter, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                ArcadeTile(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    question.question,
                    textAlign: TextAlign.center,
                    style: text.titleLarge,
                  ),
                ),
                for (var i = 0; i < question.answers.length; i++)
                  FeudAnswerTile(
                    key: Key('feud-fast-${game.fastIndex}-$i'),
                    answer: question.answers[i],
                    position: i + 1,
                    face: picked == i
                        ? FeudTileFace.revealed
                        : game.peek
                        ? FeudTileFace.peek
                        : FeudTileFace.hidden,
                    accent: accent,
                    onReveal: () {
                      ArcadeFx.of(context).hit();
                      controller.pickFast(i);
                    },
                    onUndo: () => controller.pickFast(i),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 10),
          child: SizedBox(
            width: double.infinity,
            child: ArcadeButton(
              key: const Key('feud-fast-next'),
              label: last
                  ? 'Finish Fast Money'
                  : picked == null
                  ? 'No Match, Next'
                  : 'Next Question',
              accent: accent,
              onPressed: controller.nextFast,
            ),
          ),
        ),
      ],
    );
  }
}
