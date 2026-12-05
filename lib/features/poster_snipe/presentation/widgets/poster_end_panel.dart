import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../domain/poster_puzzle.dart';
import 'blurred_poster.dart';
import 'poster_verdict.dart';

/// Finished round: verdict, revealed poster, what to do next, then [extra].
class PosterEndPanel extends StatelessWidget {
  const PosterEndPanel({
    super.key,
    required this.puzzle,
    required this.won,
    required this.guessCount,
    required this.footer,
    required this.onNext,
    this.answerTitle,
    this.onReplay,
    this.extra,
  });

  final PosterPuzzle puzzle;
  final bool won;
  final int guessCount;
  final String? answerTitle;

  /// Streak line under the actions.
  final String footer;
  final VoidCallback onNext;

  /// Offered after a loss only.
  final VoidCallback? onReplay;
  final Widget? extra;

  static const Duration revealDuration = Duration(milliseconds: 900);

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    // Starts from the view on screen at the final guess.
    final lastView = guessCount - 1;

    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
      children: [
        PosterVerdict(won: won, guessCount: guessCount),
        const SizedBox(height: 12),
        Center(
          child: SizedBox(
            height: 280,
            child: BlurredPoster(
              puzzle: puzzle,
              fromSigma: posterSigmaFor(lastView),
              fromScale: posterScaleFor(lastView),
              duration: revealDuration,
              semanticLabel: 'Revealed poster',
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (answerTitle != null) ...[
          Text(
            answerTitle!,
            key: const Key('poster-answer'),
            textAlign: TextAlign.center,
            style: text.headlineSmall,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
        ],
        Row(
          spacing: 12,
          children: [
            if (!won && onReplay != null)
              Expanded(
                child: ArcadeButton(
                  key: const Key('poster-replay'),
                  label: 'Replay',
                  icon: Icons.replay_rounded,
                  accent: t.posterSnipe,
                  variant: ArcadeButtonVariant.outline,
                  onPressed: onReplay,
                ),
              ),
            Expanded(
              child: ArcadeButton(
                key: const Key('poster-next'),
                label: 'Next Poster',
                icon: Icons.arrow_forward_rounded,
                accent: t.posterSnipe,
                onPressed: onNext,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          footer,
          key: const Key('poster-streak'),
          textAlign: TextAlign.center,
          style: text.labelLarge!.tabular,
        ),
        if (extra != null) ...[const SizedBox(height: 24), extra!],
      ],
    );
  }
}
