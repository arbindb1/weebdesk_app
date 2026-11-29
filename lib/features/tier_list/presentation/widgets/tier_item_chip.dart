import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/tier_item.dart';

class TierItemChip extends StatelessWidget {
  const TierItemChip({
    super.key,
    required this.item,
    this.draggable = true,
    this.affinity,
  });

  final TierItem item;
  final bool draggable;

  /// Set to [Axis.vertical] inside a horizontal scroller so swipes scroll it.
  final Axis? affinity;

  @override
  Widget build(BuildContext context) {
    final content = Semantics(label: item.title, child: _ChipContent(item));
    if (!draggable) return content;

    return Draggable<TierItem>(
      data: item,
      affinity: affinity,
      feedback: Material(
        type: MaterialType.transparency,
        child: _ChipContent(item),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: _ChipContent(item)),
      child: content,
    );
  }
}

class _ChipContent extends StatelessWidget {
  const _ChipContent(this.item);

  final TierItem item;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final title = Center(
      child: Text(
        item.title,
        textAlign: TextAlign.center,
        style: context.arcadeText.labelSmall,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
    final url = item.imageUrl;

    return Container(
      width: 64,
      height: 64,
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.surface, borderRadius: t.borderRadius),
      clipBehavior: Clip.antiAlias,
      child: url == null
          ? title
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (_, _) => title,
              errorWidget: (_, _, _) => title,
            ),
    );
  }
}
