import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/blind_rank_item.dart';
import 'item_thumb.dart';

/// The item waiting to be placed. Each new deal slides in from the right.
class DealtCard extends StatelessWidget {
  const DealtCard({
    super.key,
    required this.item,
    required this.number,
    required this.total,
  });

  final BlindRankItem item;

  /// 1-based deal number.
  final int number;
  final int total;

  static const Duration dealDuration = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : dealDuration,
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween(
          begin: const Offset(0.35, 0),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
      layoutBuilder: (current, previous) => Stack(
        children: [
          ...previous.map((p) => Positioned.fill(child: p)),
          ?current,
        ],
      ),
      child: _Face(
        key: ValueKey(item.id),
        item: item,
        number: number,
        total: total,
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({
    super.key,
    required this.item,
    required this.number,
    required this.total,
  });

  final BlindRankItem item;
  final int number;
  final int total;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final subtitle = item.subtitle;

    return ArcadeTile(
      key: const Key('blind-rank-dealt'),
      filled: true,
      accent: t.blindRank,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ItemThumb(item: item),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CARD $number OF $total',
                  style: text.labelMedium!.copyWith(letterSpacing: 1.2).tabular,
                ),
                const SizedBox(height: 4),
                Text(
                  item.title.toUpperCase(),
                  key: const Key('blind-rank-dealt-title'),
                  style: text.headlineSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: text.bodySmall!.copyWith(color: t.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
