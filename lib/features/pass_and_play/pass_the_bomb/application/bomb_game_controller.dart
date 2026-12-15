import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/seen_questions_store.dart';
import '../data/bomb_prompt_repository.dart';
import '../domain/bomb_deck.dart';
import '../domain/bomb_prompt.dart';
import '../domain/bomb_settings.dart';

enum BombPhase { setup, round, boom }

/// Test seam for the shuffle and the fuse length.
final bombRandomProvider = Provider<Random>((ref) => Random());

@immutable
class BombGameState {
  const BombGameState({
    this.category = BombCategory.all,
    this.difficulty = BombDifficulty.all,
    this.rounds = BombRounds.five,
    this.phase = BombPhase.setup,
    this.loading = false,
    this.offline = false,
    this.round = 1,
    this.serial = 0,
    this.passes = 0,
    this.prompt,
  });

  final BombCategory category;
  final BombDifficulty difficulty;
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

  bool get isFinalRound => round == rounds.count;

  String get roundLabel => rounds.count == null
      ? 'Round $round · Endless'
      : 'Round $round / ${rounds.count}';

  BombGameState copyWith({
    BombCategory? category,
    BombDifficulty? difficulty,
    BombRounds? rounds,
    BombPhase? phase,
    bool? loading,
    bool? offline,
    int? round,
    int? serial,
    int? passes,
    BombPrompt? prompt,
  }) => BombGameState(
    category: category ?? this.category,
    difficulty: difficulty ?? this.difficulty,
    rounds: rounds ?? this.rounds,
    phase: phase ?? this.phase,
    loading: loading ?? this.loading,
    offline: offline ?? this.offline,
    round: round ?? this.round,
    serial: serial ?? this.serial,
    passes: passes ?? this.passes,
    prompt: prompt ?? this.prompt,
  );
}

class BombGameController extends AutoDisposeNotifier<BombGameState> {
  BombDeck? _deck;
  bool _disposed = false;

  @override
  BombGameState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    return const BombGameState();
  }

  void selectCategory(BombCategory category) => _configure(category: category);

  void selectDifficulty(BombDifficulty difficulty) =>
      _configure(difficulty: difficulty);

  void selectRounds(BombRounds rounds) => _configure(rounds: rounds);

  void _configure({
    BombCategory? category,
    BombDifficulty? difficulty,
    BombRounds? rounds,
  }) {
    if (state.phase != BombPhase.setup || state.loading) return;
    state = state.copyWith(
      category: category,
      difficulty: difficulty,
      rounds: rounds,
    );
  }

  /// Loads the deck, then opens round 1.
  Future<void> start() async {
    if (state.phase != BombPhase.setup || state.loading) return;
    state = state.copyWith(loading: true);
    final load = await ref
        .read(bombPromptRepositoryProvider)
        .load(state.category, state.difficulty);
    if (_disposed) return;
    _deck = BombDeck(load.prompts, ref.read(bombRandomProvider));
    state = state.copyWith(loading: false, offline: load.offline);
    _openRound(1);
  }

  BombPrompt _nextPrompt() {
    final prompt = _deck!.next();
    if (!state.offline) {
      ref
          .read(seenQuestionsStoreProvider)
          .record(SeenQuestionsStore.bomb, prompt.id);
    }
    return prompt;
  }

  void pass() {
    if (state.phase != BombPhase.round) return;
    state = state.copyWith(passes: state.passes + 1);
  }

  /// Swaps a stale prompt; the fuse keeps burning.
  void newPrompt() {
    if (state.phase != BombPhase.round) return;
    state = state.copyWith(prompt: _nextPrompt());
  }

  void explode() {
    if (state.phase != BombPhase.round) return;
    state = state.copyWith(phase: BombPhase.boom);
  }

  /// After the final round this starts a new game with the same deck.
  void nextRound() {
    if (state.phase != BombPhase.boom) return;
    _openRound(state.isFinalRound ? 1 : state.round + 1);
  }

  void changePack() => state = state.copyWith(phase: BombPhase.setup);

  void _openRound(int round) {
    state = state.copyWith(
      phase: BombPhase.round,
      round: round,
      serial: state.serial + 1,
      passes: 0,
      prompt: _nextPrompt(),
    );
  }
}

final bombGameControllerProvider =
    NotifierProvider.autoDispose<BombGameController, BombGameState>(
      BombGameController.new,
    );
