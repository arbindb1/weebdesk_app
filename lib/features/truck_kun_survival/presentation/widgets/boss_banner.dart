import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../data/survival_pool.dart';
import '../../domain/survival_models.dart';

/// Current floor boss: icon, name, taunt and threat meter.
class BossBanner extends StatelessWidget {
  const BossBanner({super.key, required this.boss, required this.risking});

  final SurvivalBoss boss;
  final bool risking;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.redFlag,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: t.surface,
              shape: BoxShape.circle,
              border: t.outline,
            ),
            child: Icon(boss.icon, color: t.ink, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'FLOOR ${boss.floor}/${SurvivalPool.floors}'
                  '${risking ? '  •  2x REWARD' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium!.copyWith(letterSpacing: 0.6),
                ),
                Text(
                  boss.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge,
                ),
                Text(
                  boss.taunt,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall!.copyWith(color: t.ink),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('THREAT', style: text.labelSmall!.copyWith(color: t.ink)),
              Text('${boss.threat}', style: text.headlineSmall),
            ],
          ),
        ],
      ),
    );
  }
}
