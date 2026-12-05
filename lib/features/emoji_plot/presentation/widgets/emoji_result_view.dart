import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_section_title.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../blind_rank/presentation/widgets/card_export_buttons.dart';
import '../../domain/emoji_plot_result.dart';
import 'emoji_poster.dart';
import 'emoji_share_card.dart';
import 'emoji_slot_grid.dart';

/// End state: poster, title, full sequence, then the share card with Save +
/// Share.
class EmojiResultView extends StatelessWidget {
  const EmojiResultView({
    super.key,
    required this.emojis,
    required this.result,
    this.answerTitle,
    this.posterUrl,
    this.onKeepPlaying,
  });

  final List<String> emojis;
  final EmojiPlotResult result;
  final String? answerTitle;
  final String? posterUrl;
  final VoidCallback? onKeepPlaying;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
            children: [
              Center(
                child: SizedBox(
                  height: 260,
                  child: EmojiPoster(url: posterUrl, title: answerTitle),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  Icon(
                    result.won ? Icons.check_circle : Icons.cancel,
                    size: 16,
                    color: t.ink,
                  ),
                  Text(
                    result.won ? 'Decoded it' : 'Plot twist',
                    style: text.labelMedium,
                  ),
                ],
              ),
              if (answerTitle != null)
                Text(
                  answerTitle!.toUpperCase(),
                  key: const Key('emoji-answer'),
                  textAlign: TextAlign.center,
                  style: text.headlineLarge,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 16),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: EmojiSlotGrid(emojis: emojis),
                ),
              ),
              const SizedBox(height: 24),
              const ArcadeSectionTitle('Share card'),
              const SizedBox(height: 16),
              Center(
                child: SizedBox(
                  height: 420,
                  child: AspectRatio(
                    aspectRatio: 9 / 16,
                    child: Container(
                      foregroundDecoration: BoxDecoration(
                        borderRadius: t.borderRadius,
                        border: t.outline,
                      ),
                      decoration: BoxDecoration(borderRadius: t.borderRadius),
                      clipBehavior: Clip.antiAlias,
                      child: FittedBox(
                        child: ShareCardFrame(
                          child: EmojiShareCard(result: result),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CardExportButtons(
                card: EmojiShareCard(result: result),
                filePrefix: 'emoji_plot',
                accent: t.emojiPlot,
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 12),
          child: onKeepPlaying == null
              ? NextGameButton(
                  current: ArcadeMode.emojiPlot,
                  accent: t.emojiPlot,
                )
              : ArcadeButton(
                  key: const Key('emoji-keep-playing'),
                  label: result.won ? 'Next puzzle' : 'Try another',
                  icon: Icons.arrow_forward_rounded,
                  accent: t.emojiPlot,
                  onPressed: onKeepPlaying,
                ),
        ),
      ],
    );
  }
}
