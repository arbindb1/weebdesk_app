import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../domain/battle_duel.dart';

/// Five stat rows revealed one at a time, with a running tally.
class StatCompare extends StatelessWidget {
  const StatCompare({
    super.key,
    required this.duel,
    required this.revealed,
    required this.decided,
  });

  final BattleDuel duel;

  /// How many of [kBattleStats] are showing.
  final int revealed;
  final bool decided;

  @override
  Widget build(BuildContext context) {
    final tally =
        '${duel.statWins(DuelOutcome.you, revealed)} - '
        '${duel.statWins(DuelOutcome.rival, revealed)}';
    final note = !decided
        ? ''
        : duel.outcome == DuelOutcome.draw
        ? '  ·  DRAW'
        : duel.wasTieBreak
        ? '  ·  TIE-BREAK'
        : '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        for (var i = 0; i < kBattleStats.length; i++)
          _StatRow(duel: duel, index: i, shown: i < revealed),
        Semantics(
          liveRegion: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$tally$note',
              style: context.arcadeText.titleLarge!.tabular,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.duel,
    required this.index,
    required this.shown,
  });

  final BattleDuel duel;
  final int index;
  final bool shown;

  @override
  Widget build(BuildContext context) {
    final stat = kBattleStats[index];
    final outcome = duel.statOutcome(index);

    Widget value(int? number, DuelOutcome side) => Expanded(
      child: _StatValue(
        text: shown ? '${number ?? 0}' : '·',
        highlighted: shown && outcome == side,
        dimmed: shown && outcome != side && outcome != DuelOutcome.draw,
      ),
    );

    return Row(
      children: [
        value(duel.you.stats[stat.key], DuelOutcome.you),
        SizedBox(
          width: 52,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(stat.label, style: context.arcadeText.titleSmall),
          ),
        ),
        value(duel.rival.stats[stat.key], DuelOutcome.rival),
      ],
    );
  }
}

class _StatValue extends StatelessWidget {
  const _StatValue({
    required this.text,
    required this.highlighted,
    required this.dimmed,
  });

  final String text;
  final bool highlighted;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return AnimatedOpacity(
      opacity: dimmed ? 0.4 : 1,
      duration: const Duration(milliseconds: 150),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: highlighted ? t.hintExact : t.surface,
          borderRadius: t.pillRadius,
          border: Border.all(
            color: highlighted ? t.ink : t.divider,
            width: t.borderWidth,
          ),
        ),
        child: Text(text, style: context.arcadeText.titleMedium!.tabular),
      ),
    );
  }
}
