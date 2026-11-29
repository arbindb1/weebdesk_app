import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../application/mal_clash_controller.dart';
import '../../domain/clash_round.dart';

/// 9:16 end-of-run card. Pure and text-only, so export never waits on the
/// network. Designed for the 360x640 [ShareCardFrame].
class ClashResultCard extends StatelessWidget {
  const ClashResultCard({super.key, required this.run});

  /// A finished run: [ClashRunState.round] and `result` are set.
  final ClashRunState run;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final round = run.round!;
    final result = run.result!;
    final eyebrow = text.labelMedium!.copyWith(
      color: t.malClash,
      letterSpacing: 1.6,
    );

    return Padding(
      key: const Key('mal-clash-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('MAL CLASH', style: text.titleLarge),
          const SizedBox(height: 4),
          Text('${run.stat.label.toUpperCase()} RUN', style: eyebrow),
          const Spacer(),
          Text(run.isNewBest ? 'NEW BEST STREAK' : 'STREAK', style: eyebrow),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${run.streak}',
              key: const Key('mal-clash-card-streak'),
              style: text.displayLarge!.copyWith(fontSize: 120).tabular,
            ),
          ),
          Text(
            'PERSONAL BEST ${run.isNewBest ? run.streak : run.startingBest}',
            style: text.labelMedium!.tabular,
          ),
          const Spacer(),
          Text('ENDED ON', style: eyebrow),
          const SizedBox(height: 8),
          _Line(anime: round.left, stat: round.stat, value: result.leftValue),
          const SizedBox(height: 8),
          _Line(anime: round.right, stat: round.stat, value: result.rightValue),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.anime, required this.stat, required this.value});

  final ClashAnime anime;
  final ClashStat stat;
  final num value;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    return Row(
      children: [
        Expanded(
          child: Text(
            anime.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium,
          ),
        ),
        const SizedBox(width: 12),
        Text(stat.format(value), style: text.titleMedium!.tabular),
      ],
    );
  }
}
