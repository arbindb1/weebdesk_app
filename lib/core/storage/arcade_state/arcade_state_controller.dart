import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'arcade_state.dart';
import 'arcade_state_repository.dart';
import 'date_key.dart';

/// App-wide arcade progress. Every action re-checks the local day first.
class ArcadeStateController extends Notifier<ArcadeState> {
  @override
  ArcadeState build() => ref.watch(arcadeStateRepositoryProvider).load();

  DateTime get _now => ref.read(clockProvider)();

  Future<void> _commit(
    ArcadeState Function(ArcadeState state, DateTime now) change, {
    bool dailyOnly = false,
  }) async {
    final now = _now;
    final rolled = state.rolledOver(now);
    final blocked = dailyOnly && rolled.isClockRolledBack(now);
    final next = (blocked ? rolled : change(rolled, now)).withPassportEvaluated(
      now,
    );
    if (identical(next, state)) return;
    state = next;
    await ref.read(arcadeStateRepositoryProvider).save(next);
  }

  /// Call on launch and on app resume.
  Future<void> checkDay() => _commit((s, _) => s);

  Future<void> openDailyPuzzle(String puzzleId) =>
      _commit((s, _) => s.withDailyPuzzle(puzzleId), dailyOnly: true);

  Future<void> recordDailyGuess(String guess) =>
      _commit((s, _) => s.withDailyGuess(guess), dailyOnly: true);

  Future<void> finishDailyDrop({required bool won}) => _commit(
    (s, now) => s.withDailyResult(won: won, now: now),
    dailyOnly: true,
  );

  Future<void> submitMalClashScore(int score) =>
      _commit((s, _) => s.withMalClashScore(score));

  Future<void> crownArenaChampion(String championId) =>
      _commit((s, now) => s.withArenaChampion(championId, now));

  /// Records a finished run of a post-v1 mode (see [ArcadeState.bonusModes]).
  Future<void> recordBonusRun(String modeId, {int? score, bool won = true}) =>
      _commit((s, now) => s.withBonusRun(modeId, now, score: score, won: won));

  Future<void> openPosterPuzzle({
    required String puzzleId,
    required int number,
    required String? imageUrl,
  }) => _commit(
    (s, now) => s.withPosterPuzzle(
      puzzleId: puzzleId,
      number: number,
      imageUrl: imageUrl,
      now: now,
    ),
  );

  /// Saves a Poster Snipe guess and, when it ends the round, the daily
  /// completion and streak in the same write.
  Future<void> recordPosterGuess({
    required String modeId,
    required String guess,
    required bool correct,
    required int maxAttempts,
    String? answerTitle,
  }) => _commit(
    (s, now) => s.withPosterGuess(
      modeId: modeId,
      guess: guess,
      correct: correct,
      maxAttempts: maxAttempts,
      answerTitle: answerTitle,
      now: now,
    ),
  );

  Future<void> openEmojiPuzzle({
    required String puzzleId,
    required int number,
    required List<String> emojis,
  }) => _commit(
    (s, now) => s.withEmojiPuzzle(
      puzzleId: puzzleId,
      number: number,
      emojis: emojis,
      now: now,
    ),
  );

  /// Saves an Emoji Plot guess and, when it ends the round, the daily
  /// completion and streak in the same write.
  Future<void> recordEmojiGuess({
    required String modeId,
    required String guess,
    required bool correct,
    required int maxAttempts,
    String? answerTitle,
    String? posterUrl,
  }) => _commit(
    (s, now) => s.withEmojiGuess(
      modeId: modeId,
      guess: guess,
      correct: correct,
      maxAttempts: maxAttempts,
      answerTitle: answerTitle,
      posterUrl: posterUrl,
      now: now,
    ),
  );

  Future<void> saveRedFlagResult(String archetypeId) =>
      _commit((s, now) => s.withRedFlagResult(archetypeId, now));
}

final arcadeStateControllerProvider =
    NotifierProvider<ArcadeStateController, ArcadeState>(
      ArcadeStateController.new,
    );
