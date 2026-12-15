import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/seen_questions_store.dart';
import '../data/charades_repository.dart';
import '../domain/charades_card.dart';
import '../domain/charades_deck.dart';
import '../domain/charades_settings.dart';
import '../domain/tilt_detector.dart';

/// [ready] and [playing] are the landscape half of the game.
enum CharadesPhase { setup, ready, playing, summary }

/// Test seam for the shuffle.
final charadesRandomProvider = Provider<Random>((ref) => Random());

/// One card the guesser has been through.
@immutable
class CharadesPlay {
  const CharadesPlay(this.card, this.action);

  final CharadesCard card;
  final CharadesAction action;
}

@immutable
class CharadesGameState {
  const CharadesGameState({
    this.category = CharadesCategory.mixed,
    this.difficulty = CharadesDifficulty.easy,
    this.length = CharadesRoundLength.sixty,
    this.tiltEnabled = true,
    this.phase = CharadesPhase.setup,
    this.loading = false,
    this.offline = false,
    this.card,
    this.history = const [],
  });

  final CharadesCategory category;
  final CharadesDifficulty difficulty;
  final CharadesRoundLength length;
  final bool tiltEnabled;
  final CharadesPhase phase;
  final bool loading;
  final bool offline;
  final CharadesCard? card;
  final List<CharadesPlay> history;

  bool get inRound =>
      phase == CharadesPhase.ready || phase == CharadesPhase.playing;

  int get correct => _count(CharadesAction.correct);

  int get passed => _count(CharadesAction.pass);

  int _count(CharadesAction action) =>
      history.where((play) => play.action == action).length;

  CharadesGameState copyWith({
    CharadesCategory? category,
    CharadesDifficulty? difficulty,
    CharadesRoundLength? length,
    bool? tiltEnabled,
    CharadesPhase? phase,
    bool? loading,
    bool? offline,
    CharadesCard? card,
    List<CharadesPlay>? history,
  }) => CharadesGameState(
    category: category ?? this.category,
    difficulty: difficulty ?? this.difficulty,
    length: length ?? this.length,
    tiltEnabled: tiltEnabled ?? this.tiltEnabled,
    phase: phase ?? this.phase,
    loading: loading ?? this.loading,
    offline: offline ?? this.offline,
    card: card ?? this.card,
    history: history ?? this.history,
  );
}

class CharadesGameController extends AutoDisposeNotifier<CharadesGameState> {
  CharadesDeck? _deck;
  bool _disposed = false;

  @override
  CharadesGameState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    return const CharadesGameState();
  }

  void selectCategory(CharadesCategory category) =>
      _configure(state.copyWith(category: category));

  void selectDifficulty(CharadesDifficulty difficulty) =>
      _configure(state.copyWith(difficulty: difficulty));

  void selectLength(CharadesRoundLength length) =>
      _configure(state.copyWith(length: length));

  void setTilt(bool enabled) =>
      _configure(state.copyWith(tiltEnabled: enabled));

  void _configure(CharadesGameState next) {
    if (state.phase != CharadesPhase.setup || state.loading) return;
    state = next;
  }

  /// Fetches a deck, then opens the forehead-placement screen. Also used by
  /// Play Again.
  Future<void> start() async {
    if (state.inRound || state.loading) return;
    state = state.copyWith(loading: true);
    final load = await ref
        .read(charadesRepositoryProvider)
        .load(state.category, state.difficulty);
    if (_disposed) return;
    _deck = CharadesDeck(load.cards, ref.read(charadesRandomProvider));
    state = state.copyWith(
      phase: CharadesPhase.ready,
      loading: false,
      offline: load.offline,
      history: const [],
    );
  }

  CharadesCard _nextCard() {
    final card = _deck!.next();
    if (!state.offline) {
      ref
          .read(seenQuestionsStoreProvider)
          .record(SeenQuestionsStore.charades, card.id);
    }
    return card;
  }

  void beginPlay() {
    if (state.phase != CharadesPhase.ready) return;
    state = state.copyWith(phase: CharadesPhase.playing, card: _nextCard());
  }

  /// Scores the card on screen and deals the next one.
  void mark(CharadesAction action) {
    if (state.phase != CharadesPhase.playing) return;
    state = state.copyWith(
      history: [...state.history, CharadesPlay(state.card!, action)],
      card: _nextCard(),
    );
  }

  void finish() {
    if (state.phase != CharadesPhase.playing) return;
    state = state.copyWith(phase: CharadesPhase.summary);
  }

  void backToSetup() =>
      state = state.copyWith(phase: CharadesPhase.setup, history: const []);
}

final charadesGameControllerProvider =
    NotifierProvider.autoDispose<CharadesGameController, CharadesGameState>(
      CharadesGameController.new,
    );
