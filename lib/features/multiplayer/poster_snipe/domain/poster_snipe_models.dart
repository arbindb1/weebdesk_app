import 'package:flutter/foundation.dart';

import '../../data/reverb_client.dart';
import '../../domain/multiplayer_models.dart';

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

double _dbl(Object? v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

bool _bool(Object? v) => v == true || v == 1 || v == 'true' || v == '1';

String? _str(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty ? null : s;
}

Map<String, dynamic>? _map(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : null;

DateTime? _time(Object? v) => DateTime.tryParse('${v ?? ''}')?.toUtc();

/// `{"12": 340}` keyed by progression id.
Map<int, int> _intMap(Object? v) => {
  if (v is Map)
    for (final e in v.entries) ?int.tryParse('${e.key}'): _int(e.value),
};

abstract final class PosterSnipePhase {
  static const countdown = 'countdown';
  static const roundActive = 'round_active';
  static const roundReveal = 'round_reveal';
  static const finished = 'finished';

  static bool isTimed(String p) =>
      p == countdown || p == roundActive || p == roundReveal;
}

@immutable
class PosterCropFocus {
  const PosterCropFocus({this.x = 0.5, this.y = 0.5});

  factory PosterCropFocus.fromJson(Object? j) {
    final m = _map(j);
    if (m == null) return const PosterCropFocus();
    return PosterCropFocus(
      x: _dbl(m['x']).clamp(0.0, 1.0),
      y: _dbl(m['y']).clamp(0.0, 1.0),
    );
  }

  final double x;
  final double y;
}

@immutable
class PosterSnipeOption {
  const PosterSnipeOption({required this.id, required this.title});

  factory PosterSnipeOption.fromJson(Map<String, dynamic> j) =>
      PosterSnipeOption(
        id: j['id'] ?? j['option_id'],
        title: _str(j['title_english']) ?? _str(j['title']) ?? '—',
      );

  /// Opaque: the backend may use ints or strings.
  final Object? id;
  final String title;
}

/// Ids can arrive as `5` or `"5"`; compare by string.
bool sameOption(Object? a, Object? b) => a != null && '$a' == '$b';

@immutable
class PosterSnipeRound {
  const PosterSnipeRound({
    required this.index,
    required this.posterUrl,
    this.cropFocus = const PosterCropFocus(),
    this.options = const [],
  });

  static PosterSnipeRound? tryParse(Object? raw) {
    final j = _map(raw);
    if (j == null) return null;
    final opts = j['options'];
    return PosterSnipeRound(
      index: _int(j['index'] ?? j['round_index']),
      posterUrl: _str(j['poster_url']) ?? '',
      cropFocus: PosterCropFocus.fromJson(j['crop_focus']),
      options: [
        if (opts is List)
          for (final o in opts)
            if (o is Map)
              PosterSnipeOption.fromJson(Map<String, dynamic>.from(o)),
      ],
    );
  }

  final int index;
  final String posterUrl;
  final PosterCropFocus cropFocus;
  final List<PosterSnipeOption> options;
}

@immutable
class PosterSnipePlayerAnswer {
  const PosterSnipePlayerAnswer({
    this.optionId,
    this.isCorrect = false,
    this.responseMs,
    this.pointsEarned = 0,
    this.streakBonus = 0,
  });

  factory PosterSnipePlayerAnswer.fromJson(Map<String, dynamic> j) =>
      PosterSnipePlayerAnswer(
        optionId: j['option_id'],
        isCorrect: _bool(j['is_correct']),
        responseMs: j['response_ms'] == null ? null : _int(j['response_ms']),
        pointsEarned: _int(j['points_earned']),
        streakBonus: _int(j['streak_bonus']),
      );

  /// Null when the player timed out.
  final Object? optionId;
  final bool isCorrect;
  final int? responseMs;
  final int pointsEarned;
  final int streakBonus;

  bool get answered => optionId != null;
}

@immutable
class PosterSnipeReveal {
  const PosterSnipeReveal({
    required this.roundIndex,
    required this.correctOptionId,
    this.answers = const {},
    this.isFinalRound = false,
  });

  static PosterSnipeReveal? tryParse(Object? raw, {int fallbackRound = 0}) {
    final j = _map(raw);
    if (j == null) return null;
    final answers = <int, PosterSnipePlayerAnswer>{};
    final a = j['answers'];
    if (a is Map) {
      for (final e in a.entries) {
        final id = int.tryParse('${e.key}');
        final v = _map(e.value);
        if (id != null && v != null) {
          answers[id] = PosterSnipePlayerAnswer.fromJson(v);
        }
      }
    }
    return PosterSnipeReveal(
      roundIndex: j['round_index'] == null
          ? fallbackRound
          : _int(j['round_index']),
      correctOptionId: j['correct_option_id'],
      answers: answers,
      isFinalRound: _bool(j['is_final_round']),
    );
  }

  final int roundIndex;
  final Object? correctOptionId;
  final Map<int, PosterSnipePlayerAnswer> answers;
  final bool isFinalRound;
}

@immutable
class PosterSnipeSettlementPlayer {
  const PosterSnipeSettlementPlayer({
    this.score = 0,
    this.result = 'draw',
    this.eloBefore,
    this.eloAfter,
    this.eloDelta = 0,
    this.xpEarned = 0,
    this.coinsEarned = 0,
    this.livesRemaining,
    this.mark,
    this.cellsClaimed,
    this.passes,
    this.remainingClockMs,
  });

  factory PosterSnipeSettlementPlayer.fromJson(Map<String, dynamic> j) =>
      PosterSnipeSettlementPlayer(
        score: _int(j['score']),
        result: _str(j['result']) ?? 'draw',
        eloBefore: j['elo_before'] == null ? null : _int(j['elo_before']),
        eloAfter: j['elo_after'] == null ? null : _int(j['elo_after']),
        eloDelta: _int(j['elo_delta']),
        xpEarned: _int(j['xp_earned']),
        coinsEarned: _int(j['coins_earned']),
        livesRemaining: j['lives_remaining'] == null
            ? null
            : _int(j['lives_remaining']),
        mark: _str(j['mark']),
        cellsClaimed: j['cells_claimed'] == null
            ? null
            : _int(j['cells_claimed']),
        passes: j['passes'] == null ? null : _int(j['passes']),
        remainingClockMs: j['remaining_clock_ms'] == null
            ? null
            : _int(j['remaining_clock_ms']),
      );

  final int score;

  /// `win`, `loss` or `draw`.
  final String result;
  final int? eloBefore;
  final int? eloAfter;
  final int eloDelta;
  final int xpEarned;
  final int coinsEarned;

  /// Anime Chain only.
  final int? livesRemaining;

  /// Tic-Tac-Toe only: `X` or `O`, and squares owned at the end.
  final String? mark;
  final int? cellsClaimed;

  /// The Floor only: passes used and clock left when the match ended.
  final int? passes;
  final int? remainingClockMs;
}

@immutable
class PosterSnipeSettlement {
  const PosterSnipeSettlement({
    this.winnerProgressionId,
    this.isDraw = false,
    this.reason,
    this.matchRecordId,
    this.players = const {},
    this.winningLine,
  });

  static PosterSnipeSettlement? tryParse(Object? raw) {
    final j = _map(raw);
    if (j == null) return null;
    final players = <int, PosterSnipeSettlementPlayer>{};
    final p = j['players'];
    if (p is Map) {
      for (final e in p.entries) {
        final id = int.tryParse('${e.key}');
        final v = _map(e.value);
        if (id != null && v != null) {
          players[id] = PosterSnipeSettlementPlayer.fromJson(v);
        }
      }
    }
    return PosterSnipeSettlement(
      winnerProgressionId: j['winner_progression_id'] == null
          ? null
          : _int(j['winner_progression_id']),
      isDraw: _bool(j['is_draw']),
      reason: _str(j['reason']),
      matchRecordId: j['match_record_id'] == null
          ? null
          : _int(j['match_record_id']),
      players: players,
      winningLine: j['winning_line'] is List
          ? [for (final v in j['winning_line'] as List) _int(v)]
          : null,
    );
  }

  final int? winnerProgressionId;
  final bool isDraw;
  final String? reason;
  final int? matchRecordId;
  final Map<int, PosterSnipeSettlementPlayer> players;

  /// Tic-Tac-Toe only: the three winning square indexes.
  final List<int>? winningLine;

  bool get isForfeit => reason == 'forfeit';
}

@immutable
class PosterSnipeMatchState {
  const PosterSnipeMatchState({
    this.room,
    this.phase = PosterSnipePhase.countdown,
    this.currentRound = 0,
    this.totalRounds = 0,
    this.phaseStartedAt,
    this.phaseEndsAt,
    this.scores = const {},
    this.streaks = const {},
    this.activeRound,
    this.mySelectedOptionId,
    this.opponentLocked = false,
    this.lastReveal,
    this.settlement,
    this.serverClockOffsetMs = 0,
    this.loading = true,
    this.error,
    this.connection = ReverbConnectionState.disconnected,
  });

  final GameRoom? room;
  final String phase;

  /// Zero-based index of the round in play.
  final int currentRound;
  final int totalRounds;
  final DateTime? phaseStartedAt;
  final DateTime? phaseEndsAt;
  final Map<int, int> scores;
  final Map<int, int> streaks;
  final PosterSnipeRound? activeRound;
  final Object? mySelectedOptionId;
  final bool opponentLocked;
  final PosterSnipeReveal? lastReveal;
  final PosterSnipeSettlement? settlement;
  final int serverClockOffsetMs;
  final bool loading;
  final String? error;
  final ReverbConnectionState connection;

  bool get isFinished => phase == PosterSnipePhase.finished;

  int get myId => room?.myProgressionId ?? 0;

  int get nowMs =>
      DateTime.now().toUtc().millisecondsSinceEpoch + serverClockOffsetMs;

  /// Milliseconds until the phase ends on the server's clock; never negative.
  int get remainingMs {
    final end = phaseEndsAt;
    if (end == null) return 0;
    return (end.millisecondsSinceEpoch - nowMs).clamp(0, 1 << 30);
  }

  /// 0 at phase start, 1 at phase end, on the server's clock.
  double get phaseProgress {
    final start = phaseStartedAt;
    final end = phaseEndsAt;
    if (start == null || end == null) return 0;
    final total = end.millisecondsSinceEpoch - start.millisecondsSinceEpoch;
    if (total <= 0) return 1;
    return ((nowMs - start.millisecondsSinceEpoch) / total).clamp(0.0, 1.0);
  }

  PosterSnipeMatchState copyWith({
    GameRoom? room,
    String? phase,
    int? currentRound,
    int? totalRounds,
    DateTime? phaseStartedAt,
    DateTime? phaseEndsAt,
    Map<int, int>? scores,
    Map<int, int>? streaks,
    PosterSnipeRound? activeRound,
    Object? mySelectedOptionId,
    bool clearSelection = false,
    bool? opponentLocked,
    PosterSnipeReveal? lastReveal,
    bool clearReveal = false,
    PosterSnipeSettlement? settlement,
    int? serverClockOffsetMs,
    bool? loading,
    String? error,
    bool clearError = false,
    ReverbConnectionState? connection,
  }) => PosterSnipeMatchState(
    room: room ?? this.room,
    phase: phase ?? this.phase,
    currentRound: currentRound ?? this.currentRound,
    totalRounds: totalRounds ?? this.totalRounds,
    phaseStartedAt: phaseStartedAt ?? this.phaseStartedAt,
    phaseEndsAt: phaseEndsAt ?? this.phaseEndsAt,
    scores: scores ?? this.scores,
    streaks: streaks ?? this.streaks,
    activeRound: activeRound ?? this.activeRound,
    mySelectedOptionId: clearSelection
        ? null
        : (mySelectedOptionId ?? this.mySelectedOptionId),
    opponentLocked: opponentLocked ?? this.opponentLocked,
    lastReveal: clearReveal ? null : (lastReveal ?? this.lastReveal),
    settlement: settlement ?? this.settlement,
    serverClockOffsetMs: serverClockOffsetMs ?? this.serverClockOffsetMs,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    connection: connection ?? this.connection,
  );
}

/// Helpers that turn raw payloads into state fields.
abstract final class PosterSnipeParse {
  static Map<String, dynamic> body(Object? raw) => unwrapBody(raw);

  static DateTime? time(Object? v) => _time(v);

  static Map<int, int> intMap(Object? v) => _intMap(v);

  static int integer(Object? v) => _int(v);

  static bool boolean(Object? v) => _bool(v);

  static Map<String, dynamic>? map(Object? v) => _map(v);
}
