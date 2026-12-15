import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/audio/arcade_sfx_service.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../../../core/ui/dual_anime_title.dart';
import '../../domain/poster_title.dart';

/// Matching titles as manga chips, two to a row. One tap is the guess. A lone
/// last chip takes the whole row.
class PosterTitleChips extends StatelessWidget {
  const PosterTitleChips({
    super.key,
    required this.titles,
    required this.onSelected,
  });

  final List<PosterTitle> titles;
  final ValueChanged<PosterTitle> onSelected;

  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    return TextFieldTapRegion(
      child: LayoutBuilder(
        key: const Key('poster-suggestions'),
        builder: (context, constraints) {
          final half = (constraints.maxWidth - _gap) / 2;
          return Wrap(
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (final (i, entry) in titles.indexed)
                SizedBox(
                  width: i == titles.length - 1 && i.isEven
                      ? constraints.maxWidth
                      : half,
                  child: _Chip(
                    key: Key('poster-chip-$i'),
                    title: entry.displayTitle,
                    japanese: entry.subTitle,
                    onTap: () {
                      playArcadeSfx(context, ArcadeSound.tap);
                      onSelected(entry);
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// [ArcadePressable] adds the haptic.
class _Chip extends StatelessWidget {
  const _Chip({super.key, required this.title, this.japanese, required this.onTap});

  final String title;
  final String? japanese;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return ArcadePressable(
      semanticLabel: 'Guess $title',
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: t.borderRadius,
          border: t.outline,
          boxShadow: t.hardShadow,
        ),
        child: DualAnimeTitle(
          english: title,
          japanese: japanese,
          primaryStyle: context.arcadeText.titleSmall,
        ),
      ),
    );
  }
}
