import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/fx/arcade_fx.dart';
import '../../../../../core/ui/arcade_tile.dart';
import '../../application/weeb_feud_controller.dart';
import '../../application/weeb_feud_state.dart';
import 'feud_answer_tile.dart';
import 'feud_host_controls.dart';
import 'feud_scoreboard.dart';

/// Scoreboard on top, survey in the middle (scrolls on short screens), host
/// buttons pinned below.
class FeudBoardView extends StatelessWidget {
  const FeudBoardView({
    super.key,
    required this.game,
    required this.controller,
    required this.accent,
  });

  final WeebFeudState game;
  final WeebFeudController controller;
  final Color accent;

  FeudTileFace _faceOf(int i) {
    if (game.revealed.contains(i)) return FeudTileFace.revealed;
    if (game.showAll) return FeudTileFace.missed;
    return game.peek ? FeudTileFace.peek : FeudTileFace.hidden;
  }

  @override
  Widget build(BuildContext context) {
    final gutter = context.arcade.gutter;
    final live = game.phase != FeudPhase.roundOver;
    final canUndo = live || game.clearedFrom != null;
    final answers = game.question.answers;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: FeudScoreboard(game: game, accent: accent),
        ),
        Expanded(
          child: SingleChildScrollView(
            // A new round starts at the top.
            key: ValueKey(game.index),
            padding: EdgeInsets.fromLTRB(gutter, 10, gutter, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                ArcadeTile(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    game.question.prompt,
                    textAlign: TextAlign.center,
                    style: context.arcadeText.titleLarge,
                  ),
                ),
                for (var i = 0; i < answers.length; i++)
                  FeudAnswerTile(
                    key: Key('feud-tile-$i'),
                    answer: answers[i],
                    position: i + 1,
                    face: _faceOf(i),
                    accent: accent,
                    onReveal: live
                        ? () {
                            final fx = ArcadeFx.of(context);
                            if (controller.reveal(i)) fx.hit();
                          }
                        : null,
                    onUndo: canUndo ? () => controller.undoReveal(i) : null,
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 10),
          child: FeudHostControls(
            game: game,
            controller: controller,
            accent: accent,
          ),
        ),
      ],
    );
  }
}
