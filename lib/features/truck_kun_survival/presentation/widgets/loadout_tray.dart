import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../data/survival_pool.dart';
import '../../domain/survival_models.dart';

/// Compact row of five gear slots plus the total loadout power.
class LoadoutTray extends StatelessWidget {
  const LoadoutTray({super.key, required this.loadout, required this.power});

  final List<SurvivalCard> loadout;
  final int power;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
      ),
      child: Row(
        children: [
          for (var i = 0; i < SurvivalPool.floors; i++) ...[
            Expanded(
              child: _Slot(card: i < loadout.length ? loadout[i] : null),
            ),
            const SizedBox(width: 6),
          ],
          const SizedBox(width: 2),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('POWER', style: text.labelSmall),
              Text(
                '$power',
                key: const Key('loadout-power'),
                style: text.titleLarge,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.card});

  final SurvivalCard? card;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final card = this.card;
    final fill = switch (card?.kind) {
      CardKind.ally => t.blindRank,
      CardKind.weapon => t.malClash,
      CardKind.curse => t.tierList,
      null => t.canvas,
    };

    return AspectRatio(
      aspectRatio: 1,
      child: Tooltip(
        message: card?.fullLabel ?? 'Empty slot',
        child: Container(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: card == null ? t.divider : t.ink,
              width: t.borderWidth,
            ),
          ),
          child: card == null ? null : Icon(card.icon, size: 20, color: t.ink),
        ),
      ),
    );
  }
}
