import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/squad_scenarios.dart';
import '../domain/squad_scenario.dart';

@immutable
class SquadBuilderState {
  const SquadBuilderState({
    this.scenarioIndex = 0,
    this.picks = const [],
    this.isLocked = false,
  });

  final int scenarioIndex;

  /// In pick order.
  final List<SquadCharacter> picks;
  final bool isLocked;

  SquadScenario get scenario => kSquadScenarios[scenarioIndex];

  int get spent => picks.fold(0, (sum, c) => sum + c.price);

  bool isPicked(SquadCharacter c) => picks.contains(c);

  /// Picked characters stay tappable so they can be removed.
  bool canToggle(SquadCharacter c) =>
      isPicked(c) ||
      (picks.length < kSquadSize && spent + c.price <= kSquadBudget);

  SquadBuilderState copyWith({List<SquadCharacter>? picks, bool? isLocked}) {
    return SquadBuilderState(
      scenarioIndex: scenarioIndex,
      picks: picks ?? this.picks,
      isLocked: isLocked ?? this.isLocked,
    );
  }
}

class SquadBuilderController extends AutoDisposeNotifier<SquadBuilderState> {
  @override
  SquadBuilderState build() => const SquadBuilderState();

  /// The fifth pick locks the squad.
  void toggle(SquadCharacter c) {
    if (state.isLocked || !state.canToggle(c)) return;
    final picks = state.isPicked(c)
        ? [
            for (final p in state.picks)
              if (p != c) p,
          ]
        : [...state.picks, c];
    state = state.copyWith(picks: picks, isLocked: picks.length == kSquadSize);
  }

  void lock() {
    if (state.picks.isNotEmpty) state = state.copyWith(isLocked: true);
  }

  void edit() => state = state.copyWith(isLocked: false);

  void nextScenario() {
    state = SquadBuilderState(
      scenarioIndex: (state.scenarioIndex + 1) % kSquadScenarios.length,
    );
  }
}

final squadBuilderProvider =
    NotifierProvider.autoDispose<SquadBuilderController, SquadBuilderState>(
      SquadBuilderController.new,
    );
