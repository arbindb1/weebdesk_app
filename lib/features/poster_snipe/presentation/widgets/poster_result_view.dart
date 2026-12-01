import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_section_title.dart';
import '../../../blind_rank/presentation/widgets/card_export_buttons.dart';
import '../../domain/poster_puzzle.dart';
import '../../domain/poster_snipe_result.dart';
import 'blurred_poster.dart';
import 'poster_share_card.dart';

/// End state: the poster sharpens, then the share card with Save + Share.
class PosterResultView extends StatelessWidget {
  const PosterResultView({
    super.key,
    required this.puzzle,
    required this.result,
    this.answerTitle,
    this.onKeepPlaying,
  });

  final PosterPuzzle puzzle;
  final PosterSnipeResult result;
  final String? answerTitle;
  final VoidCallback? onKeepPlaying;

  static const Duration revealDuration = Duration(milliseconds: 900);

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
      children: [
        Center(
          child: SizedBox(
            height: 300,
            child: BlurredPoster(
              puzzle: puzzle,
              sigma: 0,
              // Starts from the blur on screen at the final guess.
              fromSigma: posterSigmaFor(result.guessCount - 1),
              duration: revealDuration,
              semanticLabel: 'Revealed poster',
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          result.won ? 'Sniped it' : 'It got away',
          textAlign: TextAlign.center,
          style: text.labelMedium!.copyWith(color: t.inkMuted),
        ),
        if (answerTitle != null)
          Text(
            answerTitle!.toUpperCase(),
            key: const Key('poster-answer'),
            textAlign: TextAlign.center,
            style: text.headlineLarge,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        if (onKeepPlaying != null) ...[
          const SizedBox(height: 16),
          ArcadeButton(
            key: const Key('poster-keep-playing'),
            label: 'Keep playing',
            icon: Icons.arrow_forward_rounded,
            accent: t.posterSnipe,
            onPressed: onKeepPlaying,
          ),
        ],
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
                  child: ShareCardFrame(child: PosterShareCard(result: result)),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        CardExportButtons(
          card: PosterShareCard(result: result),
          filePrefix: 'poster_snipe',
          accent: t.posterSnipe,
        ),
      ],
    );
  }
}
