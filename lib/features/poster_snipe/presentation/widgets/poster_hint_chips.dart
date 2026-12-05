import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/poster_puzzle.dart';

/// Compact hints that unlock as misses add up.
class PosterHintChips extends StatelessWidget {
  const PosterHintChips({
    super.key,
    required this.puzzle,
    required this.misses,
  });

  final PosterPuzzle puzzle;
  final int misses;

  @override
  Widget build(BuildContext context) {
    final year = puzzle.year;
    final genre = puzzle.genre;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        if (year != null)
          _HintChip(
            key: const Key('poster-hint-year'),
            label: 'Year',
            value: '$year',
            unlockAt: kPosterYearHintMisses,
            misses: misses,
          ),
        if (genre != null)
          _HintChip(
            key: const Key('poster-hint-genre'),
            label: 'Genre',
            value: genre,
            unlockAt: kPosterGenreHintMisses,
            misses: misses,
          ),
      ],
    );
  }
}

class _HintChip extends StatelessWidget {
  const _HintChip({
    super.key,
    required this.label,
    required this.value,
    required this.unlockAt,
    required this.misses,
  });

  final String label;
  final String value;
  final int unlockAt;
  final int misses;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final open = misses >= unlockAt;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: open ? t.dailyDrop : t.divider,
        borderRadius: t.pillRadius,
        border: t.outline,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            open ? Icons.lightbulb_rounded : Icons.lock_rounded,
            size: 14,
            color: t.ink,
          ),
          const SizedBox(width: 4),
          Text(
            open ? '$label: $value' : '$label · miss $unlockAt',
            style: context.arcadeText.labelMedium!.tabular,
          ),
        ],
      ),
    );
  }
}
