import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/blind_rank_item.dart';

/// 9:16 "My Blind Top 5" card. Pure and text-only, so export never waits on
/// the network. Designed for the 360x640 [ShareCardFrame].
class BlindTop5Card extends StatelessWidget {
  const BlindTop5Card({super.key, required this.kind, required this.ranking});

  final BlindRankKind kind;

  /// #1 first.
  final List<BlindRankItem> ranking;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final eyebrow = text.labelMedium!.copyWith(
      color: t.inkMuted,
      letterSpacing: 1.6,
    );

    return Padding(
      key: const Key('blind-rank-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('BLIND RANK 5 · ${kind.label.toUpperCase()}', style: eyebrow),
          const SizedBox(height: 6),
          Text('MY BLIND TOP 5', style: text.headlineLarge),
          const SizedBox(height: 4),
          Text('Ranked one at a time. No take-backs.', style: text.bodySmall),
          const SizedBox(height: 16),
          for (var i = 0; i < ranking.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _Row(rank: i + 1, item: ranking[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.rank, required this.item});

  final int rank;
  final BlindRankItem item;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final subtitle = item.subtitle;
    const shadow = 4.0;

    return Container(
      margin: const EdgeInsets.only(right: shadow, bottom: shadow),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: rank == 1 ? t.blindRank : t.surface,
        borderRadius: BorderRadius.circular(12),
        border: t.outline,
        boxShadow: [
          BoxShadow(color: t.ink, offset: const Offset(shadow, shadow)),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              '#$rank',
              style: text.headlineMedium!.tabular,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: text.titleMedium,
                  maxLines: subtitle == null ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: text.bodySmall!.copyWith(color: t.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
