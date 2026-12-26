import 'package:flutter/foundation.dart';

import '../../data/reverb_client.dart';
import '../../domain/multiplayer_models.dart';
import '../../poster_snipe/domain/poster_snipe_models.dart';

/// Phase names and parsing helpers are shared with Poster Snipe: the backend
/// uses the same room-match state machine and settlement payload.
typedef AnimeBlitzPhase = PosterSnipePhase;
typedef AnimeBlitzSettlement = PosterSnipeSettlement;
typedef AnimeBlitzSettlementPlayer = PosterSnipeSettlementPlayer;
typedef _P = PosterSnipeParse;

@immutable
class AnimeBlitzOption {
  const AnimeBlitzOption({required this.id, required this.label});

  factory AnimeBlitzOption.fromJson(Map<String, dynamic> j) => AnimeBlitzOption(
    id: j['id'] ?? j['option_id'],
    label: (j['label'] ?? j['title'] ?? '—').toString(),
  );

  /// Opaque: ints or strings.
  final Object? id;
  final String label;
}

@immutable
class AnimeBlitzRound {
  const AnimeBlitzRound({
    required this.index,
    this.category = '',
    this.prompt = '',
    this.badgeLabel = '',
    this.imageUrl,
    this.isDoublePoints = false,
    this.options = const [],
  });

  static AnimeBlitzRound? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    final opts = j['options'];
    final img = j['image_url']?.toString();
    return AnimeBlitzRound(
      index: _P.integer(j['index'] ?? j['round_index']),
      category: (j['category'] ?? '').toString(),
      prompt: (j['prompt'] ?? '').toString(),
      badgeLabel: (j['badge_label'] ?? j['category'] ?? '').toString(),
      imageUrl: img == null || img.isEmpty ? null : img,
      isDoublePoints: _P.boolean(j['is_double_points']),
      options: [
        if (opts is List)
          for (final o in opts)
            if (o is Map)
              AnimeBlitzOption.fromJson(Map<String, dynamic>.from(o)),
      ],
    );
  }

  final int index;
  final String category;
  final String prompt;
  final String badgeLabel;
  final String? imageUrl;
  final bool isDoublePoints;
  final List<AnimeBlitzOption> options;
}

@immutable
class AnimeBlitzPlayerAnswer {
  const AnimeBlitzPlayerAnswer({
    this.optionId,
    this.isCorrect = false,
    this.responseMs,
    this.isFirstStrike = false,
    this.pointsEarned = 0,
    this.streakBonus = 0,
  });

  factory AnimeBlitzPlayerAnswer.fromJson(Map<String, dynamic> j) =>
      AnimeBlitzPlayerAnswer(
        optionId: j['option_id'],
        isCorrect: _P.boolean(j['is_correct']),
        responseMs: j['response_ms'] == null
            ? null
            : _P.integer(j['response_ms']),
        isFirstStrike: _P.boolean(j['is_first_strike']),
        pointsEarned: _P.integer(j['points_earned']),
        streakBonus: _P.integer(j['streak_bonus']),
      );

  /// Null when the player timed out.
  final Object? optionId;
  final bool isCorrect;
  final int? responseMs;
  final bool isFirstStrike;
  final int pointsEarned;
  final int streakBonus;

  bool get answered => optionId != null;
}

@immutable
class AnimeBlitzReveal {
  const AnimeBlitzReveal({
    required this.roundIndex,
    required this.correctOptionId,
    this.firstStrikeProgressionId,
    this.answers = const {},
    this.isFinalRound = false,
  });

  static AnimeBlitzReveal? tryParse(Object? raw, {int fallbackRound = 0}) {
    final j = _P.map(raw);
    if (j == null) return null;
    final answers = <int, AnimeBlitzPlayerAnswer>{};
    final a = j['answers'];
    if (a is Map) {
      for (final e in a.entries) {
        final id = int.tryParse('${e.key}');
        final v = _P.map(e.value);
        if (id != null && v != null) {
          answers[id] = AnimeBlitzPlayerAnswer.fromJson(v);
        }
      }
    }
    return AnimeBlitzReveal(
      roundIndex: j['round_index'] == null
          ? fallbackRound
          : _P.integer(j['round_index']),
      correctOptionId: j['correct_option_id'],
      firstStrikeProgressionId: j['first_strike_progression_id'] == null
          ? null
          : _P.integer(j['first_strike_progression_id']),
      answers: answers,
      isFinalRound: _P.boolean(j['is_final_round']),
    );
  }

  final int roundIndex;
  final Object? correctOptionId;
  final int? firstStrikeProgressionId;
  final Map<int, AnimeBlitzPlayerAnswer> answers;
  final bool isFinalRound;
}

@immutable
class AnimeBlitzMatchState {
  const AnimeBlitzMatchState({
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
  final AnimeBlitzRound? activeRound;
  final Object? mySelectedOptionId;
  final bool opponentLocked;
  final AnimeBlitzReveal? lastReveal;
  final AnimeBlitzSettlement? settlement;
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

  AnimeBlitzMatchState copyWith({
    GameRoom? room,
    String? phase,
    int? currentRound,
    int? totalRounds,
    DateTime? phaseStartedAt,
    DateTime? phaseEndsAt,
    Map<int, int>? scores,
    Map<int, int>? streaks,
    AnimeBlitzRound? activeRound,
    Object? mySelectedOptionId,
    bool clearSelection = false,
    bool? opponentLocked,
    AnimeBlitzReveal? lastReveal,
    bool clearReveal = false,
    AnimeBlitzSettlement? settlement,
    int? serverClockOffsetMs,
    bool? loading,
    String? error,
    bool clearError = false,
    ReverbConnectionState? connection,
  }) => AnimeBlitzMatchState(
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
