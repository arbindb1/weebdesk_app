import 'package:flutter/foundation.dart';

import '../../data/reverb_client.dart';
import '../../domain/multiplayer_models.dart';
import '../../poster_snipe/domain/poster_snipe_models.dart';

typedef _P = PosterSnipeParse;

abstract final class FibbagePhase {
  static const countdown = 'countdown';
  static const submittingLies = 'submitting_lies';
  static const voting = 'voting';
  static const roundReveal = 'round_reveal';
  static const finished = 'finished';

  static bool isTimed(String p) =>
      p == countdown || p == submittingLies || p == voting || p == roundReveal;
}

abstract final class FibbageError {
  static const tooCloseToTruth = 'TOO_CLOSE_TO_TRUTH';
  static const duplicateLie = 'DUPLICATE_LIE';
  static const cannotVoteOwnLie = 'CANNOT_VOTE_OWN_LIE';
}

const int kFibbageMaxLieLength = 60;

String? _s(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty ? null : s;
}

/// Lowercase, alphanumerics only: matches a bluff against a choice the same
/// way the server de-duplicates lies.
String fibbageNormalize(String v) =>
    v.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');

List<int> _ids(Object? v) => [
  if (v is List)
    for (final e in v) _P.integer(e),
];

@immutable
class FibbagePrompt {
  const FibbagePrompt({
    required this.index,
    required this.category,
    required this.promptText,
    required this.isFinalRound,
  });

  static FibbagePrompt? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    final text = _s(j['prompt_text'] ?? j['text'] ?? j['prompt']);
    if (text == null) return null;
    return FibbagePrompt(
      index: _P.integer(j['index']),
      category: _s(j['category']) ?? '',
      promptText: text,
      isFinalRound: _P.boolean(j['is_final_round']),
    );
  }

  final int index;
  final String category;
  final String promptText;
  final bool isFinalRound;
}

@immutable
class FibbageChoice {
  const FibbageChoice({
    required this.choiceId,
    required this.text,
    this.isTruth,
    this.authorProgressionId,
    this.isAutoFilled,
    this.voterProgressionIds = const [],
  });

  static FibbageChoice? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    final id = _s(j['choice_id'] ?? j['id']);
    if (id == null) return null;
    return FibbageChoice(
      choiceId: id,
      text: _s(j['text']) ?? '',
      isTruth: j['is_truth'] == null ? null : _P.boolean(j['is_truth']),
      authorProgressionId: j['author_progression_id'] == null
          ? null
          : _P.integer(j['author_progression_id']),
      isAutoFilled: j['is_auto_filled'] == null
          ? null
          : _P.boolean(j['is_auto_filled']),
      voterProgressionIds: _ids(j['voter_progression_ids']),
    );
  }

  static List<FibbageChoice> parseList(Object? raw) => [
    if (raw is List)
      for (final c in raw) ?FibbageChoice.tryParse(c),
  ];

  final String choiceId;
  final String text;
  final bool? isTruth;
  final int? authorProgressionId;
  final bool? isAutoFilled;
  final List<int> voterProgressionIds;
}

@immutable
class FibbageRoundDelta {
  const FibbageRoundDelta({
    this.truthPoints = 0,
    this.foolPoints = 0,
    this.totalDelta = 0,
    this.fooledCount = 0,
  });

  factory FibbageRoundDelta.fromJson(Map<String, dynamic> j) =>
      FibbageRoundDelta(
        truthPoints: _P.integer(j['truth_points']),
        foolPoints: _P.integer(j['fool_points']),
        totalDelta: _P.integer(j['total_delta']),
        fooledCount: _P.integer(j['fooled_count']),
      );

  final int truthPoints;
  final int foolPoints;
  final int totalDelta;
  final int fooledCount;
}

@immutable
class FibbageReveal {
  const FibbageReveal({
    required this.roundIndex,
    required this.isFinalRound,
    required this.truthChoiceId,
    required this.truthText,
    required this.choices,
    required this.roundDeltas,
  });

  static FibbageReveal? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    final deltas = <int, FibbageRoundDelta>{};
    final rd = j['round_deltas'];
    if (rd is Map) {
      rd.forEach((k, v) {
        final m = _P.map(v);
        final id = int.tryParse('$k');
        if (m != null && id != null) deltas[id] = FibbageRoundDelta.fromJson(m);
      });
    }
    return FibbageReveal(
      roundIndex: _P.integer(j['round_index'] ?? j['index']),
      isFinalRound: _P.boolean(j['is_final_round']),
      truthChoiceId: _s(j['truth_choice_id']) ?? '',
      truthText: _s(j['truth_text']) ?? '',
      choices: FibbageChoice.parseList(j['choices']),
      roundDeltas: deltas,
    );
  }

  final int roundIndex;
  final bool isFinalRound;
  final String truthChoiceId;
  final String truthText;
  final List<FibbageChoice> choices;
  final Map<int, FibbageRoundDelta> roundDeltas;

  FibbageChoice? get truth {
    for (final c in choices) {
      if (c.choiceId == truthChoiceId || c.isTruth == true) return c;
    }
    return null;
  }

  List<FibbageChoice> get lies => [
    for (final c in choices)
      if (c.choiceId != truthChoiceId && c.isTruth != true) c,
  ];
}

