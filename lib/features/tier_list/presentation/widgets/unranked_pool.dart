import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/tier_item.dart';
import 'tier_item_chip.dart';

/// Bottom strip of unranked anime. Swipe to scroll, drag upward to rank.
class UnrankedPool extends StatelessWidget {
  const UnrankedPool({super.key, required this.items, required this.onAccept});

  final List<TierItem> items;
  final void Function(TierItem item) onAccept;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return DragTarget<TierItem>(
      onAcceptWithDetails: (details) => onAccept(details.data),
      builder: (context, _, _) => Container(
        key: const Key('unranked-pool'),
        height: 88,
        width: double.infinity,
        padding: const EdgeInsets.all(8),
        color: t.inkRaised,
        child: items.isEmpty
            ? const Center(child: Text('Drag anime here to unrank'))
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final item in items)
                      TierItemChip(
                        key: Key('tier-item-${item.id}'),
                        item: item,
                        affinity: Axis.vertical,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
