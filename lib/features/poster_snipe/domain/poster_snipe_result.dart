import 'package:flutter/foundation.dart';

import 'poster_puzzle.dart';

/// "1/6 ONE-SHOT", "3/6 CLEAN SNIPE", "5/6 CLUTCH", or "X/6 ESCAPED".
String posterRankStamp({required bool won, required int guessCount}) {
  if (!won) return 'X/$kPosterAttempts ESCAPED';
  final rank = switch (guessCount) {
    <= 1 => 'ONE-SHOT',
    <= 3 => 'CLEAN SNIPE',
    _ => 'CLUTCH',
  };
  return '$guessCount/$kPosterAttempts $rank';
}

/// Everything the spoiler-free share card shows. Deliberately carries neither
/// the title nor the poster.
@immutable
class PosterSnipeResult {
  const PosterSnipeResult({
    required this.puzzleNumber,
    required this.dateKey,
    required this.won,
    required this.guessCount,
    required this.streak,
    required this.bestStreak,
  });

  final int puzzleNumber;
  final String dateKey;
  final bool won;
  final int guessCount;
  final int streak;
  final int bestStreak;

  /// "2/6", or "X/6" for a loss.
  String get score => '${won ? guessCount : 'X'}/$kPosterAttempts';

  String get meter => '🖼️ $score';
}
