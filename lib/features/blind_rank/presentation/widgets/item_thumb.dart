import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/blind_rank_item.dart';

/// Outlined portrait/poster thumbnail; the title's initial when no image.
class ItemThumb extends StatelessWidget {
  const ItemThumb({super.key, required this.item, this.width = 64});

  final BlindRankItem item;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final initial = item.title.isEmpty ? '?' : item.title.characters.first;
    final fallback = Center(
      child: Text(
        initial.toUpperCase(),
        style: context.arcadeText.headlineMedium,
      ),
    );
    final url = item.imageUrl;

    return Container(
      width: width,
      height: width * 4 / 3,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.radius / 2),
        border: Border.all(color: t.ink, width: t.borderWidth),
      ),
      child: url == null
          ? fallback
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              fadeInDuration: const Duration(milliseconds: 150),
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}
