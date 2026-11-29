import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/grid_anime.dart';
import 'word_fit_text.dart';

/// Poster that fills its box. A bright title card stands in while loading,
/// on error, and for offline anime. No fade, so export captures are final.
class GridPoster extends StatelessWidget {
  const GridPoster({super.key, required this.anime});

  final GridAnime anime;

  static ImageProvider? providerFor(GridAnime anime) {
    final url = anime.imageUrl;
    return url == null ? null : CachedNetworkImageProvider(url);
  }

  @override
  Widget build(BuildContext context) {
    final art = _TitleArt(title: anime.title);
    final provider = providerFor(anime);
    if (provider == null) return art;
    return Image(
      image: provider,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, sync) =>
          frame == null && !sync ? art : child,
      errorBuilder: (context, _, _) => art,
    );
  }
}

class _TitleArt extends StatelessWidget {
  const _TitleArt({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final fills = [
      t.malClash,
      t.arena,
      t.redFlag,
      t.tierList,
      t.dailyDrop,
      t.blindRank,
      t.chronoDrop,
      t.posterSnipe,
    ];
    final fill = fills[title.codeUnits.fold(0, (a, b) => a + b) % fills.length];

    return ColoredBox(
      color: fill,
      child: Padding(
        // Bottom room keeps the lettering clear of the rarity badge.
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 22),
        child: WordFitText(
          title.toUpperCase(),
          maxLines: 4,
          style: context.arcadeText.titleLarge!,
        ),
      ),
    );
  }
}
