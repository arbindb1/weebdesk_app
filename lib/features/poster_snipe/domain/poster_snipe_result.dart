import 'package:flutter/foundation.dart';

import 'poster_puzzle.dart';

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
