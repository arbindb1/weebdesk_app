import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/fx/combo_flame.dart';

/// Streak and personal best, plus the offline-deck marker.
class ChronoScoreRow extends StatelessWidget {
  const ChronoScoreRow({
    super.key,
    required this.streak,
    required this.best,
    required this.isOffline,
  });

  final int streak;
  final int best;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 8),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('STREAK $streak', style: text.titleLarge!.tabular),
                ComboFlame(combo: streak),
                Text(
                  'BEST $best',
                  style: text.titleLarge!.tabular.copyWith(color: t.inkMuted),
                ),
              ],
            ),
          ),
          if (isOffline) Text('Offline deck', style: text.labelSmall),
        ],
      ),
    );
  }
}
