import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/arcade_state_repository.dart';
import '../data/survival_pool.dart';
import '../domain/survival_models.dart';
import '../domain/survival_run.dart';

/// Id of this mode in `ArcadeState.bonusModes`.
const String truckKunModeId = 'truck_kun';

@immutable
class SurvivalState {
  const SurvivalState({
    required this.bosses,
    required this.floor,
    required this.loadout,
    required this.offer,
    required this.phase,
    required this.pot,
    required this.risking,
    required this.prevBestScore,
    required this.prevBestFloor,
    this.clash,
    this.end,
    this.cleared = 0,
    this.score = 0,
    this.epitaph = '',
  });

  final List<SurvivalBoss> bosses;

  /// Current floor, 1-5.
  final int floor;
  final List<SurvivalCard> loadout;
  final List<SurvivalCard> offer;
  final RunPhase phase;

  /// Points earned this run, lost if defeated.
  final int pot;

  /// True when this floor was entered by risking (2x reward).
  final bool risking;
  final int prevBestScore;
  final int prevBestFloor;
  final ClashResult? clash;
  final RunEnd? end;

  /// Floors survived so far.
  final int cleared;
  final int score;
  final String epitaph;

  SurvivalBoss get boss => bosses[floor - 1];
  int get power => SurvivalRules.loadoutPower(loadout, boss);
  int get nextReward =>
      SurvivalRules.reward(floor: floor, loadout: loadout, risking: risking);
  bool get isNewBest => (score > prevBestScore) || cleared > prevBestFloor;

  /// Odds against the next floor with the gear held right now.
  double get nextFloorOdds => floor >= SurvivalPool.floors
      ? 0
      : SurvivalRules.odds(
          SurvivalRules.loadoutPower(loadout, bosses[floor]),
          bosses[floor].threat,
        );

  SurvivalState copyWith({
    int? floor,
    List<SurvivalCard>? loadout,
    List<SurvivalCard>? offer,
    RunPhase? phase,
    int? pot,
    bool? risking,
    ClashResult? clash,
    RunEnd? end,
    int? cleared,
    int? score,
    String? epitaph,
  }) => SurvivalState(
    bosses: bosses,
    floor: floor ?? this.floor,
    loadout: loadout ?? this.loadout,
    offer: offer ?? this.offer,
    phase: phase ?? this.phase,
    pot: pot ?? this.pot,
    risking: risking ?? this.risking,
    prevBestScore: prevBestScore,
    prevBestFloor: prevBestFloor,
    clash: clash ?? this.clash,
    end: end ?? this.end,
    cleared: cleared ?? this.cleared,
    score: score ?? this.score,
    epitaph: epitaph ?? this.epitaph,
  );
}

class SurvivalController extends AutoDisposeNotifier<SurvivalState> {
  SurvivalController({Random? random}) : _random = random ?? Random();

  final Random _random;

  @override
  SurvivalState build() => _fresh();

  SurvivalState _fresh() {
    final repo = ref.read(arcadeStateRepositoryProvider);
    final arcade = ref.read(arcadeStateControllerProvider);
    return SurvivalState(
      bosses: SurvivalRules.pickBosses(_random),
      floor: 1,
      loadout: const [],
      offer: SurvivalRules.deal(const {}, _random),
      phase: RunPhase.draft,
      pot: 0,
      risking: false,
      prevBestScore: arcade.bonus(truckKunModeId).highScore,
      prevBestFloor: repo.truckKunBestFloor,
    );
  }

  void restart() => state = _fresh();

  /// Equips [card] and rolls the clash for this floor.
  void pick(SurvivalCard card) {
    if (state.phase != RunPhase.draft || !state.offer.contains(card)) return;
    final loadout = [...state.loadout, card];
    final boss = state.boss;
    state = state.copyWith(
      loadout: loadout,
      phase: RunPhase.clash,
      clash: ClashResult(
        loadout: SurvivalRules.loadoutPower(loadout, boss),
        roll: _random.nextInt(SurvivalRules.maxRoll + 1),
        threat: boss.threat,
      ),
    );
  }

  /// Leaves the clash screen: defeat, final clear, or the push-your-luck call.
  void continueAfterClash() {
    final clash = state.clash;
    if (state.phase != RunPhase.clash || clash == null) return;
    if (!clash.won) {
      _finish(RunEnd.defeated, score: 0, cleared: state.cleared);
      return;
    }
    final pot = state.pot + state.nextReward;
    final cleared = state.floor;
    if (cleared >= SurvivalPool.floors) {
      state = state.copyWith(pot: pot);
      _finish(RunEnd.cleared, score: pot, cleared: cleared);
      return;
    }
    state = state.copyWith(
      pot: pot,
      cleared: cleared,
      phase: RunPhase.decision,
    );
  }

  void cashOut() {
    if (state.phase != RunPhase.decision) return;
    _finish(RunEnd.cashedOut, score: state.pot, cleared: state.cleared);
  }

  /// Takes on the next floor for double reward.
  void risk() {
    if (state.phase != RunPhase.decision) return;
    final next = state.floor + 1;
    if (next >= 4) {
      unawaited(ref.read(arcadeStateRepositoryProvider).incrementGreed());
    }
    state = state.copyWith(
      floor: next,
      risking: true,
      phase: RunPhase.draft,
      offer: SurvivalRules.deal({for (final c in state.loadout) c.id}, _random),
    );
  }

  void _finish(RunEnd end, {required int score, required int cleared}) {
    final floor = state.floor;
    state = state.copyWith(
      phase: RunPhase.over,
      end: end,
      score: score,
      cleared: cleared,
      epitaph: SurvivalRules.epitaph(
        end: end,
        floor: floor,
        cleared: cleared,
        boss: state.boss,
        loadout: state.loadout,
        score: score,
      ),
    );
    unawaited(_persist(score, cleared, won: end != RunEnd.defeated));
  }

  Future<void> _persist(int score, int cleared, {required bool won}) async {
    await ref
        .read(arcadeStateControllerProvider.notifier)
        .recordBonusRun(truckKunModeId, score: score, won: won);
    await ref.read(arcadeStateRepositoryProvider).recordTruckKunFloor(cleared);
  }
}

final survivalControllerProvider =
    NotifierProvider.autoDispose<SurvivalController, SurvivalState>(
      SurvivalController.new,
    );
