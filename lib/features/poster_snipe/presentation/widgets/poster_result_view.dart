import 'package:flutter/material.dart';

import '../../domain/poster_puzzle.dart';
import '../../domain/poster_snipe_result.dart';
import 'poster_end_panel.dart';
import 'poster_share_section.dart';

/// Daily end state.
class PosterResultView extends StatelessWidget {
  const PosterResultView({
    super.key,
    required this.puzzle,
    required this.result,
    required this.onNext,
    this.answerTitle,
    this.onReplay,
  });

  final PosterPuzzle puzzle;
  final PosterSnipeResult result;
  final String? answerTitle;
  final VoidCallback onNext;
  final VoidCallback? onReplay;

  @override
  Widget build(BuildContext context) {
    return PosterEndPanel(
      puzzle: puzzle,
      won: result.won,
      guessCount: result.guessCount,
      answerTitle: answerTitle,
      footer: 'Poster streak ${result.streak} · Best ${result.bestStreak}',
      rewardKey: 'poster_snipe_daily_${result.dateKey}',
      onNext: onNext,
      onReplay: onReplay,
      extra: PosterShareSection(result: result),
    );
  }
}
