import 'package:flutter/foundation.dart';

import '../domain/arena_contender.dart';
import '../domain/arena_match.dart';

enum ArenaPhase { loading, loadFailed, picking, voting, advancing, champion }

@immutable
class ArenaRunState {
  const ArenaRunState({
    this.phase = ArenaPhase.loading,
    this.rounds = const [],
    this.matchIndex = 0,
    this.pickedId,
    this.champion,
    this.error,
  });

  final ArenaPhase phase;

  /// Every round so far; the last one is being played.
  final List<List<ArenaMatch>> rounds;
  final int matchIndex;

  /// The pick awaiting the server.
  final int? pickedId;
  final ArenaContender? champion;
  final String? error;

  ArenaMatch? get match => rounds.isEmpty ? null : rounds.last[matchIndex];

  /// E.g. `Quarterfinals 2/4`.
  String get roundLabel {
    if (rounds.isEmpty) return '';
    final total = rounds.last.length;
    return '${arenaRoundName(total)} ${matchIndex + 1}/$total';
  }

  ArenaRunState copyWith({
    ArenaPhase? phase,
    List<List<ArenaMatch>>? rounds,
    int? matchIndex,
    int? pickedId,
    ArenaContender? champion,
    String? error,
  }) {
    return ArenaRunState(
      phase: phase ?? this.phase,
      rounds: rounds ?? this.rounds,
      matchIndex: matchIndex ?? this.matchIndex,
      // The pending pick and errors never carry over to the next transition.
      pickedId: pickedId,
      champion: champion ?? this.champion,
      error: error,
    );
  }
}
