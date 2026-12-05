import 'package:flutter/foundation.dart';

import 'poster_puzzle.dart';

const List<String> _ranks = [
  'ONE-SHOT',
  'CLEAN SNIPE',
  'SHARP EYE',
  'STEADY AIM',
  'LATE LOCK',
  'LAST BULLET',
];

/// "1/6 ONE-SHOT", or "X/6 ESCAPED" for a loss.
String posterRankStamp({required bool won, required int guessCount}) {
  if (!won) return 'X/$kPosterAttempts ESCAPED';
  final rank = _ranks[(guessCount - 1).clamp(0, _ranks.length - 1)];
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
