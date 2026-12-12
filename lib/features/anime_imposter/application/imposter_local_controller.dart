import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/imposter_repository.dart';
import '../domain/imposter_models.dart';

enum LocalPhase { setup, pass, discuss, vote, result }

class ImposterLocalState {
  const ImposterLocalState({
    this.names = const [],
    this.phase = LocalPhase.setup,
    this.character,
    this.imposterIndex = 0,
    this.passIndex = 0,
    this.secondsLeft = ImposterLocalController.discussSeconds,
    this.accused,
    this.loading = false,
  });

  final List<String> names;
  final LocalPhase phase;
  final ImposterCharacter? character;
  final int imposterIndex;
  final int passIndex;
  final int secondsLeft;
  final int? accused;
  final bool loading;

  bool get canStart => names.length >= 3 && names.length <= 8;
  bool get crewWon => accused == imposterIndex;

  ImposterLocalState copyWith({
    List<String>? names,
    LocalPhase? phase,
    ImposterCharacter? character,
    int? imposterIndex,
    int? passIndex,
    int? secondsLeft,
    int? accused,
    bool? loading,
  }) => ImposterLocalState(
    names: names ?? this.names,
    phase: phase ?? this.phase,
    character: character ?? this.character,
    imposterIndex: imposterIndex ?? this.imposterIndex,
    passIndex: passIndex ?? this.passIndex,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    accused: accused ?? this.accused,
    loading: loading ?? this.loading,
  );
}

/// Single-device mode. Nothing is sent to the server except an optional
/// character fetch, which falls back to a local pool.
class ImposterLocalController extends AutoDisposeNotifier<ImposterLocalState> {
  static const int discussSeconds = 120;
  static const int minPlayers = 3;
  static const int maxPlayers = 8;

  final Random _random = Random();
  Timer? _timer;
  bool _disposed = false;

  @override
  ImposterLocalState build() {
    ref.onDispose(() {
      _disposed = true;
      _timer?.cancel();
    });
    return const ImposterLocalState();
  }

  /// Returns an error for the field, or null when added.
  String? addPlayer(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return null;
    if (state.names.length >= maxPlayers) return 'Max $maxPlayers players';
    if (state.names.any((n) => n.toLowerCase() == name.toLowerCase())) {
      return 'Name already added';
    }
    state = state.copyWith(names: [...state.names, name]);
    return null;
  }

  void removePlayer(int i) {
    final names = [...state.names]..removeAt(i);
    state = state.copyWith(names: names);
  }

  Future<void> start() async {
    if (!state.canStart || state.loading) return;
    state = state.copyWith(loading: true);
    final character = await ref
        .read(imposterRepositoryProvider)
        .randomCharacter(exclude: state.character?.name);
    if (_disposed) return;
    state = state.copyWith(
      loading: false,
      character: character,
      imposterIndex: _random.nextInt(state.names.length),
      passIndex: 0,
      accused: null,
      phase: LocalPhase.pass,
    );
  }

  void nextPass() {
    if (state.passIndex + 1 < state.names.length) {
      state = state.copyWith(passIndex: state.passIndex + 1);
      return;
    }
    state = state.copyWith(phase: LocalPhase.discuss, secondsLeft: discussSeconds);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.secondsLeft <= 1) {
        _timer?.cancel();
        state = state.copyWith(secondsLeft: 0, phase: LocalPhase.vote);
      } else {
        state = state.copyWith(secondsLeft: state.secondsLeft - 1);
      }
    });
  }

  void goVote() {
    _timer?.cancel();
    state = state.copyWith(phase: LocalPhase.vote);
  }

  void accuse(int index) =>
      state = state.copyWith(accused: index, phase: LocalPhase.result);

  void playAgain() {
    _timer?.cancel();
    state = ImposterLocalState(names: state.names, character: state.character);
    start();
  }

  void backToSetup() {
    _timer?.cancel();
    state = ImposterLocalState(names: state.names);
  }
}

final imposterLocalControllerProvider =
    AutoDisposeNotifierProvider<ImposterLocalController, ImposterLocalState>(
      ImposterLocalController.new,
    );
