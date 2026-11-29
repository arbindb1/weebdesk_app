import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';
import 'grid_anime.dart';
import 'grid_constraint.dart';

/// Rows and columns per side.
const int kGridSize = 3;

/// Default guess cap: one per cell.
const int kGridGuesses = 9;

/// Ids of bundled offline grids start with this.
const String kLocalGridPrefix = 'local-';

/// Today's grid from `GET /api/v1/arcade/anigrid`.
@immutable
class AniGridPuzzle {
  const AniGridPuzzle({
    required this.id,
    required this.rows,
    required this.columns,
    this.number = 0,
    this.maxGuesses = kGridGuesses,
  });

  factory AniGridPuzzle.fromJson(Json json) {
    List<GridConstraint> side(Object? raw) {
      if (raw is! List || raw.length != kGridSize) {
        throw const FormatException('A grid side needs 3 constraints');
      }
      return List.unmodifiable(raw.map(GridConstraint.fromJson));
    }

    final id = json['id'];
    if (id == null) throw const FormatException('Grid needs an id');
    final cap = jsonInt(json['max_guesses']);
    return AniGridPuzzle(
      id: '$id',
      number: jsonInt(json['number']),
      rows: side(json['rows']),
      columns: side(json['columns'] ?? json['cols']),
      maxGuesses: cap > 0 ? cap : kGridGuesses,
    );
  }

  final String id;

  /// Public puzzle number; 0 when unknown.
  final int number;
  final List<GridConstraint> rows;
  final List<GridConstraint> columns;
  final int maxGuesses;

  bool get isOffline => id.startsWith(kLocalGridPrefix);

  /// e.g. "MAPPA × Action".
  String cellLabel(int row, int col) =>
      '${rows[row].label} × ${columns[col].label}';
}

/// Response of `POST /api/v1/arcade/anigrid/guess`.
@immutable
class GridGuessResult {
  const GridGuessResult({
    required this.correct,
    this.rarityPercent = 100,
    this.anime,
  });

  factory GridGuessResult.fromJson(Json json) {
    final rarity = num.tryParse('${json['rarity_percent'] ?? ''}');
    return GridGuessResult(
      correct: json['correct'] == true,
      rarityPercent: (rarity ?? 100).toDouble().clamp(0, 100),
      anime: GridAnime.tryParse(json['anime']),
    );
  }

  final bool correct;

  /// Share of players who picked this anime for the cell. Unknown counts as
  /// the most common pick.
  final double rarityPercent;

  /// Server's copy of the anime, used for its poster.
  final GridAnime? anime;
}
