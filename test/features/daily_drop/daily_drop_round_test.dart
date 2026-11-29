import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/core/storage/arcade_state/arcade_state.dart';
import 'package:weebdesk_app/features/daily_drop/domain/daily_drop_puzzle.dart';
import 'package:weebdesk_app/features/daily_drop/domain/daily_drop_result.dart';
import 'package:weebdesk_app/features/daily_drop/domain/daily_drop_round.dart';

import 'daily_drop_fakes.dart';

DailyDropRound round(
  List<String> guesses, {
  DailyDropStatus status = DailyDropStatus.playing,
}) => DailyDropRound(
  puzzle: testPuzzle(),
  progress: DailyDropState(dateKey: '2026-11-29', guesses: guesses, status: status),
);

void main() {
  test('parses clips sorted by length and falls back imageless clues', () {
    final p = testPuzzle();
    expect(p.clips.map((c) => c.label), ['1s', '2s', '4s']);
    expect(p.clues[1].type, ClueType.metadata);
  });

  test('each wrong guess unlocks the next clip, then the next clue', () {
    expect(round([]).unlockedClipIndex, 0);
    expect(round(['a']).unlockedClipIndex, 1);
    expect(round(['a', '']).unlockedClipIndex, 2);
    expect(round(['a', '']).revealedClueCount, 0);
    expect(round(['a', '', 'b']).revealedClueCount, 1);
    expect(round(['a', '', 'b', 'c', 'd']).revealedClueCount, 3);
    expect(round([]).nextUnlock, '2s clip');
    expect(round(['a', '']).nextUnlock, 'Studio');
  });

  test('finished round reveals everything', () {
    final r = round(['x'], status: DailyDropStatus.won);
    expect(r.unlockedClipIndex, 2);
    expect(r.revealedClueCount, 3);
  });

  test('emoji grid marks wrong, skipped, correct and unused', () {
    final r = round(['a', '', 'FMA'], status: DailyDropStatus.won);
    expect(r.emojiGrid, '🟥⬜🟩⬛⬛⬛');
    expect(DailyDropResult.fromRound(r).score, '3/6');
  });

  test('a loss scores X', () {
    final r = round(List.filled(6, 'nope'), status: DailyDropStatus.lost);
    expect(r.emojiGrid, '🟥🟥🟥🟥🟥🟥');
    expect(DailyDropResult.fromRound(r).score, 'X/6');
  });
}
