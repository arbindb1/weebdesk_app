import 'package:flutter/foundation.dart';

import 'anigrid_puzzle.dart';
import 'grid_anime.dart';

/// A correct pick in one cell.
@immutable
class GridPlacement {
  const GridPlacement({required this.anime, required this.rarityPercent});

  final GridAnime anime;
  final double rarityPercent;

  /// Rarer picks are worth more: 100 minus the rarity percent.
  double get points => 100 - rarityPercent.clamp(0, 100);

  /// e.g. "4.2%".
  String get rarityLabel => rarityPercent > 0 && rarityPercent < 0.1
      ? '<0.1%'
      : '${rarityPercent.toStringAsFixed(1)}%';
}

/// The 3x3 board. Cells are indexed row-major.
@immutable
class AniGridBoard {
  AniGridBoard({this.maxGuesses = kGridGuesses})
    : cells = List.unmodifiable(
        List<GridPlacement?>.filled(kGridSize * kGridSize, null),
      ),
      guessesUsed = 0;

  const AniGridBoard._(this.cells, this.guessesUsed, this.maxGuesses);

  final List<GridPlacement?> cells;
  final int guessesUsed;
  final int maxGuesses;

  static int indexOf(int row, int col) => row * kGridSize + col;

  GridPlacement? at(int row, int col) => cells[indexOf(row, col)];

  int get guessesLeft => (maxGuesses - guessesUsed).clamp(0, maxGuesses);
  int get correctCount => cells.whereType<GridPlacement>().length;
  bool get isFull => correctCount == cells.length;
  bool get isFinished => isFull || guessesLeft == 0;

  /// Sum of each correct cell's points (0-900, higher is rarer).
  double get rarityScore =>
      cells.whereType<GridPlacement>().fold(0, (sum, p) => sum + p.points);

  int get rarityScoreRounded => rarityScore.round();

  Set<String> get placedIds => {
    for (final p in cells.whereType<GridPlacement>()) p.anime.id,
  };

  bool isPlaced(String animeId) => placedIds.contains(animeId);

  /// Uses one guess and fills the cell.
  AniGridBoard placed(int row, int col, GridPlacement placement) {
    final next = [...cells]..[indexOf(row, col)] = placement;
    return AniGridBoard._(List.unmodifiable(next), guessesUsed + 1, maxGuesses);
  }

  /// Uses one guess; the cell stays empty.
  AniGridBoard missed() => AniGridBoard._(cells, guessesUsed + 1, maxGuesses);
}
