import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/chrono_anime.dart';

/// Outlined poster thumbnail; the title's initial when there is no image.
class ChronoThumb extends StatelessWidget {
  const ChronoThumb({super.key, required this.anime, this.width = 42});

  final ChronoAnime anime;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final fallback = Center(
      child: Text(
        anime.title.characters.first.toUpperCase(),
        style: context.arcadeText.headlineSmall,
      ),
    );
    final url = anime.imageUrl;

    return Container(
      width: width,
      height: width * 4 / 3,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.radius / 2),
        border: Border.all(color: t.ink, width: 2),
      ),
      child: url == null
          ? fallback
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 150),
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}