@immutable
class FibbageStanding {
  const FibbageStanding({
    required this.rank,
    required this.progressionId,
    this.score = 0,
    this.truthsFound = 0,
    this.playersFooled = 0,
    this.timesFooled = 0,
    this.xpEarned = 0,
    this.coinsEarned = 0,
  });

  static FibbageStanding? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    return FibbageStanding(
      rank: _P.integer(j['rank']),
      progressionId: _P.integer(j['progression_id']),
      score: _P.integer(j['score']),
      truthsFound: _P.integer(j['truths_found']),
      playersFooled: _P.integer(j['players_fooled']),
      timesFooled: _P.integer(j['times_fooled']),
      xpEarned: _P.integer(j['xp_earned']),
      coinsEarned: _P.integer(j['coins_earned']),
    );
  }

  final int rank;
  final int progressionId;
  final int score;
  final int truthsFound;
  final int playersFooled;
  final int timesFooled;
  final int xpEarned;
  final int coinsEarned;
}

@immutable
class FibbageAward {
  const FibbageAward({required this.progressionId, required this.count});

  static FibbageAward? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null || j['progression_id'] == null) return null;
    return FibbageAward(
      progressionId: _P.integer(j['progression_id']),
      count: _P.integer(j['count']),
    );
  }

  final int progressionId;
  final int count;
}

@immutable
class FibbageAwards {
  const FibbageAwards({this.masterLiar, this.truthSeeker, this.mostGullible});

  static FibbageAwards? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    return FibbageAwards(
      masterLiar: FibbageAward.tryParse(j['master_liar']),
      truthSeeker: FibbageAward.tryParse(j['truth_seeker']),
      mostGullible: FibbageAward.tryParse(j['most_gullible']),
    );
  }

  final FibbageAward? masterLiar;
  final FibbageAward? truthSeeker;
  final FibbageAward? mostGullible;

  bool get isEmpty =>
      masterLiar == null && truthSeeker == null && mostGullible == null;
}

@immutable
class FibbageSettlement {
  const FibbageSettlement({
    required this.reason,
    this.winnerProgressionIds = const [],
    this.isDraw = false,
    this.matchRecordId,
    this.standings = const [],
    this.awards,
  });

  static FibbageSettlement? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    final standings = [
      if (j['standings'] is List)
        for (final s in j['standings'] as List) ?FibbageStanding.tryParse(s),
    ]..sort((a, b) => a.rank.compareTo(b.rank));
    return FibbageSettlement(
      reason: _s(j['reason']) ?? 'completed',
      winnerProgressionIds: _ids(j['winner_progression_ids']),
      isDraw: _P.boolean(j['is_draw']),
      matchRecordId: j['match_record_id'] == null
          ? null
          : _P.integer(j['match_record_id']),
      standings: standings,
      awards: FibbageAwards.tryParse(j['awards']),
    );
  }

  /// `'completed'` or `'insufficient_players'`.
  final String reason;
  final List<int> winnerProgressionIds;
  final bool isDraw;
  final int? matchRecordId;
  final List<FibbageStanding> standings;
  final FibbageAwards? awards;

  bool get endedEarly => reason == 'insufficient_players';

  FibbageStanding? standingOf(int id) {
    for (final s in standings) {
      if (s.progressionId == id) return s;
    }
    return null;
  }
}

@immutable
class FibbageMatchState {
  const FibbageMatchState({
    this.room,
    this.loading = true,
    this.error,
    this.connection = ReverbConnectionState.disconnected,
    this.phase = FibbagePhase.countdown,
    this.currentRound = 0,
    this.totalRounds = 0,
    this.phaseStartedAt,
    this.phaseEndsAt,
    this.activeProgressionIds = const [],
    this.leftProgressionIds = const [],
    this.scores = const {},
    this.prompt,
    this.submittedProgressionIds = const [],
    this.myLie,
    this.choices = const [],
    this.myLieChoiceId,
    this.myVoteChoiceId,
    this.votedProgressionIds = const [],
    this.lastReveal,
    this.settlement,
    this.serverClockOffsetMs = 0,
    this.isSubmitting = false,
    this.inlineError,
    this.inlineErrorCode,
    this.errorShakeNonce = 0,
    this.systemBanner,
  });

