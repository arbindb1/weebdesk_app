import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_tile.dart';
import '../application/progression_controller.dart';

/// Live level, rank, XP, coins, streak and record from the server snapshot.
class ProgressionStatsStrip extends ConsumerWidget {
  const ProgressionStatsStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressionControllerProvider);
    final cells = <(String, String)>[
      ('LEVEL', '${p.level}'),
      ('RANK', p.rankTier),
      ('XP', '${p.currentLevelXp} / ${p.nextLevelXp}'),
      ('COINS', '${p.coins}'),
      ('STREAK', '${p.currentStreak}'),
      ('PLAYED / WON', '${p.gamesPlayed} / ${p.gamesWon}'),
    ];

    return ArcadeTile(
      key: const Key('progression-stats'),
      padding: const EdgeInsets.all(12),
      semanticLabel: 'Open match history and Elo stats',
      onTap: () => context.push('/passport/matches'),
      child: Wrap(
        spacing: 20,
        runSpacing: 10,
        children: [for (final (label, value) in cells) _Cell(label, value)],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: text.labelSmall),
        Text(value, style: text.titleMedium!.tabular),
      ],
    );
  }
}
