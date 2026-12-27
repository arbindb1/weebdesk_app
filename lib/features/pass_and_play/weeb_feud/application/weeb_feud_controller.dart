import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/party_session.dart';
import '../../forehead_charades/domain/charades_settings.dart';
import '../data/weeb_feud_repository.dart';
import '../domain/weeb_feud_settings.dart';
import 'weeb_feud_state.dart';

class WeebFeudController extends AutoDisposeNotifier<WeebFeudState> {
  bool _disposed = false;
  PartySession? _session;

  @override
  WeebFeudState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    return const WeebFeudState();
  }

  bool get _configurable => state.phase == FeudPhase.setup && !state.loading;

  void setPlayers(int players) {
    if (!_configurable) return;
    state = state.copyWith(
      players: players.clamp(charadesMinPlayers, charadesMaxPlayers),
    );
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
        .load(state.rounds.count);
    // Dropped if the screen closed or the host left the summary meanwhile.
    if (_disposed || !state.loading || state.phase != from) return;
    _session = PartySession();
    state = state.copyWith(
      loading: false,
      offline: load.offline,
      boards: load.boards,
      fastMoney: load.fastMoney,
      fastIndex: 0,
      fastPicks: const {},
      fastDone: false,
      results: const [],
      clearReward: true,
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
      _complete();
    } else {
      _openRound(state.index + 1);
    }
  }

  Future<void> _complete() async {
    final session = _session!;
    final game = state;
    final winner = game.winner;
    final reward = await completePartySession(
      ref.container,
      gameType: 'family_feud',
      idempotencyKey: 'feud_${session.id}',
      playersCount: game.players,
      roundsPlayed: game.results.length,
      durationSeconds: session.seconds,
      summary: {
        'winner_team': winner == null ? 'draw' : game.teamName(winner),
        'team_a_score': game.score(0),
        'team_b_score': game.score(1),
        'offline_deck': game.offline,
      },
    );
    // A rematch must not show the previous match's reward.
    if (_disposed || session != _session || reward == null) return;
    state = state.copyWith(reward: reward);
  }

  /// The winning team's optional finale. Its points are a bonus and do not
  /// change the match result.
  void startFastMoney() {
    if (!state.canPlayFastMoney) return;
    state = state.copyWith(
      phase: FeudPhase.fastMoney,
      fastIndex: 0,
      fastPicks: const {},
      peek: false,
    );
  }

  /// Marks the answer the team gave; marking it again takes it back.
  void pickFast(int answer) {
    if (state.phase != FeudPhase.fastMoney) return;
    final picks = {...state.fastPicks};
    if (picks[state.fastIndex] == answer) {
      picks.remove(state.fastIndex);
    } else {
      picks[state.fastIndex] = answer;
    }
    state = state.copyWith(fastPicks: picks);
  }

  void nextFast() {
    if (state.phase != FeudPhase.fastMoney) return;
    if (state.fastIndex < state.fastMoney.length - 1) {
      state = state.copyWith(fastIndex: state.fastIndex + 1, peek: false);
    } else {
      state = state.copyWith(phase: FeudPhase.summary, fastDone: true);
    }
  }

  /// Back to the results with the finale still unplayed.
  void leaveFastMoney() {
    if (state.phase != FeudPhase.fastMoney) return;
    state = state.copyWith(phase: FeudPhase.summary, fastPicks: const {});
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
          prompt: state.board.question,
          team: team,
          points: state.pot,
          multiplier: state.multiplier,
          stolen: stolen,
        ),
      ],
    );
  }

  void _openRound(int index) {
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
