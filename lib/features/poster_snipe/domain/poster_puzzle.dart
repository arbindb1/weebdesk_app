import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// Attempts per puzzle; one blur and zoom step each.
const int kPosterAttempts = 6;

/// Gaussian sigma by number of misses.
const List<double> kPosterBlurSteps = [14, 10, 7, 4, 2, 0];

/// Sniper zoom by number of misses.
const List<double> kPosterZoomSteps = [2.6, 2.1, 1.7, 1.35, 1.1, 1];

/// Hint tiers, vaguest first. Each miss or skip unlocks the next one.
const List<String> kPosterHintTiers = [
  'ABSTRACT',
  'YEAR & GENRE',
  'STUDIO & EPS',
  'PLOT',
  'GIVEAWAY',
];

/// Hints open after [misses] misses, out of the [available] ones.
int posterUnlockedHints(int misses, int available) =>
    misses.clamp(0, min(available, kPosterHintTiers.length));

/// [preferred] hints tier by tier, with [fallback] filling the tiers it lacks.
List<String> overlayPosterHints(
  List<String> preferred,
  List<String> fallback,
) => List.unmodifiable(
  [
    ...preferred,
    ...fallback.skip(preferred.length),
  ].take(kPosterHintTiers.length),
);

/// Reads `unlocked_hints`. Stops at the first unusable entry so that later
/// hints never slide into an earlier tier.
List<String> posterHintsFromJson(Object? value) {
  if (value is! List) return const [];
  return List.unmodifiable(
    value
        .takeWhile((h) => h is String && h.trim().isNotEmpty)
        .map((h) => (h as String).trim()),
  );
}

double posterSigmaFor(int misses) =>
    kPosterBlurSteps[misses.clamp(0, kPosterBlurSteps.length - 1)];

double posterScaleFor(int misses) =>
    kPosterZoomSteps[misses.clamp(0, kPosterZoomSteps.length - 1)];

/// A guess stored as an empty string is a skip.
const String kPosterSkip = '';

/// Ids of bundled offline puzzles start with this.
const String kLocalPosterPrefix = 'local-';

/// Today's puzzle from `GET /api/v1/arcade/poster-snipe`.
@immutable
class PosterPuzzle {
  const PosterPuzzle({
    required this.id,
    this.number = 0,
    this.imageUrl,
    this.attemptsUsed = 0,
    this.finished = false,
    this.title,
    this.year,
    this.genre,
    this.hints = const [],
  });

  factory PosterPuzzle.fromJson(Json json) {
    final id = json['id'];
    final imageUrl = json['image_url'];
    if (id == null || imageUrl is! String || imageUrl.isEmpty) {
      throw const FormatException('Poster puzzle needs an id and image_url');
    }
    return PosterPuzzle(
      id: '$id',
      number: jsonInt(json['number']),
      imageUrl: imageUrl,
      attemptsUsed: jsonInt(json['attempts_used']),
      finished: json['finished'] == true,
      hints: posterHintsFromJson(json['unlocked_hints']),
    );
  }

  final String id;

  /// Public puzzle number; 0 when unknown.
  final int number;

  /// The single, unblurred poster.
  final String? imageUrl;

  /// The server's view, used to resume or skip practice rounds.
  final int attemptsUsed;
  final bool finished;

  /// Known only for on-device puzzles; the server withholds it.
  final String? title;

  /// Release facts, when known.
  final int? year;
  final String? genre;

  /// Ordered by [kPosterHintTiers]; may hold fewer than all of them.
  final List<String> hints;

  bool get isJudgedLocally => title != null;

  PosterPuzzle withHints(List<String> hints) => PosterPuzzle(
    id: id,
    number: number,
    imageUrl: imageUrl,
    attemptsUsed: attemptsUsed,
    finished: finished,
    title: title,
    year: year,
    genre: genre,
    hints: hints,
  );
}

/// The English name, else whatever default the server sent.
String? _englishTitle(Map<Object?, Object?> anime) {
  for (final key in const ['title_english', 'display_title', 'title']) {
    final value = anime[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

/// Response of `POST /api/v1/arcade/poster-snipe/guess`.
@immutable
class PosterGuessResult {
  const PosterGuessResult({
    required this.correct,
    this.answerTitle,
    this.unlockedHints = const [],
  });

  factory PosterGuessResult.fromJson(Json json) {
    final answer = json['answer'];
    return PosterGuessResult(
      correct: json['correct'] == true,
      answerTitle: answer is Map ? _englishTitle(answer) : null,
      unlockedHints: posterHintsFromJson(json['unlocked_hints']),
    );
  }

  final bool correct;
  final List<String> unlockedHints;

  /// Sent when the guess was correct or the last attempt.
  final String? answerTitle;
}
