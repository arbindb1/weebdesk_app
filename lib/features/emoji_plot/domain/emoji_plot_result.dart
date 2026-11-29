import 'package:flutter/foundation.dart';

import 'emoji_puzzle.dart';

/// Everything the spoiler-free share card shows. Deliberately carries neither
/// the title, the poster, nor emojis the player never opened.
@immutable
class EmojiPlotResult {
  const EmojiPlotResult({
    required this.puzzleNumber,
    required this.dateKey,
    required this.won,
    required this.guessCount,
    required this.seenEmojis,
    required this.streak,
    required this.bestStreak,
  });

  final int puzzleNumber;
  final String dateKey;
  final bool won;
  final int guessCount;

  /// The slots that were open on the final guess.
  final List<String> seenEmojis;
  final int streak;
  final int bestStreak;

  /// "2/4", or "X/4" for a loss.
  String get score => '${won ? guessCount : 'X'}/$kEmojiAttempts';
}
