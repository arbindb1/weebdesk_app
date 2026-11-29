import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/emoji_plot_result.dart';
import 'emoji_slot_grid.dart';

/// 9:16 spoiler-free result: no title, no poster. Pure; wrap in a
/// [ShareCardFrame] for preview or export.
class EmojiShareCard extends StatelessWidget {
  const EmojiShareCard({super.key, required this.result});

  final EmojiPlotResult result;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final number = result.puzzleNumber > 0
        ? '#${result.puzzleNumber}'
        : result.dateKey;

    return Padding(
      key: const Key('emoji-share-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('EMOJI PLOT', style: text.displayMedium, maxLines: 1),
          const SizedBox(height: 4),
          Text(number, style: text.labelMedium!.tabular),
          const Spacer(),
          EmojiSlotGrid(emojis: result.seenEmojis),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.emojiPlot,
              borderRadius: t.borderRadius,
              border: t.outline,
              boxShadow: t.hardShadow,
            ),
            child: Column(
              children: [
                Text(
                  result.score,
                  key: const Key('emoji-score'),
                  style: text.displayLarge!.tabular,
                ),
                Text(
                  result.won ? 'DECODED IT' : 'PLOT TWIST',
                  style: text.titleLarge,
                ),
              ],
            ),
          ),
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
