import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/seen_questions_store.dart';
import '../data/weeb_feud_repository.dart';
import '../domain/weeb_feud_settings.dart';
import 'weeb_feud_state.dart';

class WeebFeudController extends AutoDisposeNotifier<WeebFeudState> {
  bool _disposed = false;

  @override
  WeebFeudState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    return const WeebFeudState();
  }

  bool get _configurable => state.phase == FeudPhase.setup && !state.loading;

  void selectCategory(FeudCategory category) {
    if (_configurable) state = state.copyWith(category: category);
  }

  void selectDifficulty(FeudDifficulty difficulty) {
    if (_configurable) state = state.copyWith(difficulty: difficulty);
  }

  void selectRounds(FeudRounds rounds) {
    if (_configurable) state = state.copyWith(rounds: rounds);
  }

  void setTeamName(int team, String name) {
    if (!_configurable) return;
    state = state.copyWith(teamNames: [...state.teamNames]..[team] = name);
  }

  /// Fetches fresh surveys, then opens round 1. Also used for a rematch.
  Future<void> start() async {
    final from = state.phase;
    if (state.loading ||
        (from != FeudPhase.setup && from != FeudPhase.summary)) {
      return;
    }
    state = state.copyWith(loading: true);
    final load = await ref
        .read(weebFeudRepositoryProvider)
        .load(state.category, state.difficulty, state.rounds.count);
    // Dropped if the screen closed or the host left the summary meanwhile.
    if (_disposed || !state.loading || state.phase != from) return;
    state = state.copyWith(
      loading: false,
      offline: load.offline,
      questions: load.questions,
      results: const [],
    );
    _openRound(0);
  }

  void togglePeek() => state = state.copyWith(peek: !state.peek);

  bool get _boardLive =>
      state.phase == FeudPhase.faceOff ||
      state.phase == FeudPhase.playing ||
      state.phase == FeudPhase.steal;

  /// True when the tile turned over.
  bool reveal(int answer) {
    if (!_boardLive || state.revealed.contains(answer)) return false;
    state = state.copyWith(revealed: {...state.revealed, answer});
    if (state.phase == FeudPhase.playing && state.boardCleared) {
      _bank(state.control!, clearedFrom: FeudPhase.playing);
    }
    return true;
  }

  /// Takes back an accidental tap.
  void undoReveal(int answer) {
    if (!state.revealed.contains(answer)) return;
    final clearedFrom = state.clearedFrom;
    if (!_boardLive && clearedFrom == null) return;
    state = state.copyWith(
      revealed: {...state.revealed}..remove(answer),
      // The last tap banked the pot, so take the bank back too.
      phase: clearedFrom,
      results: clearedFrom == null
          ? null
          : state.results.sublist(0, state.results.length - 1),
      clearedFrom: () => null,
    );
  }

  /// Ends the face-off.
  void takeControl(int team) {
    if (state.phase != FeudPhase.faceOff) return;
    state = state.copyWith(phase: FeudPhase.playing, control: () => team);
    if (state.boardCleared) _bank(team, clearedFrom: FeudPhase.faceOff);
  }

  void strike() {
    if (state.phase != FeudPhase.playing) return;
    final strikes = state.strikes + 1;
    state = state.copyWith(
      strikes: strikes,
      strikeSerial: state.strikeSerial + 1,
      phase: strikes >= WeebFeudState.maxStrikes ? FeudPhase.steal : null,
    );
  }

  void stealSucceeded() {
    if (state.phase != FeudPhase.steal) return;
    _bank(1 - state.control!, stolen: true);
  }

  void stealFailed() {
    if (state.phase != FeudPhase.steal) return;
    _bank(state.control!);
  }

  void revealRemaining() {
    if (state.phase != FeudPhase.roundOver) return;
    state = state.copyWith(showAll: true);
  }

  void nextRound() {
    if (state.phase != FeudPhase.roundOver) return;
    if (state.isFinalRound) {
      state = state.copyWith(phase: FeudPhase.summary);
    } else {
      _openRound(state.index + 1);
    }
  }

  /// Back to setup, keeping names and filters.
  void quit() => state = state.copyWith(phase: FeudPhase.setup, loading: false);

  void _bank(int team, {bool stolen = false, FeudPhase? clearedFrom}) {
    state = state.copyWith(
      phase: FeudPhase.roundOver,
      clearedFrom: () => clearedFrom,
      results: [
        ...state.results,
        FeudRoundResult(
          prompt: state.question.prompt,
          team: team,
          points: state.pot,
          multiplier: state.multiplier,
          stolen: stolen,
        ),
      ],
    );
  }

  void _openRound(int index) {
    if (!state.offline) {
      ref
          .read(seenQuestionsStoreProvider)
          .record(SeenQuestionsStore.weebFeud, state.questions[index].id);
    }
    state = state.copyWith(
      phase: FeudPhase.faceOff,
      index: index,
      revealed: const {},
      strikes: 0,
      control: () => null,
      // Never carry the host's peek onto a fresh board.
      peek: false,
      showAll: false,
      clearedFrom: () => null,
    );
  }
}

final weebFeudControllerProvider =
    NotifierProvider.autoDispose<WeebFeudController, WeebFeudState>(
      WeebFeudController.new,
    );
