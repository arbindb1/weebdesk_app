import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/seal_game.dart';

/// Hearts, wards, wave, score and combo.
class SealHud extends StatelessWidget {
  const SealHud({super.key, required this.game});

  final SealGame game;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final shown = game.hearts > SealGame.startHearts
        ? game.hearts
        : SealGame.startHearts;
    return Row(
      children: [
        Semantics(
          label: '${game.hearts} hearts, ${game.wards} wards',
          excludeSemantics: true,
          child: Row(
            children: [
              for (var i = 0; i < shown; i++)
                Icon(
                  i < game.hearts
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 20,
                  color: i < game.hearts ? t.redFlag : t.inkMuted,
                ),
              if (game.wards > 0) ...[
                Icon(Icons.shield_rounded, size: 20, color: t.groupBlue),
                Text('${game.wards}', style: text.labelMedium),
              ],
            ],
          ),
        ),
        Expanded(
          child: Text(
            'Wave ${game.wave}',
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${game.score}',
              key: const Key('seal-score'),
              style: text.titleLarge!.tabular,
            ),
            Text(
              game.combo > 1
                  ? '${game.combo} combo · x${game.multiplier}'
                  : 'x${game.multiplier}',
              style: text.labelSmall,
            ),
          ],
        ),
      ],
    );
  }
}
