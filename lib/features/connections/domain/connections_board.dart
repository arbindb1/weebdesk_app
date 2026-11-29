import 'dart:math';

import 'package:flutter/foundation.dart';

import 'connections_puzzle.dart';

/// Round progress. Immutable; transitions return new copies.
@immutable
class ConnectionsBoard {
  const ConnectionsBoard({
    required this.order,
    this.solved = const [],
    this.guesses = const [],
    this.mistakes = 0,
    this.maxMistakes = kConnectionsMistakes,
  });

  factory ConnectionsBoard.start(ConnectionsPuzzle puzzle) => ConnectionsBoard(
    order: List.unmodifiable(puzzle.tiles.map((t) => t.id)),
    maxMistakes: puzzle.maxMistakes,
  );

  /// Unsolved tile ids in display order.
  final List<String> order;

  /// Solved groups, in the order they were found.
  final List<ConnectionsGroup> solved;

  /// Every submitted set of four, in order (for the share card).
  final List<List<String>> guesses;
  final int mistakes;
  final int maxMistakes;

  int get mistakesLeft => maxMistakes - mistakes;
  bool get won => solved.length == kGroupCount;
  bool get lost => !won && mistakes >= maxMistakes;
  bool get isFinished => won || lost;

  /// Mistakes left plus one on a win (5 is perfect), 0 on a loss.
  int get score => won ? mistakesLeft + 1 : 0;

  /// True when this exact set of four was already submitted.
  bool tried(Set<String> ids) =>
      guesses.any((g) => g.length == ids.length && g.every(ids.contains));

  ConnectionsBoard _with({
    List<String>? order,
    List<ConnectionsGroup>? solved,
    required List<String> guess,
    int? mistakes,
  }) => ConnectionsBoard(
    order: order ?? this.order,
    solved: solved ?? this.solved,
    guesses: List.unmodifiable([...guesses, List<String>.unmodifiable(guess)]),
    mistakes: mistakes ?? this.mistakes,
    maxMistakes: maxMistakes,
  );

  /// Moves [group]'s tiles out of the grid and onto the solved banners.
  ConnectionsBoard withSolved(ConnectionsGroup group, List<String> guess) =>
      _with(
        order: List.unmodifiable(
          order.where((id) => !group.tileIds.contains(id)),
        ),
        solved: List.unmodifiable([...solved, group]),
        guess: guess,
      );

  ConnectionsBoard withMistake(List<String> guess) =>
      _with(guess: guess, mistakes: mistakes + 1);

  ConnectionsBoard shuffled(Random random) => ConnectionsBoard(
    order: List.unmodifiable([...order]..shuffle(random)),
    solved: solved,
    guesses: guesses,
    mistakes: mistakes,
    maxMistakes: maxMistakes,
  );

  /// One row per guess; each square is the tier of that tile's true group,
  /// or null when the solution is unknown. Spoiler-free: no titles.
  List<List<ConnectionsTier?>> shareRows(List<ConnectionsGroup> groups) {
    ConnectionsTier? tierOf(String id) {
      for (final g in groups) {
        if (g.tileIds.contains(id)) return g.tier;
      }
      return null;
    }

    return [
      for (final guess in guesses) [for (final id in guess) tierOf(id)],
    ];
  }
}
