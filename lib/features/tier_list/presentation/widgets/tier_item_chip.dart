import 'package:flutter/material.dart';

import '../../domain/tier_item.dart';

class TierItemChip extends StatelessWidget {
  const TierItemChip({super.key, required this.item});

  final TierItem item;

  @override
  Widget build(BuildContext context) {
    return Draggable<TierItem>(
      data: item,
      feedback: Material(
        color: Colors.transparent,
        child: _ChipContent(item: item, dragging: true),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _ChipContent(item: item),
      ),
      child: _ChipContent(item: item),
    );
  }
}

class _ChipContent extends StatelessWidget {
  const _ChipContent({required this.item, this.dragging = false});

  final TierItem item;
  final bool dragging;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        boxShadow: dragging
            ? [const BoxShadow(color: Colors.black54, blurRadius: 8)]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        item.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Center(
          child: Text(
            item.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
