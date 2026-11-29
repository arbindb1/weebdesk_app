import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_chip_label.dart';
import '../../domain/blind_rank_round.dart';
import 'dealt_card.dart';
import 'rank_slot.dart';

/// Dealt card on top, five slots below. Scrolls when the screen is short.
class BlindRankPlayView extends StatelessWidget {
  const BlindRankPlayView({
    super.key,
    required this.round,
    required this.isOffline,
    required this.onLock,
  });

  final BlindRankRound round;
  final bool isOffline;

  /// Called with a 0-based slot index.
  final ValueChanged<int> onLock;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final current = round.current;

    return ListView(
      key: const Key('blind-rank-play'),
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, t.gutter),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'No take-backs. Pick a slot.',
                style: context.arcadeText.bodySmall,
                maxLines: 2,
              ),
            ),
            if (isOffline) ...[
              const SizedBox(width: 8),
              const ArcadeChipLabel(
                'Offline deck',
                key: Key('blind-rank-offline'),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        if (current != null)
          DealtCard(
            item: current,
            number: round.dealt + 1,
            total: BlindRankRound.slotCount,
          ),
        const SizedBox(height: 16),
        for (var i = 0; i < BlindRankRound.slotCount; i++) ...[
          RankSlot(
            key: Key('blind-rank-slot-${i + 1}'),
            rank: i + 1,
            item: round.slots[i],
            onTap: round.isOpen(i) && current != null ? () => onLock(i) : null,
          ),
          // Room for a locked slot to drop into its shadow slot.
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
