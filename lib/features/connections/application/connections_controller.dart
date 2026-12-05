import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/date_key.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../data/connections_mock_deck.dart';
import '../data/connections_repository.dart';
import '../domain/connections_board.dart';
import '../domain/connections_puzzle.dart';

enum ConnectionsOutcome {
  correct,
  won,
  oneAway,
  wrong,
  lost,
  repeat,
  failed,
  ignored,
}

const String kConnectionsClockError = 'Check your device date and time.';

String get _modeId => ArcadeMode.connections.name;

/// Shuffle source; overridable so tests can pin the order.
final connectionsRandomProvider = Provider<Random>((ref) => Random());

@immutable
class ConnectionsSession {
  const ConnectionsSession({
    required this.dateKey,
    required this.puzzle,
    required this.board,
    this.selected = const [],
    this.solution,
    this.busy = false,
    this.error,
  });

  /// Today's round was finished in an earlier app run; its board is gone.
  const ConnectionsSession.doneToday(this.dateKey)
    : puzzle = null,
      board = const ConnectionsBoard(order: []),
      selected = const [],
      solution = null,
      busy = false,
      error = null;

  final String dateKey;
  final ConnectionsPuzzle? puzzle;
  final ConnectionsBoard board;

  /// Selected tile ids, in tap order. At most [kGroupSize].
  final List<String> selected;

  /// Every group; revealed once the round is over.
  final List<ConnectionsGroup>? solution;

  /// A guess is in flight.
  final bool busy;

  /// Last guess that could not be sent. Nothing was consumed.
  final String? error;

  bool get isDoneEarlier => puzzle == null;
  bool get canSubmit =>
      !busy && !board.isFinished && selected.length == kGroupSize;

  /// Groups not found by the player, from the revealed solution.
  List<ConnectionsGroup> get missedGroups => [
    for (final g in solution ?? const <ConnectionsGroup>[])
      if (!board.solved.any((s) => s.category == g.category)) g,
  ];

  ConnectionsSession copyWith({
    ConnectionsBoard? board,
    List<String>? selected,
    List<ConnectionsGroup>? solution,
    bool busy = false,
    String? error,
  }) => ConnectionsSession(
    dateKey: dateKey,
    puzzle: puzzle,
    board: board ?? this.board,
    selected: selected ?? this.selected,
    solution: solution ?? this.solution,
    busy: busy,
    error: error,
  );
}

/// Loads today's 16 tiles and judges guesses. Kept alive so a finished
/// board survives leaving the screen; daily completion, streak, and best
/// score are saved through [arcadeStateControllerProvider].
class ConnectionsController extends AsyncNotifier<ConnectionsSession> {
  String get _today => dateKeyOf(ref.read(clockProvider)());

  @override
  Future<ConnectionsSession> build() async {
    final arcade = ref.read(arcadeStateControllerProvider.notifier);
    await arcade.checkDay();
    final today = _today;
    final progress = ref.read(arcadeStateControllerProvider).bonus(_modeId);
    if (progress.lastCompletedDateKey == today) {
      return ConnectionsSession.doneToday(today);
    }

    ConnectionsPuzzle puzzle;
    try {
      puzzle = await ref.read(connectionsRepositoryProvider).fetchToday();
    } catch (_) {
      puzzle = ConnectionsMockDeck.puzzleFor(today);
    }
    return ConnectionsSession(
      dateKey: today,
      puzzle: puzzle,
      board: ConnectionsBoard.start(puzzle),
    );
  }

  /// Reloads when the local day moved on (call on open and on resume).
  void checkDay() {
    final session = state.valueOrNull;
    if (session != null && session.dateKey.compareTo(_today) < 0) {
      ref.invalidateSelf();
    }
  }

  ConnectionsSession? get _playable {
    final s = state.valueOrNull;
    return s == null || s.puzzle == null || s.busy || s.board.isFinished
        ? null
        : s;
  }

  /// Selects or deselects one tile. A fifth selection is ignored.
  void toggle(String id) {
    final s = _playable;
    if (s == null || !s.board.order.contains(id)) return;
    if (s.selected.contains(id)) {
      _set(
        s.copyWith(
          selected: List.unmodifiable(s.selected.where((x) => x != id)),
        ),
      );
    } else if (s.selected.length < kGroupSize) {
      _set(s.copyWith(selected: List.unmodifiable([...s.selected, id])));
    }
  }

  void deselectAll() {
    final s = _playable;
    if (s != null && s.selected.isNotEmpty) {
      _set(s.copyWith(selected: const []));
    }
  }

  void shuffle() {
    final s = _playable;
    if (s == null) return;
    _set(
      s.copyWith(
        board: s.board.shuffled(ref.read(connectionsRandomProvider)),
        error: s.error,
      ),
    );
  }

  /// Sends the four selected tiles. A failed request or a repeat costs
  /// nothing; a wrong guess costs one mistake and keeps the selection.
  Future<ConnectionsOutcome> submit() async {
    final session = _playable;
    final puzzle = session?.puzzle;
    if (session == null || puzzle == null || !session.canSubmit) {
      return ConnectionsOutcome.ignored;
    }
    final guess = session.selected;
    final ids = guess.toSet();
    if (session.board.tried(ids)) {
      _set(session.copyWith(error: 'Already guessed!'));
      return ConnectionsOutcome.repeat;
    }
    // Claimed before any await so a double tap cannot spend two guesses.
    _set(session.copyWith(busy: true));

    await ref.read(arcadeStateControllerProvider.notifier).checkDay();
    final today = _today;
    if (today != session.dateKey) {
      if (today.compareTo(session.dateKey) < 0) {
        _set(session.copyWith(error: kConnectionsClockError));
      } else {
        ref.invalidateSelf();
      }
      return ConnectionsOutcome.ignored;
    }

    final ConnectionsGuessResult result;
    try {
      result = await ref
          .read(connectionsRepositoryProvider)
          .submitGuess(puzzle: puzzle, tileIds: ids);
    } catch (e) {
      _set(session.copyWith(error: apiErrorMessage(e)));
      return ConnectionsOutcome.failed;
    }

    final group = result.group;
    final board = result.correct && group != null
        ? session.board.withSolved(group, guess)
        : session.board.withMistake(guess);
    _set(
      session.copyWith(
        board: board,
        selected: result.correct ? const [] : guess,
        solution: board.isFinished ? result.solution : null,
      ),
    );

    if (board.isFinished) {
      await ref
          .read(arcadeStateControllerProvider.notifier)
          .recordBonusRun(_modeId, score: board.score, won: board.won);
      return board.won ? ConnectionsOutcome.won : ConnectionsOutcome.lost;
    }
    if (result.correct) return ConnectionsOutcome.correct;
    return result.oneAway
        ? ConnectionsOutcome.oneAway
        : ConnectionsOutcome.wrong;
  }

  void clearError() {
    final s = state.valueOrNull;
    if (s?.error != null) _set(s!.copyWith(busy: s.busy));
  }

  void _set(ConnectionsSession session) => state = AsyncData(session);
}

final connectionsControllerProvider =
    AsyncNotifierProvider<ConnectionsController, ConnectionsSession>(
      ConnectionsController.new,
    );
