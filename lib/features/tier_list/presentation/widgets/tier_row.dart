import 'package:flutter/material.dart';

import '../../domain/tier_item.dart';
import '../../domain/tier_rank.dart';
import 'tier_item_chip.dart';

class TierRow extends StatelessWidget {
  const TierRow({
    super.key,
    required this.rank,
    required this.items,
    required this.onAccept,
  });

  final TierRank rank;
  final List<TierItem> items;
  final void Function(TierItem item) onAccept;

  @override
  Widget build(BuildContext context) {
    return DragTarget<TierItem>(
      onAcceptWithDetails: (details) => onAccept(details.data),
      builder: (context, candidateData, rejectedData) {
        final isHighlighted = candidateData.isNotEmpty;
        return Container(
          key: Key('tier-row-${rank.name}'),
          constraints: const BoxConstraints(minHeight: 80),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            color: isHighlighted
                ? rank.color.withValues(alpha: 0.15)
                : Colors.transparent,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 48,
                  color: rank.color.withValues(alpha: 0.85),
                  alignment: Alignment.center,
                  child: Text(
                    rank.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Expanded(
                  child: Wrap(
                    children: [
                      for (final item in items)
                        TierItemChip(
                          key: Key('tier-item-${item.id}'),
                          item: item,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
