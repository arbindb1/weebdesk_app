import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/survival_pool.dart';
import 'survival_models.dart';

enum RunPhase { draft, clash, decision, over }

enum RunEnd { defeated, cashedOut, cleared }

@immutable
class ClashResult {
  const ClashResult({
    required this.loadout,
    required this.roll,
    required this.threat,
  });

  final int loadout;
  final int roll;
  final int threat;

  int get total => loadout + roll;
  bool get won => total >= threat;
}

/// Pure rules for one Truck-kun Survival run.
abstract final class SurvivalRules {
  static const int maxRoll = 20;
  static const int offerSize = 3;

  static int loadoutPower(List<SurvivalCard> loadout, SurvivalBoss boss) =>
      loadout.fold(0, (sum, c) => sum + c.powerVs(boss));

  /// Chance (0-1) that `power + roll(0..20)` reaches the boss threat.
  static double odds(int power, int threat) {
    final needed = threat - power;
    if (needed <= 0) return 1;
    if (needed > maxRoll) return 0;
    return (maxRoll - needed + 1) / (maxRoll + 1);
  }

  /// Reward multiplier from equipped cards.
  static double rewardMultiplier(List<SurvivalCard> loadout) {
    final pct = loadout.fold(0, (sum, c) => sum + c.bonusPct);
    var mult = (1 + pct / 100).clamp(0.25, 10.0);
    for (final c in loadout) {
      if (c.doubleLoot) mult *= 2;
    }
    return mult;
  }

  static int reward({
    required int floor,
    required List<SurvivalCard> loadout,
    required bool risking,
  }) {
    final base = SurvivalPool.baseRewards[floor - 1];
    return (base * rewardMultiplier(loadout) * (risking ? 2 : 1)).round();
  }

  /// Deals [offerSize] unseen cards, never all curses.
  static List<SurvivalCard> deal(Set<String> used, Random math) {
    final pool = SurvivalPool.cards.where((c) => !used.contains(c.id)).toList()
      ..shuffle(math);
    final offer = pool.take(offerSize).toList();
    if (offer.every((c) => c.kind == CardKind.curse)) {
      final safe = pool.firstWhere(
        (c) => c.kind != CardKind.curse,
        orElse: () => offer.last,
      );
      offer[offerSize - 1] = safe;
    }
    return offer;
  }

  static List<SurvivalBoss> pickBosses(Random math) => [
    for (final tier in SurvivalPool.bosses) tier[math.nextInt(tier.length)],
  ];

  /// One funny line summing up the run.
  static String epitaph({
    required RunEnd end,
    required int floor,
    required int cleared,
    required SurvivalBoss boss,
    required List<SurvivalCard> loadout,
    required int score,
  }) {
    if (loadout.isEmpty) return 'Got Isekai\'d Again on Floor $floor';
    final byPower = [...loadout]..sort((a, b) => b.power.compareTo(a.power));
    final best = byPower.first.name;
    final second = byPower.length > 1 ? byPower[1].name : null;
    final worst = byPower.last;
    switch (end) {
      case RunEnd.cleared:
        return second == null
            ? 'Survived ${boss.name} with $best'
            : 'Survived ${boss.name} with $best and $second';
      case RunEnd.cashedOut:
        return 'Cashed out on Floor $cleared with $best and $score pts. '
            'Coward? Genius? Both.';
      case RunEnd.defeated:
        final blame = worst.power <= 0 ? ' Blame ${worst.name}.' : '';
        return 'Got Isekai\'d Again on Floor $floor.$blame';
    }
  }
}
