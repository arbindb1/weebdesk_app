import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// Attempts per puzzle; one blur and zoom step each.
const int kPosterAttempts = 6;

/// Gaussian sigma by number of misses.
const List<double> kPosterBlurSteps = [14, 10, 7, 4, 2, 0];

/// Sniper zoom by number of misses.
const List<double> kPosterZoomSteps = [2.6, 2.1, 1.7, 1.35, 1.1, 1];

/// Misses needed before each hint shows.
const int kPosterYearHintMisses = 2;
const int kPosterGenreHintMisses = 4;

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
    this.choices = const [],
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

  /// Hints, when known.
  final int? year;
  final String? genre;

  /// Multiple-choice titles. Empty means the player searches instead.
  final List<String> choices;

  bool get isJudgedLocally => title != null;
}

/// Response of `POST /api/v1/arcade/poster-snipe/guess`.
@immutable
class PosterGuessResult {
  const PosterGuessResult({required this.correct, this.answerTitle});

  factory PosterGuessResult.fromJson(Json json) {
    final answer = json['answer'];
    return PosterGuessResult(
      correct: json['correct'] == true,
      answerTitle: answer is Map && answer['title'] is String
          ? answer['title'] as String
          : null,
    );
  }

  final bool correct;

  /// Sent when the guess was correct or the last attempt.
  final String? answerTitle;
}
