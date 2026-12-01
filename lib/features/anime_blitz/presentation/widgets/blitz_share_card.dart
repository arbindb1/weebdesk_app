import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';

/// 9:16 card body. Wrapped in [ShareCardFrame] for preview and export.
class BlitzShareCard extends StatelessWidget {
  const BlitzShareCard({
    super.key,
    required this.streak,
    required this.best,
    required this.total,
    required this.isNewBest,
  });

  final int streak;
  final int best;
  final int total;
  final bool isNewBest;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final perfect = streak >= total && total > 0;

    return Padding(
      padding: ShareCardFrame.contentPadding,
      child: Column(
        children: [
          _Tag(label: 'ANIME BLITZ', color: t.posterSnipe),
          const Spacer(),
          Icon(Icons.bolt_rounded, size: 56, color: t.ink),
          Text(
            '$streak',
            style: text.displayLarge!.copyWith(fontSize: 128).tabular,
          ),
          Text('IN A ROW', style: text.headlineSmall),
          const SizedBox(height: 16),
          if (perfect)
            _Tag(label: 'PERFECT $total/$total', color: t.hintExact)
          else if (isNewBest)
            _Tag(label: 'NEW BEST', color: t.dailyDrop),
          const Spacer(),
          Text('Best streak: $best', style: text.titleMedium!.tabular),
          const SizedBox(height: 6),
          Text('Quotes and OPs. 10 seconds each.', style: text.bodySmall),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: t.outline,
        boxShadow: [BoxShadow(color: t.ink, offset: const Offset(3, 3))],
      ),
      child: Text(
        label,
        style: context.arcadeText.labelLarge!.copyWith(letterSpacing: 1.5),
      ),
    );
  }
}
