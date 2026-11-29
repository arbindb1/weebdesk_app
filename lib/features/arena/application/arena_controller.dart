import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../data/arena_repository.dart';
import '../domain/arena_match.dart';
import 'arena_run_state.dart';

/// One knockout run, from the opening bracket to the champion.
class ArenaController extends AutoDisposeNotifier<ArenaRunState> {
  /// How long a decided matchup stays up before the next one.
  static const Duration advanceHold = Duration(milliseconds: 700);

  Timer? _advance;

  /// Bumped on restart and dispose so late responses are dropped.
  int _run = 0;

  @override
  ArenaRunState build() {
    ref.onDispose(() {
      _run++;
      _advance?.cancel();
    });
    Future.microtask(restart);
    return const ArenaRunState();
  }

  ArenaRepository get _repository => ref.read(arenaRepositoryProvider);

  Future<void> restart() async {
    final run = ++_run;
    _advance?.cancel();
    state = const ArenaRunState();
    try {
      final matches = await _repository.fetchBracket();
      if (run != _run) return;
      // A knockout needs 1, 2, 4... matchups or someone is left unpaired.
      final count = matches.length;
      if (count == 0 || count & (count - 1) != 0) {
        _fail('Not enough anime for a bracket yet.');
        return;
      }
      state = ArenaRunState(phase: ArenaPhase.picking, rounds: [matches]);
    } catch (e) {
      if (run == _run) _fail(apiErrorMessage(e));
    }
  }

  /// Retries whichever request failed, keeping the picks made so far.
  Future<void> retry() => state.rounds.isEmpty ? restart() : _nextRound();

  Future<void> pick(int contenderId) async {
    final match = state.match;
    if (state.phase != ArenaPhase.picking || match == null) return;
    final run = _run;
    state = state.copyWith(phase: ArenaPhase.voting, pickedId: contenderId);

    final int crowdId;
    try {
      crowdId = await _repository.vote(match, contenderId);
    } catch (e) {
      if (run != _run) return;
      state = state.copyWith(
        phase: ArenaPhase.picking,
        error: apiErrorMessage(e),
      );
      return;
    }
    if (run != _run) return;

    final current = [...state.rounds.last];
    current[state.matchIndex] = match.decided(
      winnerId: contenderId,
      crowdWinnerId: crowdId,
    );
    state = state.copyWith(
      phase: ArenaPhase.advancing,
      rounds: [...state.rounds.take(state.rounds.length - 1), current],
    );

    _advance = Timer(advanceHold, () {
      if (state.matchIndex + 1 < state.rounds.last.length) {
        state = state.copyWith(
          phase: ArenaPhase.picking,
          matchIndex: state.matchIndex + 1,
        );
      } else {
        _nextRound();
      }
    });
  }

  Future<void> _nextRound() async {
    final run = _run;
    final List<ArenaMatch> finished = state.rounds.last;
    state = state.copyWith(phase: ArenaPhase.loading);
    try {
      final next = await _repository.nextRound([
        for (final m in finished) m.winnerId!,
      ]);
      if (run != _run) return;
      final champion = next.champion;
      if (champion != null) {
        state = state.copyWith(phase: ArenaPhase.champion, champion: champion);
        // The title is the stored id so the passport can print a name.
        unawaited(
          ref
              .read(arcadeStateControllerProvider.notifier)
              .crownArenaChampion(champion.title),
        );
      } else if (next.matches.length * 2 != finished.length) {
        _fail('The next round came back incomplete.');
      } else {
        state = state.copyWith(
          phase: ArenaPhase.picking,
          rounds: [...state.rounds, next.matches],
          matchIndex: 0,
        );
      }
    } catch (e) {
      if (run == _run) _fail(apiErrorMessage(e));
    }
  }

  void _fail(String message) {
    state = state.copyWith(phase: ArenaPhase.loadFailed, error: message);
  }
}

final arenaControllerProvider =
    NotifierProvider.autoDispose<ArenaController, ArenaRunState>(
      ArenaController.new,
    );
