import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mal_clash_repository.dart';
import '../domain/anime_stat.dart';

class MalClashState {
  const MalClashState({
    required this.pair,
    required this.roundsPlayed,
    required this.winnerId,
    this.isLoading = false,
  });

  final (AnimeStat, AnimeStat)? pair;
  final int roundsPlayed;
  final String? winnerId;
  final bool isLoading;

  MalClashState copyWith({
    (AnimeStat, AnimeStat)? pair,
    int? roundsPlayed,
    String? winnerId,
    bool? isLoading,
  }) {
    return MalClashState(
      pair: pair ?? this.pair,
      roundsPlayed: roundsPlayed ?? this.roundsPlayed,
      winnerId: winnerId,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class MalClashController extends Notifier<MalClashState> {
  @override
  MalClashState build() {
    Future.microtask(nextRound);
    return const MalClashState(pair: null, roundsPlayed: 0, winnerId: null);
  }

  Future<void> nextRound() async {
    state = state.copyWith(isLoading: true, winnerId: null);
    final pair = await ref.read(malClashRepositoryProvider).fetchRandomPair();
    state = state.copyWith(pair: pair, isLoading: false, winnerId: null);
  }

  void pickWinner(String animeId) {
    if (state.winnerId != null) return;
    state = state.copyWith(
      winnerId: animeId,
      roundsPlayed: state.roundsPlayed + 1,
    );
  }
}

final malClashControllerProvider =
    NotifierProvider<MalClashController, MalClashState>(
      MalClashController.new,
    );
