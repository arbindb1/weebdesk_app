import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../progression/presentation/match_reward_recorder.dart';
import '../../domain/poster_puzzle.dart';
import 'blurred_poster.dart';
import 'poster_verdict.dart';

/// Finished round: verdict, answer, revealed poster, what to do next, then
/// [extra].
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
    this.rewardKey,
  });

  /// Stable idempotency key for a result that can be reopened (the daily).
  final String? rewardKey;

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

    // Short enough that the actions stay on screen on small phones.
    final posterHeight = (MediaQuery.sizeOf(context).height * 0.38).clamp(
      190.0,
      300.0,
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
      children: [
        PosterVerdict(won: won, guessCount: guessCount),
        const SizedBox(height: 10),
        // Near the top so the lazy list builds (and records) it immediately.
        MatchRewardRecorder(
          source: 'poster_snipe',
          won: won,
          // The server pays 1 XP per 50 points, so fewer guesses earn more.
          score: won ? (kPosterAttempts - guessCount + 1) * 100 : 0,
          idempotencyKey: rewardKey,
          metadata: {'guesses': guessCount, 'puzzle_id': puzzle.id},
        ),
        if (answerTitle != null) ...[
          Text(
            answerTitle!,
            key: const Key('poster-answer'),
            textAlign: TextAlign.center,
            style: text.headlineSmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
        ],
        Center(
          child: SizedBox(
            height: posterHeight,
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
        Row(
          spacing: 12,
          children: [
            if (!won && onReplay != null)
              Expanded(
                child: ArcadeButton(
                  key: const Key('poster-replay'),
                  label: 'Replay',
                  icon: Icons.replay_rounded,
                  accent: t.dailyDrop,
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
