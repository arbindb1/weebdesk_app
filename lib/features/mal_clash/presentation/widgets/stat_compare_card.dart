import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/anime_stat.dart';

class StatCompareCard extends StatelessWidget {
  const StatCompareCard({
    super.key,
    required this.anime,
    required this.isWinner,
    required this.isRevealed,
    required this.onTap,
  });

  final AnimeStat anime;
  final bool isWinner;
  final bool isRevealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isRevealed && isWinner
        ? ArcadeTheme.accentSecondary
        : Colors.transparent;

    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 3 / 4,
              child: Image.network(
                anime.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: ArcadeTheme.surface,
                  child: Icon(Icons.image_not_supported_outlined),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    anime.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (isRevealed) ...[
                    const SizedBox(height: 8),
                    _RevealedStats(anime: anime),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RevealedStats extends StatelessWidget {
  const _RevealedStats({required this.anime});

  final AnimeStat anime;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Score: ${anime.score}'),
        Text('Members: ${anime.members}'),
        Text('Episodes: ${anime.episodes}'),
      ],
    );
  }
}
