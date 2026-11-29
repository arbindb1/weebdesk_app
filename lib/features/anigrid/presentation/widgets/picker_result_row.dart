import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/grid_anime.dart';
import 'grid_poster.dart';

/// One search hit on the dark picker: thumb, title, and an "On board" tag
/// when the anime is already placed (and so cannot be picked).
class PickerResultRow extends StatelessWidget {
  const PickerResultRow({
    super.key,
    required this.anime,
    required this.onBoard,
    required this.onTap,
  });

  final GridAnime anime;
  final bool onBoard;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return ArcadePressable(
      semanticLabel: onBoard
          ? '${anime.title}, already on the board'
          : anime.title,
      onTap: onBoard ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 48,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: t.surface, width: 2),
              ),
              child: GridPoster(anime: anime),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                anime.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium!.copyWith(color: t.surface),
              ),
            ),
            const SizedBox(width: 8),
            if (onBoard)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: t.surface, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.block_rounded, size: 12, color: t.surface),
                    const SizedBox(width: 3),
                    Text(
                      'ON BOARD',
                      style: text.labelSmall!.copyWith(color: t.surface),
                    ),
                  ],
                ),
              )
            else
              Icon(Icons.add_circle_outline_rounded, color: t.surface),
          ],
        ),
      ),
    );
  }
}
