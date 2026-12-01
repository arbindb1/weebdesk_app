import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../domain/battle_duel.dart';
import 'battle_fighter_card.dart';

/// Two fighter cards with a manga VS badge between them.
class BattleFaceOff extends StatelessWidget {
  const BattleFaceOff({super.key, required this.duel, required this.decided});

  final BattleDuel duel;

  /// Shows the winner and loser treatments.
  final bool decided;

  FighterResult _result(DuelOutcome side) {
    final outcome = duel.outcome;
    if (!decided || outcome == DuelOutcome.draw) return FighterResult.pending;
    return outcome == side ? FighterResult.won : FighterResult.lost;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Center(
      child: ConstrainedBox(
        // Keeps portrait proportions on tall screens.
        constraints: const BoxConstraints(maxHeight: 280),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: BattleFighterCard(
                character: duel.you,
                accent: t.arena,
                result: _result(DuelOutcome.you),
              ),
            ),
            SizedBox(
              width: 48,
              child: Center(
                child: Transform.rotate(
                  angle: -0.14,
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.dailyDrop,
                      shape: BoxShape.circle,
                      border: t.outline,
                      boxShadow: t.hardShadow,
                    ),
                    child: Text(
                      'VS',
                      textScaler: TextScaler.noScaling,
                      style: context.arcadeText.titleLarge,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: BattleFighterCard(
                character: duel.rival,
                accent: t.malClash,
                result: _result(DuelOutcome.rival),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
