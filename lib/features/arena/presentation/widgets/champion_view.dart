import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/arena_run_state.dart';
import 'champion_actions.dart';
import 'champion_card.dart';

/// Preview of the shareable card with Save, Share, and a fresh bracket.
class ChampionView extends StatelessWidget {
  const ChampionView({super.key, required this.run, required this.onRestart});

  final ArenaRunState run;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final champion = run.champion!;
    final card = ChampionCard(champion: champion, rounds: run.rounds);

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Semantics(
              label: 'Champion: ${champion.title}',
              child: FittedBox(
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border.all(color: t.arena, width: 2),
                  ),
                  child: ShareCardFrame(child: card),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ChampionActions(champion: champion, card: card),
          const SizedBox(height: 12),
          ArcadeButton(
            key: const Key('arena-restart'),
            label: 'New bracket',
            icon: Icons.replay,
            accent: t.arena,
            variant: ArcadeButtonVariant.outline,
            onPressed: onRestart,
          ),
        ],
      ),
    );
  }
}
