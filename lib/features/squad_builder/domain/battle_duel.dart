import 'package:flutter/foundation.dart';

import 'auction_models.dart';

/// Compare order and short labels; keys match `AuctionCharacter.stats`.
const List<({String key, String label})> kBattleStats = [
  (key: 'attack', label: 'ATK'),
  (key: 'speed', label: 'SPD'),
  (key: 'iq', label: 'IQ'),
  (key: 'hax', label: 'HAX'),
  (key: 'durability', label: 'DUR'),
];

enum DuelOutcome { you, rival, draw }

/// One 1v1: slot N of your squad against slot N of the rival's.
///
/// Same rules as the server's `AuctionMatchService.battle`: most stats won,
/// then power level, then total stats, otherwise a draw.
@immutable
class BattleDuel {
  const BattleDuel({required this.you, required this.rival});

  final AuctionCharacter you;
  final AuctionCharacter rival;

  static List<BattleDuel> fromRoom(AuctionRoom room) {
    final mine = room.me.squad;
    final theirs = room.rival.squad;
    return [
      for (var i = 0; i < mine.length && i < theirs.length; i++)
        BattleDuel(you: mine[i].character, rival: theirs[i].character),
    ];
  }

  /// Who takes stat [index] of [kBattleStats].
  DuelOutcome statOutcome(int index) {
    final key = kBattleStats[index].key;
    return _compare(you.stats[key] ?? 0, rival.stats[key] ?? 0);
  }

  /// Stats won by [side] among the first [revealed].
  int statWins(DuelOutcome side, [int? revealed]) {
    var wins = 0;
    for (var i = 0; i < (revealed ?? kBattleStats.length); i++) {
      if (statOutcome(i) == side) wins++;
    }
    return wins;
  }

  DuelOutcome get outcome {
    int total(AuctionCharacter c) => c.stats.values.fold(0, (a, b) => a + b);

    for (final result in [
      _compare(statWins(DuelOutcome.you), statWins(DuelOutcome.rival)),
      _compare(you.powerLevel, rival.powerLevel),
      _compare(total(you), total(rival)),
    ]) {
      if (result != DuelOutcome.draw) return result;
    }
    return DuelOutcome.draw;
  }

  /// True when stats were level and power or totals decided it.
  bool get wasTieBreak =>
      statWins(DuelOutcome.you) == statWins(DuelOutcome.rival) &&
      outcome != DuelOutcome.draw;

  static DuelOutcome _compare(int a, int b) => a > b
      ? DuelOutcome.you
      : b > a
      ? DuelOutcome.rival
      : DuelOutcome.draw;
}

/// Duels won by [side].
int duelWins(Iterable<BattleDuel> duels, DuelOutcome side) =>
    duels.where((d) => d.outcome == side).length;

/// Most 1v1 wins takes the match.
DuelOutcome matchOutcome(List<BattleDuel> duels) {
  final you = duelWins(duels, DuelOutcome.you);
  final rival = duelWins(duels, DuelOutcome.rival);
  return you > rival
      ? DuelOutcome.you
      : rival > you
      ? DuelOutcome.rival
      : DuelOutcome.draw;
}
