import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';
import 'attribute_hint.dart';
import 'wordle_character.dart';

const int kWordleGuesses = 6;

/// Ids of bundled puzzles start with this; they are judged on-device.
const String kLocalWordlePrefix = 'local-';

/// Today's mystery. The answer is only known for offline puzzles.
@immutable
class WordlePuzzle {
  const WordlePuzzle({
    required this.id,
    this.number = 0,
    this.maxGuesses = kWordleGuesses,
    this.answer,
  });

  factory WordlePuzzle.fromJson(Json json) {
    final id = json['id'] ?? json['puzzle_id'];
    if (id == null) throw const FormatException('Puzzle has no id');
    final max = jsonInt(json['max_guesses']);
    return WordlePuzzle(
      id: '$id',
      number: jsonInt(json['number']),
      maxGuesses: max > 0 ? max : kWordleGuesses,
    );
  }

  final String id;

  /// Public puzzle number; 0 when unknown.
  final int number;
  final int maxGuesses;

  /// Set only for bundled puzzles.
  final WordleCharacter? answer;

  bool get isOffline => id.startsWith(kLocalWordlePrefix);
}

/// Server or on-device verdict for one guess.
@immutable
class WordleGuessResult {
  const WordleGuessResult({
    required this.guess,
    required this.hints,
    required this.correct,
    this.answer,
  });

  /// `{correct, character, hints: [..] | {attr: {..}}, answer?}`
  factory WordleGuessResult.fromJson(Json json, WordleSuggestion picked) {
    final raw = json['hints'];
    final hints = <AttributeHint>[
      if (raw is List)
        for (final h in raw.whereType<Map>())
          AttributeHint.fromJson(h.cast<String, dynamic>())
      else if (raw is Map)
        for (final e in raw.entries)
          if (WordleAttribute.tryParse(e.key) case final attr?)
            AttributeHint.fromJson(
              (e.value as Map).cast<String, dynamic>(),
              attribute: attr,
            ),
    ]..sort((a, b) => a.attribute.index.compareTo(b.attribute.index));
    if (hints.length != WordleAttribute.values.length) {
      throw const FormatException('Expected four hints');
    }
    final character = json['character'];
    final answer = json['answer'];
    return WordleGuessResult(
      guess: character is Map
          ? WordleCharacter.fromJson(character.cast()).suggestion
          : picked,
      hints: List.unmodifiable(hints),
      correct: json['correct'] == true,
      answer: answer is Map ? WordleCharacter.fromJson(answer.cast()) : null,
    );
  }

  final WordleSuggestion guess;
  final List<AttributeHint> hints;
  final bool correct;

  /// Revealed once the round is over, when the server sends it.
  final WordleCharacter? answer;
}

/// One filled row.
@immutable
class WordleRow {
  const WordleRow({required this.guess, required this.hints});

  final WordleSuggestion guess;
  final List<AttributeHint> hints;

  bool get isCorrect => hints.every((h) => h.match == HintMatch.exact);
}

/// Guess rows so far. Immutable.
@immutable
class WordleBoard {
  const WordleBoard({
    this.rows = const [],
    this.maxGuesses = kWordleGuesses,
    this.won = false,
  });

  final List<WordleRow> rows;
  final int maxGuesses;
  final bool won;

  int get guessesUsed => rows.length;
  int get guessesLeft => maxGuesses - rows.length;
  bool get isFinished => won || rows.length >= maxGuesses;

  /// 7 minus guesses on a win (6 for a first-try solve), 0 on a loss.
  int get score => won ? maxGuesses + 1 - guessesUsed : 0;

  /// "3/6" or "X/6".
  String get meter => '${won ? guessesUsed : 'X'}/$maxGuesses';

  bool hasGuessed(String id) => rows.any((r) => r.guess.id == id);

  WordleBoard withGuess(WordleGuessResult result) => WordleBoard(
    rows: List.unmodifiable([
      ...rows,
      WordleRow(guess: result.guess, hints: result.hints),
    ]),
    maxGuesses: maxGuesses,
    won: result.correct,
  );

  /// Spoiler-free text grid, one line per guess.
  String get emojiGrid =>
      rows.map((r) => r.hints.map((h) => h.match.emoji).join()).join('\n');
}
