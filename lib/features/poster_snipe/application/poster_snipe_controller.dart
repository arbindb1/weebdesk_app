import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/date_key.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../data/poster_snipe_mock_deck.dart';
import '../data/poster_snipe_repository.dart';
import '../domain/poster_puzzle.dart';

enum PosterOutcome { correct, wrong, lost, failed, ignored }

const String kPosterClockError = 'Check your device date and time.';

/// The stored round is dated after today.
class PosterClockRollback implements Exception {
  const PosterClockRollback();
}

String posterErrorMessage(Object error) =>
    error is PosterClockRollback ? kPosterClockError : apiErrorMessage(error);

@immutable
class PosterSnipeSession {
  const PosterSnipeSession({
    required this.puzzle,
    this.submitting = false,
    this.error,
  });

  final PosterPuzzle puzzle;
  final bool submitting;

  /// Last guess that could not be sent. The guess was not consumed.
  final String? error;
}

/// Loads today's poster and sends guesses. Progress and streaks live in
/// [arcadeStateControllerProvider].
class PosterSnipeController
    extends AutoDisposeAsyncNotifier<PosterSnipeSession> {
  bool _alive = true;

  String get _today => dateKeyOf(ref.read(clockProvider)());

  @override
  Future<PosterSnipeSession> build() async {
    _alive = true;
    ref.onDispose(() => _alive = false);

    final arcade = ref.read(arcadeStateControllerProvider.notifier);
    await arcade.checkDay();
    final today = _today;
    final stored = ref.read(arcadeStateControllerProvider).posterSnipe;
    final storedDate = stored.dateKey;
    if (storedDate != null && storedDate.compareTo(today) > 0) {
      throw const PosterClockRollback();
    }

    final storedId = storedDate == today ? stored.puzzleId : null;
    // Finished rounds, and offline rounds already under way, resume without
    // the network. An untouched offline poster retries the server.
    if (storedId != null &&
        (stored.isFinished ||
            (storedId.startsWith(kLocalPosterPrefix) &&
                stored.guesses.isNotEmpty))) {
      return PosterSnipeSession(
        puzzle:
            PosterSnipeMockDeck.byId(storedId) ??
            PosterPuzzle(
              id: storedId,
              number: stored.puzzleNumber,
              imageUrl: stored.imageUrl,
            ),
      );
    }

    PosterPuzzle puzzle;
    try {
      puzzle = await ref.read(posterSnipeRepositoryProvider).fetchToday();
    } catch (_) {
      // Never swap posters under a server round already in progress.
      if (storedId != null && stored.guesses.isNotEmpty) rethrow;
      puzzle = PosterSnipeMockDeck.puzzleFor(today);
    }
    await arcade.openPosterPuzzle(
      puzzleId: puzzle.id,
      number: puzzle.number,
      imageUrl: puzzle.imageUrl,
    );
    return PosterSnipeSession(puzzle: puzzle);
  }

  /// Reloads when the local day moved on.
  void checkDay() {
    final stored = ref.read(arcadeStateControllerProvider).posterSnipe;
    if (stored.dateKey != _today) ref.invalidateSelf();
  }

  Future<PosterOutcome> guess(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return Future.value(PosterOutcome.ignored);
    return _submit(trimmed);
  }

  Future<PosterOutcome> skip() => _submit(kPosterSkip);

  Future<PosterOutcome> _submit(String guess) async {
    final session = state.valueOrNull;
    if (session == null || session.submitting) return PosterOutcome.ignored;
    final puzzle = session.puzzle;
    // Claimed before any await so a double tap cannot spend two attempts.
    _set(PosterSnipeSession(puzzle: puzzle, submitting: true));

    final arcade = ref.read(arcadeStateControllerProvider.notifier);
    await arcade.checkDay();
    final round = ref.read(arcadeStateControllerProvider).posterSnipe;
    final today = _today;
    if (round.dateKey != today) {
      if ((round.dateKey ?? '').compareTo(today) > 0) {
        _set(PosterSnipeSession(puzzle: puzzle, error: kPosterClockError));
      } else if (_alive) {
        ref.invalidateSelf();
      }
      return PosterOutcome.ignored;
    }
    if (round.isFinished) return PosterOutcome.ignored;

    final attempt = round.guesses.length + 1;
    final PosterGuessResult result;
    try {
      result = await ref
          .read(posterSnipeRepositoryProvider)
          .submitGuess(puzzle: puzzle, guess: guess, attempt: attempt);
    } catch (e) {
      _set(PosterSnipeSession(puzzle: puzzle, error: apiErrorMessage(e)));
      return PosterOutcome.failed;
    }

    await arcade.recordPosterGuess(
      modeId: ArcadeMode.posterSnipe.name,
      guess: guess,
      correct: result.correct,
      maxAttempts: kPosterAttempts,
      answerTitle: result.answerTitle ?? (result.correct ? guess : null),
    );
    final hints = overlayPosterHints(result.unlockedHints, puzzle.hints);
    _set(PosterSnipeSession(puzzle: puzzle.withHints(hints)));
    if (result.correct) return PosterOutcome.correct;
    return attempt >= kPosterAttempts
        ? PosterOutcome.lost
        : PosterOutcome.wrong;
  }

  void _set(PosterSnipeSession session) {
    if (_alive) state = AsyncData(session);
  }
}

final posterSnipeControllerProvider =
    AsyncNotifierProvider.autoDispose<
      PosterSnipeController,
      PosterSnipeSession
    >(PosterSnipeController.new);
