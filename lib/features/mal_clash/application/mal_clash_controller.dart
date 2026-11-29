import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../data/mal_clash_repository.dart';
import '../domain/clash_round.dart';

enum ClashPhase { loading, loadFailed, guessing, submitting, revealed, over }

@immutable
class ClashRunState {
  const ClashRunState({
    this.stat = ClashStat.score,
    this.phase = ClashPhase.loading,
    this.round,
    this.result,
    this.streak = 0,
    this.startingBest = 0,
    this.error,
  });

  final ClashStat stat;
  final ClashPhase phase;
  final ClashRound? round;
  final ClashResult? result;
  final int streak;

  /// Personal best when this run began.
  final int startingBest;
  final String? error;

  bool get isNewBest => streak > startingBest;

  ClashRunState copyWith({
    ClashPhase? phase,
    ClashRound? round,
    ClashResult? result,
    int? streak,
    String? error,
  }) {
    return ClashRunState(
      stat: stat,
      phase: phase ?? this.phase,
      round: round ?? this.round,
      result: result ?? this.result,
      streak: streak ?? this.streak,
      startingBest: startingBest,
      // Errors never carry over to the next transition.
      error: error,
    );
  }
}

/// One run: guess until the first miss.
class MalClashController extends AutoDisposeNotifier<ClashRunState> {
  /// How long the revealed numbers stay up before moving on.
  static const Duration revealHold = Duration(milliseconds: 1600);

  final List<ClashRound> _queue = [];
  Timer? _advance;

  /// Bumped on restart and dispose so late responses are dropped.
  int _run = 0;

  @override
  ClashRunState build() {
    ref.onDispose(() {
      _run++;
      _advance?.cancel();
    });
    _queue.clear();
    Future.microtask(() => _start(ClashStat.score));
    return const ClashRunState();
  }

  /// Switching stats starts a fresh run.
  void selectStat(ClashStat stat) {
    if (stat != state.stat) _start(stat);
  }

  void replay() => _start(state.stat);

  /// Retries a failed batch load without losing the streak.
  Future<void> retry() => _nextRound();

  Future<void> _start(ClashStat stat) {
    _run++;
    _advance?.cancel();
    _queue.clear();
    state = ClashRunState(
      stat: stat,
      startingBest: ref.read(arcadeStateControllerProvider).malClash.highScore,
    );
    return _nextRound();
  }

  Future<void> _nextRound() async {
    final run = _run;
    if (_queue.isEmpty) {
      _setPhase(ClashPhase.loading);
      try {
        final batch = await ref
            .read(malClashRepositoryProvider)
            .fetchBatch(state.stat);
        if (run != _run) return;
        _queue.addAll(batch);
      } catch (e) {
        if (run != _run) return;
        _setPhase(ClashPhase.loadFailed, error: apiErrorMessage(e));
        return;
      }
      if (_queue.isEmpty) {
        _setPhase(ClashPhase.loadFailed, error: 'No anime to compare yet.');
        return;
      }
    }
    state = ClashRunState(
      stat: state.stat,
      phase: ClashPhase.guessing,
      round: _queue.removeAt(0),
      streak: state.streak,
      startingBest: state.startingBest,
    );
  }

  void _setPhase(ClashPhase phase, {String? error}) {
    state = state.copyWith(phase: phase, error: error);
  }

  Future<void> guess(ClashGuess guess) async {
    final round = state.round;
    if (state.phase != ClashPhase.guessing || round == null) return;
    final run = _run;
    _setPhase(ClashPhase.submitting);

    final ClashResult result;
    try {
      result = await ref
          .read(malClashRepositoryProvider)
          .submitGuess(round, guess);
    } catch (e) {
      // A failed request never costs the streak.
      if (run != _run) return;
      _setPhase(ClashPhase.guessing, error: apiErrorMessage(e));
      return;
    }
    if (run != _run) return;

    final streak = state.streak + (result.correct ? 1 : 0);
    state = state.copyWith(
      phase: ClashPhase.revealed,
      result: result,
      streak: streak,
    );
    // Saved as it grows so leaving mid-run keeps the best.
    unawaited(
      ref
          .read(arcadeStateControllerProvider.notifier)
          .submitMalClashScore(streak),
    );

    _advance = Timer(revealHold, () {
      if (result.correct) {
        _nextRound();
      } else {
        _setPhase(ClashPhase.over);
      }
    });
  }
}

final malClashControllerProvider =
    NotifierProvider.autoDispose<MalClashController, ClashRunState>(
      MalClashController.new,
    );
