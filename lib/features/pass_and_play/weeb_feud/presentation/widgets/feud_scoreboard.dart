import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_pill_tag.dart';
import '../../application/weeb_feud_state.dart';

/// Both team scores, then round, multiplier and pot.
class FeudScoreboard extends StatelessWidget {
  const FeudScoreboard({super.key, required this.game, required this.accent});

  final WeebFeudState game;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    // After the bank the pot is what was paid out, not the tiles still showing.
    final pot = game.phase == FeudPhase.roundOver
        ? game.results.last.points
        : game.pot;

    return Column(
      spacing: 8,
      children: [
        Row(
          spacing: 10,
          children: [
            for (var team = 0; team < 2; team++)
              Expanded(
                child: _TeamScore(
                  name: game.teamName(team),
                  score: game.score(team),
                  active: game.activeTeam == team,
                  accent: accent,
                ),
              ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            Flexible(
              child: Text(
                'Round ${game.index + 1} / ${game.totalRounds}',
                style: text.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ArcadePillTag('${game.multiplier}x'),
            const Spacer(),
            Text('Pot $pot', style: text.titleLarge!.tabular),
          ],
        ),
        if (game.offline)
          const Align(
            alignment: Alignment.centerLeft,
            child: ArcadePillTag('Offline deck'),
          ),
      ],
    );
  }
}

class _TeamScore extends StatelessWidget {
  const _TeamScore({
    required this.name,
    required this.score,
    required this.active,
    required this.accent,
  });

  final String name;
  final int score;
  final bool active;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      container: true,
      selected: active,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? accent : t.surface,
          borderRadius: t.borderRadius,
          border: t.outline,
          boxShadow: active ? t.hardShadow : null,
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                // The highlight is never signalled by color alone.
                if (active)
                  Icon(Icons.play_arrow_rounded, size: 16, color: t.ink),
                Flexible(
                  child: Text(
                    name,
                    style: context.arcadeText.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Text('$score', style: context.arcadeText.headlineMedium!.tabular),
          ],
        ),
      ),
    );
  }
}
