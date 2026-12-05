import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/date_key.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../data/character_wordle_mock_deck.dart';
import '../data/character_wordle_repository.dart';
import '../domain/attribute_hint.dart';
import '../domain/wordle_character.dart';
import '../domain/wordle_puzzle.dart';

enum WordleOutcome { warmer, cold, won, lost, duplicate, failed, ignored }

const String kWordleClockError = 'Check your device date and time.';

String get _modeId => ArcadeMode.characterWordle.name;

@immutable
class WordleSession {
  const WordleSession({
    required this.dateKey,
    required this.puzzle,
    required this.board,
    this.answer,
    this.busy = false,
    this.error,
  });

  /// Today's round was finished in an earlier app run; its board is gone.
  const WordleSession.doneToday(this.dateKey)
    : puzzle = null,
      board = const WordleBoard(),
      answer = null,
      busy = false,
      error = null;

  final String dateKey;
  final WordlePuzzle? puzzle;
  final WordleBoard board;

  /// Revealed only once the round is over.
  final WordleCharacter? answer;

  /// A guess is in flight.
  final bool busy;

  /// Last guess that could not be sent or was refused. Nothing was consumed.
  final String? error;

  bool get isDoneEarlier => puzzle == null;

  WordleSession copyWith({
    WordleBoard? board,
    WordleCharacter? answer,
    bool busy = false,
    String? error,
  }) => WordleSession(
    dateKey: dateKey,
    puzzle: puzzle,
    board: board ?? this.board,
    answer: answer ?? this.answer,
    busy: busy,
    error: error,
  );
}

/// Loads today's mystery and judges guesses. Kept alive so a finished board
/// survives leaving the screen; daily completion, streak, and best score are
/// saved through [arcadeStateControllerProvider].
class CharacterWordleController extends AsyncNotifier<WordleSession> {
  String get _today => dateKeyOf(ref.read(clockProvider)());

  @override
  Future<WordleSession> build() async {
    final arcade = ref.read(arcadeStateControllerProvider.notifier);
    await arcade.checkDay();
    final today = _today;
    if (ref
            .read(arcadeStateControllerProvider)
            .bonus(_modeId)
            .lastCompletedDateKey ==
        today) {
      return WordleSession.doneToday(today);
    }

    WordlePuzzle puzzle;
    try {
      puzzle = await ref.read(characterWordleRepositoryProvider).fetchToday();
    } catch (_) {
      puzzle = CharacterWordleMockDeck.puzzleFor(today);
    }
    return WordleSession(
      dateKey: today,
      puzzle: puzzle,
      board: WordleBoard(maxGuesses: puzzle.maxGuesses),
    );
  }

  /// Reloads when the local day moved on (call on open and on resume).
  void checkDay() {
    final session = state.valueOrNull;
    if (session != null && session.dateKey.compareTo(_today) < 0) {
      ref.invalidateSelf();
    }
  }

  /// Sends one guess. A failed request or a repeat does not use a guess.
  Future<WordleOutcome> guess(WordleSuggestion pick) async {
    final session = state.valueOrNull;
    final puzzle = session?.puzzle;
    if (session == null ||
        puzzle == null ||
        session.busy ||
        session.board.isFinished) {
      return WordleOutcome.ignored;
    }
    if (session.board.hasGuessed(pick.id)) {
      _set(session.copyWith(error: 'You already guessed ${pick.name}.'));
      return WordleOutcome.duplicate;
    }
    // Claimed before any await so a double tap cannot spend two guesses.
    _set(session.copyWith(busy: true));

    await ref.read(arcadeStateControllerProvider.notifier).checkDay();
    final today = _today;
    if (today != session.dateKey) {
      if (today.compareTo(session.dateKey) < 0) {
        _set(session.copyWith(error: kWordleClockError));
      } else {
        ref.invalidateSelf();
      }
      return WordleOutcome.ignored;
    }

    final WordleGuessResult result;
    try {
      result = await ref
          .read(characterWordleRepositoryProvider)
          .submitGuess(puzzle: puzzle, guess: pick);
    } catch (e) {
      _set(session.copyWith(error: apiErrorMessage(e)));
      return WordleOutcome.failed;
    }

    final board = session.board.withGuess(result);
    _set(
      session.copyWith(
        board: board,
        answer: board.isFinished ? result.answer : null,
      ),
    );

    if (board.isFinished) {
      await ref
          .read(arcadeStateControllerProvider.notifier)
          .recordBonusRun(_modeId, score: board.score, won: board.won);
      return board.won ? WordleOutcome.won : WordleOutcome.lost;
    }
    final warm = board.rows.last.hints.any((h) => h.match != HintMatch.miss);
    return warm ? WordleOutcome.warmer : WordleOutcome.cold;
  }

  void clearError() {
    final session = state.valueOrNull;
    if (session?.error != null) _set(session!.copyWith());
  }

  void _set(WordleSession session) => state = AsyncData(session);
}

final characterWordleControllerProvider =
    AsyncNotifierProvider<CharacterWordleController, WordleSession>(
      CharacterWordleController.new,
    );
