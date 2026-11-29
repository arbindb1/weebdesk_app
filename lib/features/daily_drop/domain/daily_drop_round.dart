import 'package:flutter/foundation.dart';

import '../../../core/storage/arcade_state/arcade_state.dart';
import 'daily_drop_puzzle.dart';

/// A guess stored as an empty string is a skip.
const String kSkipGuess = '';

enum GuessMark {
  correct('🟩'),
  wrong('🟥'),
  skipped('⬜'),
  unused('⬛');

  const GuessMark(this.emoji);

  final String emoji;
}

/// Pure view of today's progress: what is unlocked and how each guess went.
@immutable
class DailyDropRound {
  const DailyDropRound({required this.puzzle, required this.progress});

  final DailyDropPuzzle puzzle;
  final DailyDropState progress;

  List<String> get guesses => progress.guesses;
  bool get isFinished => progress.isFinished;
  bool get won => progress.status == DailyDropStatus.won;

  int get wrongCount => won ? guesses.length - 1 : guesses.length;
  int get attemptsLeft => (puzzle.maxGuesses - guesses.length).clamp(0, 99);

  /// Next guess is the last one.
  bool get isFinalAttempt => attemptsLeft == 1;

  /// Each wrong guess unlocks the next clip, then the next clue.
  int get _revealLevel => isFinished ? 1 << 20 : wrongCount;

  bool get hasClips => puzzle.clips.isNotEmpty;

  /// 0 when the puzzle has no clips; callers check [hasClips].
  int get unlockedClipIndex =>
      hasClips ? _revealLevel.clamp(0, puzzle.clips.length - 1) : 0;

  int get revealedClueCount =>
      (_revealLevel - (puzzle.clips.length - 1)).clamp(0, puzzle.clues.length);

  List<DropClue> get revealedClues =>
      puzzle.clues.take(revealedClueCount).toList();

  /// What the next wrong guess unlocks, for the "next up" hint.
  String? get nextUnlock {
    if (isFinished || isFinalAttempt) return null;
    final nextClip = unlockedClipIndex + 1;
    if (nextClip < puzzle.clips.length) {
      return '${puzzle.clips[nextClip].label} clip';
    }
    if (revealedClueCount < puzzle.clues.length) {
      return puzzle.clues[revealedClueCount].label;
    }
    return null;
  }

  List<GuessMark> get marks => [
    for (final (i, guess) in guesses.indexed)
      if (won && i == guesses.length - 1)
        GuessMark.correct
      else if (guess == kSkipGuess)
        GuessMark.skipped
      else
        GuessMark.wrong,
    for (var i = guesses.length; i < puzzle.maxGuesses; i++) GuessMark.unused,
  ];

  String get emojiGrid => marks.map((m) => m.emoji).join();
}
