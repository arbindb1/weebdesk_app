import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../matches/application/match_providers.dart';
import '../../../progression/application/progression_controller.dart';
import '../data/charades_repository.dart';
import '../domain/charades_card.dart';
import '../domain/charades_deck.dart';
import '../domain/charades_deck_option.dart';
import '../domain/charades_reward.dart';
import '../domain/charades_settings.dart';
import '../domain/tilt_detector.dart';

/// [ready] and [playing] are the landscape half of the game.
enum CharadesPhase { setup, ready, playing, summary }

/// Test seam for the shuffle.
final charadesRandomProvider = Provider<Random>((ref) => Random());

final charadesDecksProvider =
    FutureProvider.autoDispose<List<CharadesDeckOption>>(
      (ref) => ref.watch(charadesRepositoryProvider).fetchDecks(),
    );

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
    this.deckSlug = 'mixed_all',
    this.players = 4,
    this.length = CharadesRoundLength.sixty,
    this.tiltEnabled = true,
    this.swipeEnabled = true,
    this.phase = CharadesPhase.setup,
    this.loading = false,
    this.offline = false,
    this.card,
    this.history = const [],
    this.reward,
  });

  final String deckSlug;
  final int players;
  final CharadesRoundLength length;
  final bool tiltEnabled;

  /// Swipe right for correct, left to pass. Taps work either way.
  final bool swipeEnabled;
  final CharadesPhase phase;
  final bool loading;
  final bool offline;
  final CharadesCard? card;
  final List<CharadesPlay> history;

  /// Set once the server has accepted the finished round.
  final CharadesReward? reward;

  bool get inRound =>
      phase == CharadesPhase.ready || phase == CharadesPhase.playing;

  int get correct => _count(CharadesAction.correct);

  int get passed => _count(CharadesAction.pass);

  int _count(CharadesAction action) =>
      history.where((play) => play.action == action).length;

  CharadesGameState copyWith({
    String? deckSlug,
    int? players,
    CharadesRoundLength? length,
    bool? tiltEnabled,
    bool? swipeEnabled,
    CharadesPhase? phase,
    bool? loading,
    bool? offline,
    CharadesCard? card,
    List<CharadesPlay>? history,
    CharadesReward? reward,
    bool clearReward = false,
  }) => CharadesGameState(
    deckSlug: deckSlug ?? this.deckSlug,
    players: players ?? this.players,
    length: length ?? this.length,
    tiltEnabled: tiltEnabled ?? this.tiltEnabled,
    swipeEnabled: swipeEnabled ?? this.swipeEnabled,
    phase: phase ?? this.phase,
    loading: loading ?? this.loading,
    offline: offline ?? this.offline,
    card: card ?? this.card,
    history: history ?? this.history,
    reward: clearReward ? null : reward ?? this.reward,
  );
}

class CharadesGameController extends AutoDisposeNotifier<CharadesGameState> {
  CharadesDeck? _deck;
  bool _disposed = false;

  /// Identifies the current round to the server.
  String _sessionId = '';

  @override
  CharadesGameState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    return const CharadesGameState();
  }

  void selectDeck(String slug) => _configure(state.copyWith(deckSlug: slug));

  void setPlayers(int players) => _configure(
    state.copyWith(
      players: players.clamp(charadesMinPlayers, charadesMaxPlayers),
    ),
  );

  void selectLength(CharadesRoundLength length) =>
      _configure(state.copyWith(length: length));

  void setTilt(bool enabled) =>
      _configure(state.copyWith(tiltEnabled: enabled));

  void setSwipe(bool enabled) =>
      _configure(state.copyWith(swipeEnabled: enabled));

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
        .load(state.deckSlug);
    if (_disposed) return;
    _sessionId =
        '${DateTime.now().microsecondsSinceEpoch}_'
        '${Random().nextInt(1 << 32).toRadixString(36)}';
    _deck = CharadesDeck(load.cards, ref.read(charadesRandomProvider));
    state = state.copyWith(
      phase: CharadesPhase.ready,
      loading: false,
      offline: load.offline,
      history: const [],
      clearReward: true,
    );
  }

  void beginPlay() {
    if (state.phase != CharadesPhase.ready) return;
    state = state.copyWith(phase: CharadesPhase.playing, card: _deck!.next());
  }

  /// Scores the card on screen and deals the next one.
  void mark(CharadesAction action) {
    if (state.phase != CharadesPhase.playing) return;
    state = state.copyWith(
      history: [...state.history, CharadesPlay(state.card!, action)],
      card: _deck!.next(),
    );
  }

  void finish() {
    if (state.phase != CharadesPhase.playing) return;
    state = state.copyWith(phase: CharadesPhase.summary);
    _complete();
  }

  Future<void> _complete() async {
    // A round nobody scored a card in earns nothing.
    if (state.history.isEmpty) return;
    final session = _sessionId;
    // The screen may be closed before the reply; `ref` is unusable by then.
    final container = ref.container;
    final reward = await ref
        .read(charadesRepositoryProvider)
        .complete(
          idempotencyKey: 'charades_$session',
          playersCount: state.players,
          durationSeconds: state.length.seconds,
          summary: {
            'deck': state.deckSlug,
            'correct': state.correct,
            'passed': state.passed,
            'offline_deck': state.offline,
          },
        );
    if (reward == null) return;
    container
      ..invalidate(progressionControllerProvider)
      ..invalidate(matchStatsProvider)
      ..invalidate(matchHistoryProvider);
    // A newer round must not show the previous round's reward.
    if (_disposed || session != _sessionId) return;
    state = state.copyWith(reward: reward);
  }

  void backToSetup() =>
      state = state.copyWith(phase: CharadesPhase.setup, history: const []);
}

final charadesGameControllerProvider =
    NotifierProvider.autoDispose<CharadesGameController, CharadesGameState>(
      CharadesGameController.new,
    );
