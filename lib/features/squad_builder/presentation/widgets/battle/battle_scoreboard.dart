import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../domain/battle_duel.dart';

/// `YOU 2 — 1 RIVAL`, a dot per fight, and `FIGHT X / 5`.
class BattleScoreboard extends StatelessWidget {
  const BattleScoreboard({
    super.key,
    required this.results,
    required this.total,
    required this.fight,
  });

  /// Outcomes of the decided fights, in order.
  final List<DuelOutcome> results;
  final int total;

  /// 1-based fight on stage.
  final int fight;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    final you = results.where((r) => r == DuelOutcome.you).length;
    final rival = results.where((r) => r == DuelOutcome.rival).length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Semantics(
          liveRegion: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'YOU  $you — $rival  RIVAL',
              style: text.headlineMedium!.tabular,
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            for (var i = 0; i < total; i++)
              _Dot(result: i < results.length ? results[i] : null),
          ],
        ),
        Text(
          'FIGHT $fight / $total',
          style: text.labelMedium!.copyWith(color: context.arcade.inkMuted),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.result});

  final DuelOutcome? result;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    // Icons back up the colors.
    final (fill, icon, label) = switch (result) {
      DuelOutcome.you => (t.hintExact, Icons.check_rounded, 'won'),
      DuelOutcome.rival => (t.redFlag, Icons.close_rounded, 'lost'),
      DuelOutcome.draw => (t.divider, Icons.remove_rounded, 'drawn'),
      null => (t.surface, null, 'to play'),
    };
    return Semantics(
      label: 'Fight $label',
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: t.outline,
        ),
        child: icon == null ? null : Icon(icon, size: 14, color: t.ink),
      ),
    );
  }
}
