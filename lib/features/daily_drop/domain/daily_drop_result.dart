import 'package:flutter/foundation.dart';

import 'daily_drop_round.dart';

/// Everything the 9:16 share card shows. Pure data, no providers.
@immutable
class DailyDropResult {
  const DailyDropResult({
    required this.puzzleNumber,
    required this.dateKey,
    required this.won,
    required this.marks,
    required this.streak,
    required this.bestStreak,
    this.answerTitle,
  });

  factory DailyDropResult.fromRound(
    DailyDropRound round, {
    String? answerTitle,
  }) {
    final p = round.progress;
    return DailyDropResult(
      puzzleNumber: round.puzzle.number,
      dateKey: p.dateKey ?? '',
      won: round.won,
      marks: round.marks,
      streak: p.streak,
      bestStreak: p.bestStreak,
      answerTitle: answerTitle,
    );
  }

  final int puzzleNumber;
  final String dateKey;
  final bool won;
  final List<GuessMark> marks;
  final int streak;
  final int bestStreak;
  final String? answerTitle;

  int get guessCount => marks.where((m) => m != GuessMark.unused).length;

  /// Wordle-style score: "3/6" or "X/6".
  String get score => '${won ? guessCount : 'X'}/${marks.length}';

  String get emojiGrid => marks.map((m) => m.emoji).join();
}
