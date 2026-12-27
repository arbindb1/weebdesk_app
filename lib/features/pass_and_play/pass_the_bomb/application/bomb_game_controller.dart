import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/party_session.dart';
import '../../domain/party_reward.dart';
import '../../forehead_charades/domain/charades_settings.dart';
import '../data/bomb_prompt_repository.dart';
import '../domain/bomb_deck.dart';
import '../domain/bomb_pack.dart';
import '../domain/bomb_prompt.dart';
import '../domain/bomb_settings.dart';

enum BombPhase { setup, round, boom }

/// Test seam for the shuffle and the fuse length.
final bombRandomProvider = Provider<Random>((ref) => Random());

/// The server's packs, or the built-in three when it cannot be reached.
final bombPacksProvider = FutureProvider.autoDispose<List<BombPack>>(
  (ref) => ref.watch(bombPromptRepositoryProvider).packs(),
);

@immutable
class BombGameState {
  const BombGameState({
    this.pack = 'classic',
    this.players = 4,
    this.rounds = BombRounds.five,
    this.phase = BombPhase.setup,
    this.loading = false,
    this.offline = false,
    this.round = 1,
    this.serial = 0,
    this.passes = 0,
    this.prompt,
    this.reward,
  });

  /// Pack slug.
  final String pack;
  final int players;
  final BombRounds rounds;
  final BombPhase phase;
  final bool loading;
  final bool offline;

  /// 1-based round of the current game.
  final int round;

  /// Unique per round played, so every round gets a fresh fuse.
  final int serial;

  /// Passes in the current round.
  final int passes;
  final BombPrompt? prompt;

  /// Set once the server has accepted the finished game.
  final PartyReward? reward;

  bool get isFinalRound => round == rounds.count;

  String get roundLabel => rounds.count == null
      ? 'Round $round · Endless'
      : 'Round $round / ${rounds.count}';

  BombGameState copyWith({
    String? pack,
    int? players,
    BombRounds? rounds,
    BombPhase? phase,
    bool? loading,
    bool? offline,
    int? round,
    int? serial,
    int? passes,
    BombPrompt? prompt,
    PartyReward? reward,
    bool clearReward = false,
  }) => BombGameState(
    pack: pack ?? this.pack,
    players: players ?? this.players,
    rounds: rounds ?? this.rounds,
    phase: phase ?? this.phase,
    loading: loading ?? this.loading,
    offline: offline ?? this.offline,
    round: round ?? this.round,
    serial: serial ?? this.serial,
    passes: passes ?? this.passes,
    prompt: prompt ?? this.prompt,
    reward: clearReward ? null : reward ?? this.reward,
  );
}

class BombGameController extends AutoDisposeNotifier<BombGameState> {
  BombDeck? _deck;
  bool _disposed = false;

  /// A whole game, or a single round when the game is endless.
  PartySession? _session;
  final List<int> _passesPerRound = [];

  @override
  BombGameState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    return const BombGameState();
  }

  void selectPack(String pack) => _configure(state.copyWith(pack: pack));

  void setPlayers(int players) => _configure(
    state.copyWith(
      players: players.clamp(charadesMinPlayers, charadesMaxPlayers),
    ),
  );

  void selectRounds(BombRounds rounds) =>
      _configure(state.copyWith(rounds: rounds));

  void _configure(BombGameState next) {
    if (state.phase != BombPhase.setup || state.loading) return;
    state = next;
  }

  /// Loads the deck, then opens round 1.
  Future<void> start() async {
    if (state.phase != BombPhase.setup || state.loading) return;
    state = state.copyWith(loading: true);
    final load = await ref.read(bombPromptRepositoryProvider).load(state.pack);
    if (_disposed) return;
    _deck = BombDeck(load.prompts, ref.read(bombRandomProvider));
    state = state.copyWith(loading: false, offline: load.offline);
    _openRound(1);
  }

  void pass() {
    if (state.phase != BombPhase.round) return;
    state = state.copyWith(passes: state.passes + 1);
  }

  /// Swaps a stale prompt; the fuse keeps burning.
  void newPrompt() {
    if (state.phase != BombPhase.round) return;
    state = state.copyWith(prompt: _deck!.next());
  }

  void explode() {
    if (state.phase != BombPhase.round) return;
    state = state.copyWith(phase: BombPhase.boom);
    _passesPerRound.add(state.passes);
    if (state.isFinalRound || state.rounds.count == null) _complete();
  }

  Future<void> _complete() async {
    final session = _session!;
    final game = state;
    final reward = await completePartySession(
      ref.container,
      gameType: 'pass_the_bomb',
      idempotencyKey: 'bomb_${session.id}',
      playersCount: game.players,
      roundsPlayed: _passesPerRound.length,
      durationSeconds: session.seconds,
      summary: {
        'pack': game.pack,
        'passes_per_round': [..._passesPerRound],
        'offline_deck': game.offline,
      },
    );
    // A newer game must not show the previous game's reward.
    if (_disposed || session != _session || reward == null) return;
    state = state.copyWith(reward: reward);
  }

  /// After the final round this starts a new game with the same deck.
  void nextRound() {
    if (state.phase != BombPhase.boom) return;
    _openRound(state.isFinalRound ? 1 : state.round + 1);
  }

  void changePack() => state = state.copyWith(phase: BombPhase.setup);

  void _openRound(int round) {
    if (round == 1 || state.rounds.count == null) {
      _session = PartySession();
      _passesPerRound.clear();
    }
    state = state.copyWith(
      phase: BombPhase.round,
      round: round,
      serial: state.serial + 1,
      passes: 0,
      prompt: _deck!.next(),
      clearReward: true,
    );
  }
}

final bombGameControllerProvider =
    NotifierProvider.autoDispose<BombGameController, BombGameState>(
      BombGameController.new,
    );
