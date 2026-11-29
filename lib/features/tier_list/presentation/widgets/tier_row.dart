import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/tier_item.dart';
import '../../domain/tier_rank.dart';
import 'tier_item_chip.dart';

/// One S-F row. Read-only when [onAccept] is null.
class TierRow extends StatelessWidget {
  const TierRow({
    super.key,
    required this.rank,
    required this.items,
    this.onAccept,
  });

  final TierRank rank;
  final List<TierItem> items;
  final void Function(TierItem item)? onAccept;

  @override
  Widget build(BuildContext context) {
    final accept = onAccept;
    if (accept == null) return _row(context, highlighted: false);

    return DragTarget<TierItem>(
      onAcceptWithDetails: (details) => accept(details.data),
      builder: (context, candidates, _) =>
          _row(context, highlighted: candidates.isNotEmpty),
    );
  }

  Widget _row(BuildContext context, {required bool highlighted}) {
    final t = context.arcade;

    return Container(
      key: Key('tier-row-${rank.name}'),
      constraints: const BoxConstraints(minHeight: 72),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: t.paperMuted.withValues(alpha: 0.25)),
        ),
        color: rank.color.withValues(alpha: highlighted ? 0.15 : 0),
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
                style: context.arcadeText.titleLarge!.copyWith(color: t.ink),
              ),
            ),
            Expanded(
              child: Wrap(
                children: [
                  for (final item in items)
                    TierItemChip(
                      key: Key('tier-item-${item.id}'),
                      item: item,
                      draggable: onAccept != null,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
