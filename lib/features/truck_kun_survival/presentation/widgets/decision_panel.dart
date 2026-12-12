import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';

/// Push-your-luck call after a survived floor.
class DecisionPanel extends StatelessWidget {
  const DecisionPanel({
    super.key,
    required this.pot,
    required this.nextFloor,
    required this.odds,
    required this.onCashOut,
    required this.onRisk,
  });

  final int pot;
  final int nextFloor;

  /// 0-1 chance against the next boss with current gear.
  final double odds;
  final VoidCallback onCashOut;
  final VoidCallback onRisk;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final pct = (odds * 100).round();
    final oddsColor = pct >= 66
        ? t.blindRank
        : (pct >= 33 ? t.dailyDrop : t.redFlag);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: t.borderRadius,
            border: t.outline,
            boxShadow: t.hardShadow,
          ),
          child: Column(
            children: [
              Text('BANKED POINTS', style: text.labelSmall),
              Text('$pot', key: const Key('pot'), style: text.displaySmall),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Survival odds on Floor $nextFloor',
                      style: text.labelMedium,
                    ),
                  ),
                  Text('$pct%', style: text.titleLarge),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                height: 16,
                decoration: BoxDecoration(
                  color: t.canvas,
                  borderRadius: BorderRadius.circular(8),
                  border: t.outline,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: odds.clamp(0.02, 1.0),
                      child: ColoredBox(color: oddsColor),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Based on your gear now. You draft one more card first.',
                textAlign: TextAlign.center,
                style: text.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ArcadeButton(
          key: const Key('cash-out'),
          label: 'CASH OUT (+$pot PTS)',
          icon: Icons.savings_rounded,
          accent: t.blindRank,
          onPressed: onCashOut,
        ),
        const SizedBox(height: 14),
        ArcadeButton(
          key: const Key('risk'),
          label: 'RISK FLOOR $nextFloor (2x REWARD)',
          icon: Icons.local_fire_department_rounded,
          accent: t.redFlag,
          onPressed: onRisk,
        ),
        const SizedBox(height: 8),
        Text(
          'Lose it all if defeated.',
          textAlign: TextAlign.center,
          style: text.bodySmall,
        ),
      ],
    );
  }
}