  final GameRoom? room;
  final bool loading;
  final String? error;
  final ReverbConnectionState connection;
  final String phase;
  final int currentRound;
  final int totalRounds;
  final DateTime? phaseStartedAt;
  final DateTime? phaseEndsAt;
  final List<int> activeProgressionIds;
  final List<int> leftProgressionIds;
  final Map<int, int> scores;
  final FibbagePrompt? prompt;
  final List<int> submittedProgressionIds;
  final String? myLie;
  final List<FibbageChoice> choices;
  final String? myLieChoiceId;
  final String? myVoteChoiceId;
  final List<int> votedProgressionIds;
  final FibbageReveal? lastReveal;
  final FibbageSettlement? settlement;
  final int serverClockOffsetMs;
  final bool isSubmitting;
  final String? inlineError;
  final String? inlineErrorCode;
  final int errorShakeNonce;
  final String? systemBanner;

  int get myId => room?.myProgressionId ?? 0;
  bool get isFinished => phase == FibbagePhase.finished;
  bool get hasLockedLie => myLie != null && myLie!.isNotEmpty;
  bool get hasVoted => myVoteChoiceId != null;
  bool get isFinalRound => prompt?.isFinalRound ?? false;

  int get nowMs =>
      DateTime.now().toUtc().millisecondsSinceEpoch + serverClockOffsetMs;

  int get remainingMs {
    final end = phaseEndsAt;
    if (end == null) return 0;
    return (end.millisecondsSinceEpoch - nowMs).clamp(0, 1 << 31);
  }

  double get progress {
    final s = phaseStartedAt;
    final e = phaseEndsAt;
    if (s == null || e == null) return 0;
    final total = e.millisecondsSinceEpoch - s.millisecondsSinceEpoch;
    return total <= 0 ? 0 : (remainingMs / total).clamp(0.0, 1.0);
  }

  bool isLeft(int id) => leftProgressionIds.contains(id);

  /// Players still in the match (everyone who has not left).
  List<GameRoomPlayer> get players => room?.players ?? const [];

  GameRoomPlayer? playerById(int id) {
    for (final p in players) {
      if (p.progressionId == id) return p;
    }
    return null;
  }

  int get activeCount => activeProgressionIds.isNotEmpty
      ? activeProgressionIds.length
      : players.length - leftProgressionIds.length;

  FibbageMatchState copyWith({
    GameRoom? room,
    bool? loading,
    String? error,
    bool clearError = false,
    ReverbConnectionState? connection,
    String? phase,
    int? currentRound,
    int? totalRounds,
    DateTime? phaseStartedAt,
    DateTime? phaseEndsAt,
    List<int>? activeProgressionIds,
    List<int>? leftProgressionIds,
    Map<int, int>? scores,
    FibbagePrompt? prompt,
    List<int>? submittedProgressionIds,
    String? myLie,
    bool clearMyLie = false,
    List<FibbageChoice>? choices,
    String? myLieChoiceId,
    bool clearMyLieChoice = false,
    String? myVoteChoiceId,
    bool clearMyVote = false,
    List<int>? votedProgressionIds,
    FibbageReveal? lastReveal,
    bool clearReveal = false,
    FibbageSettlement? settlement,
    int? serverClockOffsetMs,
    bool? isSubmitting,
    String? inlineError,
    String? inlineErrorCode,
    bool clearInlineError = false,
    int? errorShakeNonce,
    String? systemBanner,
    bool clearBanner = false,
  }) => FibbageMatchState(
    room: room ?? this.room,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    connection: connection ?? this.connection,
    phase: phase ?? this.phase,
    currentRound: currentRound ?? this.currentRound,
    totalRounds: totalRounds ?? this.totalRounds,
    phaseStartedAt: phaseStartedAt ?? this.phaseStartedAt,
    phaseEndsAt: phaseEndsAt ?? this.phaseEndsAt,
    activeProgressionIds: activeProgressionIds ?? this.activeProgressionIds,
    leftProgressionIds: leftProgressionIds ?? this.leftProgressionIds,
    scores: scores ?? this.scores,
    prompt: prompt ?? this.prompt,
    submittedProgressionIds:
        submittedProgressionIds ?? this.submittedProgressionIds,
    myLie: clearMyLie ? null : (myLie ?? this.myLie),
    choices: choices ?? this.choices,
    myLieChoiceId: clearMyLieChoice
        ? null
        : (myLieChoiceId ?? this.myLieChoiceId),
    myVoteChoiceId: clearMyVote
        ? null
        : (myVoteChoiceId ?? this.myVoteChoiceId),
    votedProgressionIds: votedProgressionIds ?? this.votedProgressionIds,
    lastReveal: clearReveal ? null : (lastReveal ?? this.lastReveal),
    settlement: settlement ?? this.settlement,
    serverClockOffsetMs: serverClockOffsetMs ?? this.serverClockOffsetMs,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    inlineError: clearInlineError ? null : (inlineError ?? this.inlineError),
    inlineErrorCode: clearInlineError
        ? null
        : (inlineErrorCode ?? this.inlineErrorCode),
    errorShakeNonce: errorShakeNonce ?? this.errorShakeNonce,
    systemBanner: clearBanner ? null : (systemBanner ?? this.systemBanner),
  );
}
