import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/poster_snipe_result.dart';
import 'attempt_meter.dart';

/// 9:16 spoiler-free result: no title, no poster. Pure; wrap in a
/// [ShareCardFrame] for preview or export.
class PosterShareCard extends StatelessWidget {
  const PosterShareCard({super.key, required this.result});

  final PosterSnipeResult result;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final number = result.puzzleNumber > 0
        ? '#${result.puzzleNumber}'
        : result.dateKey;

    return Padding(
      key: const Key('poster-share-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('POSTER SNIPE', style: text.displayMedium, maxLines: 1),
          const SizedBox(height: 4),
          Text(number, style: text.labelMedium!.tabular),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: t.posterSnipe,
              borderRadius: t.borderRadius,
              border: t.outline,
              boxShadow: t.hardShadow,
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    result.meter,
                    key: const Key('poster-meter'),
                    style: text.displayLarge!.copyWith(fontSize: 64).tabular,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  result.won ? 'SNIPED IT' : 'IT GOT AWAY',
                  style: text.titleLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AttemptMeter(used: result.guessCount, won: result.won, height: 40),
          const Spacer(),
          Text(
            'STREAK ${result.streak}  ·  BEST ${result.bestStreak}',
            textAlign: TextAlign.center,
            style: text.headlineSmall!.tabular,
          ),
        ],
      ),
    );
  }
}
