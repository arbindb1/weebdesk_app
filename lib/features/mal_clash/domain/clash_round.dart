import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// Stats the API can compare. Names match the `stat` request value.
enum ClashStat {
  score('Score'),
  members('Members'),
  favorites('Favorites');

  const ClashStat(this.label);

  final String label;

  /// Scores keep two decimals; counts get thousands separators.
  String format(num value) {
    if (this == ClashStat.score) return value.toStringAsFixed(2);
    return value.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }
}

enum ClashGuess { higher, lower }

/// Decimal columns can arrive as strings, so parse rather than cast.
num? _numOrNull(Object? value) => value == null ? null : num.parse('$value');

@immutable
class ClashAnime {
  const ClashAnime({
    required this.id,
    required this.title,
    this.imageUrl,
    this.value,
  });

  factory ClashAnime.fromJson(Json json) => ClashAnime(
    id: jsonInt(json['id']),
    title: json['title'] as String,
    imageUrl: json['image_url'] as String?,
    value: _numOrNull(json['value']),
  );

  final int id;
  final String title;
  final String? imageUrl;

  /// `null` while hidden (the right-hand side before a guess).
  final num? value;
}

@immutable
class ClashRound {
  const ClashRound({
    required this.stat,
    required this.left,
    required this.right,
  });

  factory ClashRound.fromJson(Json json) => ClashRound(
    stat: ClashStat.values.byName(json['stat'] as String),
    left: ClashAnime.fromJson(json['left'] as Json),
    right: ClashAnime.fromJson(json['right'] as Json),
  );

  final ClashStat stat;
  final ClashAnime left;
  final ClashAnime right;
}

/// Response of `POST /api/v1/arcade/mal-clash/guess`.
@immutable
class ClashResult {
  const ClashResult({
    required this.correct,
    required this.leftValue,
    required this.rightValue,
  });

  factory ClashResult.fromJson(Json json) => ClashResult(
    correct: json['correct'] == true,
    leftValue: _numOrNull(json['left_value'])!,
    rightValue: _numOrNull(json['right_value'])!,
  );

  final bool correct;
  final num leftValue;
  final num rightValue;
}
