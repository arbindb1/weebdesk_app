import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/date_key.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../data/emoji_plot_mock_deck.dart';
import '../data/emoji_plot_repository.dart';
import '../domain/emoji_puzzle.dart';

enum EmojiOutcome { correct, wrong, lost, failed, ignored }

const String kEmojiClockError = 'Check your device date and time.';

/// The stored round is dated after today.
class EmojiClockRollback implements Exception {
  const EmojiClockRollback();
}

String emojiErrorMessage(Object error) =>
    error is EmojiClockRollback ? kEmojiClockError : apiErrorMessage(error);

@immutable
class EmojiPlotSession {
  const EmojiPlotSession({this.submitting = false, this.error});

  final bool submitting;

  /// Last guess that could not be sent. The guess was not consumed.
  final String? error;
}

/// Opens today's puzzle and sends guesses. The puzzle, progress, and streak
/// live in [arcadeStateControllerProvider].
class EmojiPlotController extends AutoDisposeAsyncNotifier<EmojiPlotSession> {
  bool _alive = true;

  String get _today => dateKeyOf(ref.read(clockProvider)());

  @override
  Future<EmojiPlotSession> build() async {
    _alive = true;
    ref.onDispose(() => _alive = false);

    final arcade = ref.read(arcadeStateControllerProvider.notifier);
    await arcade.checkDay();
    final today = _today;
    final stored = ref.read(arcadeStateControllerProvider).emojiPlot;
    if ((stored.dateKey ?? '').compareTo(today) > 0) {
      throw const EmojiClockRollback();
    }

    // A round under way or finished resumes without the network. An untouched
    // one asks the server again.
    if (stored.dateKey == today &&
        (stored.isFinished || stored.guesses.isNotEmpty)) {
      return const EmojiPlotSession();
    }

    EmojiPuzzle puzzle;
    try {
      puzzle = await ref.read(emojiPlotRepositoryProvider).fetchToday();
    } catch (_) {
      puzzle = EmojiPlotMockDeck.puzzleFor(today);
    }
    await arcade.openEmojiPuzzle(
      puzzleId: puzzle.id,
      number: puzzle.number,
      emojis: puzzle.emojis,
    );
    return const EmojiPlotSession();
  }

  /// Reloads when the local day moved on.
  void checkDay() {
    final stored = ref.read(arcadeStateControllerProvider).emojiPlot;
    if (stored.dateKey != _today) ref.invalidateSelf();
  }

  Future<EmojiOutcome> guess(String text) async {
    final guess = text.trim();
    final session = state.valueOrNull;
    if (guess.isEmpty || session == null || session.submitting) {
      return EmojiOutcome.ignored;
    }
    // Claimed before any await so a double tap cannot spend two attempts.
    _set(const EmojiPlotSession(submitting: true));

    final arcade = ref.read(arcadeStateControllerProvider.notifier);
    await arcade.checkDay();
    final round = ref.read(arcadeStateControllerProvider).emojiPlot;
    final today = _today;
    if (round.dateKey != today) {
      if ((round.dateKey ?? '').compareTo(today) > 0) {
        _set(const EmojiPlotSession(error: kEmojiClockError));
      } else if (_alive) {
        ref.invalidateSelf();
      }
      return EmojiOutcome.ignored;
    }
    final puzzleId = round.puzzleId;
    if (round.isFinished || puzzleId == null) return EmojiOutcome.ignored;

    final attempt = round.guesses.length + 1;
    final EmojiGuessResult result;
    try {
      result = await ref
          .read(emojiPlotRepositoryProvider)
          .submitGuess(puzzleId: puzzleId, guess: guess, attempt: attempt);
    } catch (e) {
      _set(EmojiPlotSession(error: apiErrorMessage(e)));
      return EmojiOutcome.failed;
    }

    await arcade.recordEmojiGuess(
      modeId: ArcadeMode.emojiPlot.name,
      guess: guess,
      correct: result.correct,
      maxAttempts: kEmojiAttempts,
      answerTitle: result.answerTitle ?? (result.correct ? guess : null),
      posterUrl: result.posterUrl,
    );
    _set(const EmojiPlotSession());
    if (result.correct) return EmojiOutcome.correct;
    return attempt >= kEmojiAttempts ? EmojiOutcome.lost : EmojiOutcome.wrong;
  }

  void _set(EmojiPlotSession session) {
    if (_alive) state = AsyncData(session);
  }
}

final emojiPlotControllerProvider =
    AsyncNotifierProvider.autoDispose<EmojiPlotController, EmojiPlotSession>(
      EmojiPlotController.new,
    );
