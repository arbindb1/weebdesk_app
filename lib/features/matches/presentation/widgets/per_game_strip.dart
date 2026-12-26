import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/match_models.dart';
import '../match_style.dart';

/// Horizontal per-game stat cards. Tap one to filter the feed by it.
class PerGameStrip extends StatelessWidget {
  const PerGameStrip({
    super.key,
    required this.games,
    required this.selected,
    required this.onToggle,
  });

  final List<PerGameStat> games;
  final String? selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: games.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => _GameCard(
          stat: games[i],
          active: games[i].gameType == selected,
          onTap: () => onToggle(games[i].gameType),
        ),
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.stat,
    required this.active,
    required this.onTap,
  });

  final PerGameStat stat;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final meta = gameMeta(stat.gameType);
    return SizedBox(
      width: 112,
      child: ArcadeTile(
        key: Key('game-card-${stat.gameType}'),
        filled: active,
        accent: t.dailyDrop,
        padding: const EdgeInsets.all(8),
        semanticLabel:
            '${meta.title}, ${stat.played} played, ${percent(stat.winRate)} '
            'win rate. ${active ? 'Clear filter' : 'Filter history'}',
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(meta.icon, size: 20, color: t.ink),
            Text(
              meta.title,
              style: text.labelMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${stat.played} played · ${percent(stat.winRate)}',
              style: text.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text('Best ${stat.bestScore}', style: text.labelSmall),
          ],
        ),
      ),
    );
  }
}
