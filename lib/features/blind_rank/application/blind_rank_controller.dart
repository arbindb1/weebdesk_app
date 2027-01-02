import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/arcade_state_repository.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../../progression/application/progression_controller.dart';
import '../data/blind_rank_repository.dart';
import '../domain/blind_rank_item.dart';
import '../domain/blind_rank_round.dart';

enum BlindRankPhase { loading, playing, done }

@immutable
class BlindRankState {
  const BlindRankState({
    this.kind = BlindRankKind.anime,
    this.phase = BlindRankPhase.loading,
    this.round,
    this.isOffline = false,
  });

  final BlindRankKind kind;
  final BlindRankPhase phase;
  final BlindRankRound? round;
  final bool isOffline;
}

/// One Blind Rank 5 run. Switching kind or replaying deals a fresh deck.
class BlindRankController extends AutoDisposeNotifier<BlindRankState> {
  /// Bumped on restart and dispose so late decks are dropped.
  int _run = 0;

  @override
  BlindRankState build() {
    ref.onDispose(() => _run++);
    Future.microtask(() => _start(BlindRankKind.anime));
    return const BlindRankState();
  }

  void selectKind(BlindRankKind kind) {
    if (kind != state.kind) _start(kind);
  }

  void replay() => _start(state.kind);

  /// Slot #1 locked on one of the first two cards: a bold early call.
  bool _boldTop = false;

  Future<void> _start(BlindRankKind kind) async {
    final run = ++_run;
    _boldTop = false;
    state = BlindRankState(kind: kind);
    final deck = await ref.read(blindRankRepositoryProvider).fetchDeck(kind);
    if (run != _run) return;
    state = BlindRankState(
      kind: kind,
      phase: BlindRankPhase.playing,
      round: BlindRankRound.deal(deck.items),
      isOffline: deck.isOffline,
    );
  }

  /// Locks the current item into [slot] (0 = #1). False if not allowed.
  bool lockIn(int slot) {
    final round = state.round;
    if (state.phase != BlindRankPhase.playing || round == null) return false;
    final next = round.lockIn(slot);
    if (next == null) return false;
    if (slot == 0 && round.dealt <= 1) _boldTop = true;
    state = BlindRankState(
      kind: state.kind,
      phase: next.isComplete ? BlindRankPhase.done : BlindRankPhase.playing,
      round: next,
      isOffline: state.isOffline,
    );
    if (next.isComplete) {
      unawaited(
        ref
            .read(arcadeStateControllerProvider.notifier)
            .recordBonusRun(ArcadeMode.blindRank.name),
      );
      unawaited(
        ref
            .read(arcadeStateRepositoryProvider)
            .recordBlindRankRun(boldTopLock: _boldTop),
      );
      unawaited(
        ref
            .read(progressionControllerProvider.notifier)
            .recordMatch(source: 'blind_rank', won: true),
      );
    }
    return true;
  }
}

final blindRankControllerProvider =
    NotifierProvider.autoDispose<BlindRankController, BlindRankState>(
      BlindRankController.new,
    );
