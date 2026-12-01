import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// Emojis in a puzzle, and how many are shown before the first guess.
const int kEmojiSlots = 6;
const int kEmojiStartRevealed = 3;

/// Guesses per puzzle; each miss opens one more slot.
const int kEmojiAttempts = 6;

/// Ids of bundled offline puzzles start with this.
const String kLocalEmojiPrefix = 'local-';

/// Slots open after [misses] wrong guesses.
int emojiRevealedFor(int misses) =>
    (kEmojiStartRevealed + misses).clamp(kEmojiStartRevealed, kEmojiSlots);

/// Today's puzzle from `GET /api/v1/arcade/emoji-plot`.
@immutable
class EmojiPuzzle {
  const EmojiPuzzle({
    required this.id,
    required this.emojis,
    this.number = 0,
    this.attemptsUsed = 0,
    this.finished = false,
  });

  factory EmojiPuzzle.fromJson(Json json) {
    final id = json['id'];
    // `slots` is all six; `emojis` is only what the server has revealed.
    final raw = json['slots'] ?? json['emojis'];
    final emojis = raw is List
        ? [
            for (final e in raw)
              if (e is String && e.isNotEmpty) e,
          ]
        : const <String>[];
    if (id == null || emojis.length != kEmojiSlots) {
      throw const FormatException('Emoji puzzle needs an id and 6 emojis');
    }
    return EmojiPuzzle(
      id: '$id',
      number: jsonInt(json['number']),
      emojis: emojis,
      attemptsUsed: jsonInt(json['attempts_used']),
      finished: json['finished'] == true,
    );
  }

  final String id;

  /// Public puzzle number; 0 when unknown.
  final int number;
  final List<String> emojis;

  /// The server's view, used to resume or skip practice rounds.
  final int attemptsUsed;
  final bool finished;
}

/// Response of `POST /api/v1/arcade/emoji-plot/guess`.
@immutable
class EmojiGuessResult {
  const EmojiGuessResult({
    required this.correct,
    this.answerTitle,
    this.posterUrl,
  });

  factory EmojiGuessResult.fromJson(Json json) {
    final answer = json['answer'];
    String? field(String key) {
      final value = answer is Map ? answer[key] : null;
      return value is String && value.isNotEmpty ? value : null;
    }

    return EmojiGuessResult(
      correct: json['correct'] == true,
      answerTitle: field('title'),
      posterUrl: field('poster_url'),
    );
  }

  final bool correct;

  /// Answer fields are sent when correct or on the last attempt.
  final String? answerTitle;
  final String? posterUrl;
}
