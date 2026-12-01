import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// Attempts per puzzle; one blur step each.
const int kPosterAttempts = 6;

/// Gaussian sigma by number of misses.
const List<double> kPosterBlurSteps = [28, 20, 14, 8, 4, 0];

double posterSigmaFor(int misses) =>
    kPosterBlurSteps[misses.clamp(0, kPosterBlurSteps.length - 1)];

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

  /// The single, unblurred poster. Null for offline puzzles.
  final String? imageUrl;

  /// The server's view, used to resume or skip practice rounds.
  final int attemptsUsed;
  final bool finished;

  bool get isOffline => id.startsWith(kLocalPosterPrefix);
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
