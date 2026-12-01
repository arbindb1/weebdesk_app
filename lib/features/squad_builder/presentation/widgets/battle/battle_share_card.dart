import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/sharing/share_card_frame.dart';
import '../../../domain/battle_duel.dart';
import 'matchup_row.dart';

/// Headline for the overall winner.
String battleHeadline(DuelOutcome outcome) => switch (outcome) {
  DuelOutcome.you => 'YOU WIN!',
  DuelOutcome.rival => 'RIVAL WINS',
  DuelOutcome.draw => 'DRAW!',
};

/// 9:16 result card body; render inside a [ShareCardFrame].
class BattleShareCard extends StatelessWidget {
  const BattleShareCard({super.key, required this.duels});

  final List<BattleDuel> duels;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    return Padding(
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            battleHeadline(matchOutcome(duels)),
            textAlign: TextAlign.center,
            style: text.displayMedium,
          ),
          Text(
            'Squad Auction  ·  '
            '${duelWins(duels, DuelOutcome.you)} — '
            '${duelWins(duels, DuelOutcome.rival)}',
            textAlign: TextAlign.center,
            style: text.titleMedium!.tabular,
          ),
          const SizedBox(height: 12),
          for (final duel in duels)
            Expanded(child: MatchupRow(duel: duel, precached: true)),
        ],
      ),
    );
  }
}
