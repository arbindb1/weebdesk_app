import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/date_key.dart';
import '../data/daily_drop_repository.dart';
import '../domain/daily_drop_puzzle.dart';
import '../domain/daily_drop_round.dart';

enum GuessOutcome { correct, wrong, lost, failed, ignored }

@immutable
class DailyDropSession {
  const DailyDropSession({
    required this.puzzle,
    this.answer,
    this.submitting = false,
    this.error,
  });

  final DailyDropPuzzle puzzle;
  final DropAnswer? answer;
  final bool submitting;

  /// Last guess that could not be sent. The guess was not consumed.
  final String? error;

  DailyDropSession copyWith({
    DropAnswer? answer,
    bool? submitting,
    String? Function()? error,
  }) => DailyDropSession(
    puzzle: puzzle,
    answer: answer ?? this.answer,
    submitting: submitting ?? this.submitting,
    error: error == null ? this.error : error(),
  );
}

/// Loads today's puzzle and sends guesses. Progress and streaks live in
/// [arcadeStateControllerProvider]; this only holds network-side state.
class DailyDropController extends AutoDisposeAsyncNotifier<DailyDropSession> {
  bool _alive = true;

  @override
  Future<DailyDropSession> build() async {
    _alive = true;
    ref.onDispose(() => _alive = false);

    final arcade = ref.read(arcadeStateControllerProvider.notifier);
    await arcade.checkDay();
    final puzzle = await ref.read(dailyDropRepositoryProvider).fetchToday();
    await arcade.openDailyPuzzle(puzzle.id);
    return DailyDropSession(puzzle: puzzle, answer: puzzle.answer);
  }

  Future<GuessOutcome> guess(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return Future.value(GuessOutcome.ignored);
    return _submit(trimmed);
  }

  Future<GuessOutcome> skip() => _submit(kSkipGuess);

  Future<GuessOutcome> _submit(String guess) async {
    final session = state.valueOrNull;
    if (session == null || session.submitting) return GuessOutcome.ignored;

    // Re-check the local day before every guess.
    final arcade = ref.read(arcadeStateControllerProvider.notifier);
    await arcade.checkDay();
    final snapshot = ref.read(arcadeStateControllerProvider);
    final progress = snapshot.dailyDrop;

    if (snapshot.isClockRolledBack(ref.read(clockProvider)())) {
      _set(session.copyWith(error: () => 'Check your device date and time.'));
      return GuessOutcome.ignored;
    }
    if (progress.puzzleId != session.puzzle.id) {
      // Midnight passed: today's puzzle is a different one.
      ref.invalidateSelf();
      return GuessOutcome.ignored;
    }
    if (progress.isFinished) return GuessOutcome.ignored;

    _set(session.copyWith(submitting: true, error: () => null));
    final attempt = progress.guesses.length + 1;
    final GuessResult result;
    try {
      result = await ref
          .read(dailyDropRepositoryProvider)
          .submitGuess(
            puzzleId: session.puzzle.id,
            guess: guess,
            attempt: attempt,
          );
    } catch (e) {
      _set(
        session.copyWith(submitting: false, error: () => apiErrorMessage(e)),
      );
      return GuessOutcome.failed;
    }

    await arcade.recordDailyGuess(guess);
    final outcome = result.correct
        ? GuessOutcome.correct
        : attempt >= session.puzzle.maxGuesses
        ? GuessOutcome.lost
        : GuessOutcome.wrong;
    if (outcome != GuessOutcome.wrong) {
      await arcade.finishDailyDrop(won: outcome == GuessOutcome.correct);
    }
    _set(session.copyWith(submitting: false, answer: result.answer));
    return outcome;
  }

  void _set(DailyDropSession session) {
    if (_alive) state = AsyncData(session);
  }
}

final dailyDropControllerProvider =
    AsyncNotifierProvider.autoDispose<DailyDropController, DailyDropSession>(
      DailyDropController.new,
    );
