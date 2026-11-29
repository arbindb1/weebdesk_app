import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/date_key.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../data/anigrid_mock_deck.dart';
import '../data/anigrid_repository.dart';
import '../domain/anigrid_board.dart';
import '../domain/anigrid_puzzle.dart';
import '../domain/grid_anime.dart';

enum GridOutcome { correct, wrong, completed, duplicate, failed, ignored }

const String kGridClockError = 'Check your device date and time.';

@immutable
class AniGridSession {
  const AniGridSession({
    required this.dateKey,
    required this.puzzle,
    required this.board,
    this.busyCell,
    this.error,
  });

  /// Today's grid was finished in an earlier app run; its board is gone.
  AniGridSession.doneToday(this.dateKey)
    : puzzle = null,
      board = AniGridBoard(),
      busyCell = null,
      error = null;

  final String dateKey;
  final AniGridPuzzle? puzzle;
  final AniGridBoard board;

  /// Index of the cell whose guess is in flight.
  final int? busyCell;

  /// Last guess that could not be sent or was refused. Nothing was consumed.
  final String? error;

  bool get isDoneEarlier => puzzle == null;

  AniGridSession copyWith({
    AniGridBoard? board,
    int? busyCell,
    String? error,
  }) => AniGridSession(
    dateKey: dateKey,
    puzzle: puzzle,
    board: board ?? this.board,
    busyCell: busyCell,
    error: error,
  );
}

/// Loads today's grid and judges picks. Kept alive so a finished board
/// survives leaving the screen; daily completion, streak, and best Rarity
/// Score are saved through [arcadeStateControllerProvider].
class AniGridController extends AsyncNotifier<AniGridSession> {
  String get _today => dateKeyOf(ref.read(clockProvider)());

  @override
  Future<AniGridSession> build() async {
    final arcade = ref.read(arcadeStateControllerProvider.notifier);
    await arcade.checkDay();
    final today = _today;
    final progress = ref
        .read(arcadeStateControllerProvider)
        .bonus(ArcadeMode.aniGrid.name);
    if (progress.lastCompletedDateKey == today) {
      return AniGridSession.doneToday(today);
    }

    AniGridPuzzle puzzle;
    try {
      puzzle = await ref.read(aniGridRepositoryProvider).fetchToday();
    } catch (_) {
      puzzle = AniGridMockDeck.puzzleFor(today);
    }
    return AniGridSession(
      dateKey: today,
      puzzle: puzzle,
      board: AniGridBoard(maxGuesses: puzzle.maxGuesses),
    );
  }

  /// Reloads when the local day moved on (call on open and on resume).
  void checkDay() {
    final session = state.valueOrNull;
    if (session != null && session.dateKey.compareTo(_today) < 0) {
      ref.invalidateSelf();
    }
  }

  /// Sends one pick. A wrong pick still uses a guess; a failed request does
  /// not.
  Future<GridOutcome> place(int row, int col, GridAnime anime) async {
    final session = state.valueOrNull;
    final puzzle = session?.puzzle;
    if (session == null || puzzle == null || session.busyCell != null) {
      return GridOutcome.ignored;
    }
    final board = session.board;
    final index = AniGridBoard.indexOf(row, col);
    if (board.isFinished || board.cells[index] != null) {
      return GridOutcome.ignored;
    }
    if (board.isPlaced(anime.id)) {
      _set(session.copyWith(error: '${anime.title} is already on the board.'));
      return GridOutcome.duplicate;
    }
    // Claimed before any await so a double tap cannot spend two guesses.
    _set(session.copyWith(busyCell: index));

    await ref.read(arcadeStateControllerProvider.notifier).checkDay();
    final today = _today;
    if (today != session.dateKey) {
      if (today.compareTo(session.dateKey) < 0) {
        _set(session.copyWith(error: kGridClockError));
      } else {
        ref.invalidateSelf();
      }
      return GridOutcome.ignored;
    }

    final GridGuessResult result;
    try {
      result = await ref
          .read(aniGridRepositoryProvider)
          .submitGuess(puzzle: puzzle, row: row, col: col, anime: anime);
    } catch (e) {
      _set(session.copyWith(error: apiErrorMessage(e)));
      return GridOutcome.failed;
    }

    final next = result.correct
        ? board.placed(
            row,
            col,
            GridPlacement(
              anime: anime.withImage(result.anime?.imageUrl),
              rarityPercent: result.rarityPercent,
            ),
          )
        : board.missed();
    _set(session.copyWith(board: next));

    if (next.isFinished) {
      await ref
          .read(arcadeStateControllerProvider.notifier)
          .recordBonusRun(
            ArcadeMode.aniGrid.name,
            score: next.rarityScoreRounded,
          );
      return GridOutcome.completed;
    }
    return result.correct ? GridOutcome.correct : GridOutcome.wrong;
  }

  void clearError() {
    final session = state.valueOrNull;
    if (session?.error != null) _set(session!.copyWith());
  }

  void _set(AniGridSession session) => state = AsyncData(session);
}

final aniGridControllerProvider =
    AsyncNotifierProvider<AniGridController, AniGridSession>(
      AniGridController.new,
    );
