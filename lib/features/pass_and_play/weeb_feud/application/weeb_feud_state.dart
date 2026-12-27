import 'package:flutter/foundation.dart';

import '../../domain/party_reward.dart';
import '../domain/feud_board.dart';
import '../domain/weeb_feud_settings.dart';

enum FeudPhase { setup, faceOff, playing, steal, roundOver, summary, fastMoney }

/// Who banked a finished round, and how much.
@immutable
class FeudRoundResult {
  const FeudRoundResult({
    required this.prompt,
    required this.team,
    required this.points,
    required this.multiplier,
    required this.stolen,
  });

  final String prompt;

  /// 0 or 1.
  final int team;
  final int points;
  final int multiplier;
  final bool stolen;
}

@immutable
class WeebFeudState {
  const WeebFeudState({
    this.players = 4,
    this.rounds = FeudRounds.three,
    this.teamNames = kFeudDefaultTeamNames,
    this.phase = FeudPhase.setup,
    this.loading = false,
    this.offline = false,
    this.boards = const [],
    this.index = 0,
    this.revealed = const {},
    this.strikes = 0,
    this.strikeSerial = 0,
    this.control,
    this.results = const [],
    this.peek = false,
    this.showAll = false,
    this.clearedFrom,
    this.fastMoney = const [],
    this.fastIndex = 0,
    this.fastPicks = const {},
    this.fastDone = false,
    this.reward,
  });

  static const int maxStrikes = 3;

  /// Everyone in the room, both teams.
  final int players;
  final FeudRounds rounds;

  /// As typed; read through [teamName].
  final List<String> teamNames;
  final FeudPhase phase;
  final bool loading;
  final bool offline;
  final List<FeudBoard> boards;

  /// 0-based round.
  final int index;

  /// Answer positions the host turned over during play; these fill the pot.
  final Set<int> revealed;
  final int strikes;

  /// Counts every strike of the screen's life, to replay the red X.
  final int strikeSerial;

  /// The team that took the board after the face-off.
  final int? control;
  final List<FeudRoundResult> results;

  /// Host-only view of the hidden answers.
  final bool peek;

  /// Round over: unrevealed answers are shown, for no points.
  final bool showAll;

  /// Set when clearing the board banked the pot on its own, so that the last
  /// tap can still be undone.
  final FeudPhase? clearedFrom;

  /// The finale's questions; empty when playing offline.
  final List<FastMoneyQuestion> fastMoney;

  /// 0-based Fast Money question.
  final int fastIndex;

  /// Question position to the answer position the team hit.
  final Map<int, int> fastPicks;
  final bool fastDone;

  /// Set once the server has accepted the finished match.
  final PartyReward? reward;

  FeudBoard get board => boards[index];
  int get totalRounds => boards.length;
  bool get isFinalRound => index == totalRounds - 1;
  int get multiplier => board.multiplier;
  bool get boardCleared => revealed.length == board.answers.length;

  int get pot =>
      multiplier * revealed.fold(0, (sum, i) => sum + board.answers[i].points);

  int get fastScore => fastPicks.entries.fold(
    0,
    (sum, pick) => sum + fastMoney[pick.key].answers[pick.value].points,
  );

  bool get canPlayFastMoney =>
      phase == FeudPhase.summary &&
      !loading &&
      !fastDone &&
      winner != null &&
      fastMoney.isNotEmpty;

  /// The team to highlight, if any.
  int? get activeTeam => switch (phase) {
    FeudPhase.playing => control,
    FeudPhase.steal => 1 - control!,
    FeudPhase.roundOver => results.last.team,
    _ => null,
  };

  String teamName(int team) {
    final name = teamNames[team].trim();
    return name.isEmpty ? kFeudDefaultTeamNames[team] : name;
  }

  int score(int team) =>
      results.where((r) => r.team == team).fold(0, (sum, r) => sum + r.points);

  /// Null is a draw.
  int? get winner =>
      score(0) == score(1) ? null : (score(0) > score(1) ? 0 : 1);

  WeebFeudState copyWith({
    int? players,
    FeudRounds? rounds,
    List<String>? teamNames,
    FeudPhase? phase,
    bool? loading,
    bool? offline,
    List<FeudBoard>? boards,
    int? index,
    Set<int>? revealed,
    int? strikes,
    int? strikeSerial,
    int? Function()? control,
    List<FeudRoundResult>? results,
    bool? peek,
    bool? showAll,
    FeudPhase? Function()? clearedFrom,
    List<FastMoneyQuestion>? fastMoney,
    int? fastIndex,
    Map<int, int>? fastPicks,
    bool? fastDone,
    PartyReward? reward,
    bool clearReward = false,
  }) => WeebFeudState(
    players: players ?? this.players,
    rounds: rounds ?? this.rounds,
    teamNames: teamNames ?? this.teamNames,
    phase: phase ?? this.phase,
    loading: loading ?? this.loading,
    offline: offline ?? this.offline,
    boards: boards ?? this.boards,
    index: index ?? this.index,
    revealed: revealed ?? this.revealed,
    strikes: strikes ?? this.strikes,
    strikeSerial: strikeSerial ?? this.strikeSerial,
    control: control != null ? control() : this.control,
    results: results ?? this.results,
    peek: peek ?? this.peek,
    showAll: showAll ?? this.showAll,
    clearedFrom: clearedFrom != null ? clearedFrom() : this.clearedFrom,
    fastMoney: fastMoney ?? this.fastMoney,
    fastIndex: fastIndex ?? this.fastIndex,
    fastPicks: fastPicks ?? this.fastPicks,
    fastDone: fastDone ?? this.fastDone,
    reward: clearReward ? null : reward ?? this.reward,
  );
}
