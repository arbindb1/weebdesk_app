import 'package:flutter/foundation.dart';

import '../../data/reverb_client.dart';
import '../../domain/multiplayer_models.dart';
import '../../poster_snipe/domain/poster_snipe_models.dart';

/// Settlement is shared with the other 1v1 modes; per-player `livesRemaining`
/// and the `lives_depleted | max_turns | forfeit` reason ride on it.
typedef AnimeChainSettlement = PosterSnipeSettlement;
typedef _P = PosterSnipeParse;

abstract final class AnimeChainPhase {
  static const countdown = 'countdown';
  static const turnActive = 'turn_active';
  static const finished = 'finished';

  static bool isTimed(String p) => p == countdown || p == turnActive;
}

abstract final class AnimeChainReason {
  static const livesDepleted = 'lives_depleted';
  static const maxTurns = 'max_turns';
  static const forfeit = 'forfeit';
}

String? _nonEmpty(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty ? null : s;
}

@immutable
class AnimeChainLink {
  const AnimeChainLink({
    required this.index,
    required this.animeId,
    required this.title,
    this.posterUrl,
    this.startLetter = '',
    this.endLetter = '',
    this.submittedByProgressionId,
    this.pointsEarned = 0,
    this.responseMs,
    this.isSeed = false,
  });

  static AnimeChainLink? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    return AnimeChainLink(
      index: _P.integer(j['index']),
      animeId: _P.integer(j['anime_id']),
      title: (j['title'] ?? '').toString(),
      posterUrl: _nonEmpty(j['poster_url']),
      startLetter: (j['start_letter'] ?? '').toString().toUpperCase(),
      endLetter: (j['end_letter'] ?? '').toString().toUpperCase(),
      submittedByProgressionId: j['submitted_by_progression_id'] == null
          ? null
          : _P.integer(j['submitted_by_progression_id']),
      pointsEarned: _P.integer(j['points_earned']),
      responseMs: j['response_ms'] == null
          ? null
          : _P.integer(j['response_ms']),
      isSeed: _P.boolean(j['is_seed']),
    );
  }

  final int index;
  final int animeId;
  final String title;
  final String? posterUrl;
  final String startLetter;
  final String endLetter;
  final int? submittedByProgressionId;
  final int pointsEarned;
  final int? responseMs;
  final bool isSeed;
}

@immutable
class AnimeChainSuggestion {
  const AnimeChainSuggestion({
    required this.animeId,
    required this.title,
    this.posterUrl,
  });

  static AnimeChainSuggestion? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    return AnimeChainSuggestion(
      animeId: _P.integer(j['anime_id'] ?? j['id']),
      title: (j['title'] ?? '').toString(),
      posterUrl: _nonEmpty(j['poster_url']),
    );
  }

  final int animeId;
  final String title;
  final String? posterUrl;
}

@immutable
class AnimeChainMatchState {
  const AnimeChainMatchState({
    this.room,
    this.phase = AnimeChainPhase.countdown,
    this.turnNumber = 0,
    this.maxTurns = 30,
    this.activeProgressionId,
    this.requiredLetter = '',
    this.turnDurationSeconds = 15,
    this.phaseStartedAt,
    this.phaseEndsAt,
    this.lives = const {},
    this.scores = const {},
    this.chain = const [],
    this.chainLength = 0,
    this.lastTimeoutBanner,
    this.settlement,
    this.serverClockOffsetMs = 0,
    this.isSubmitting = false,
    this.inlineError,
    this.inlineErrorCode,
    this.errorShakeNonce = 0,
    this.suggestions = const [],
    this.loading = true,
    this.error,
    this.connection = ReverbConnectionState.disconnected,
  });

  final GameRoom? room;
  final String phase;
  final int turnNumber;
  final int maxTurns;
  final int? activeProgressionId;
  final String requiredLetter;
  final int turnDurationSeconds;
  final DateTime? phaseStartedAt;
  final DateTime? phaseEndsAt;
  final Map<int, int> lives;
  final Map<int, int> scores;
  final List<AnimeChainLink> chain;
  final int chainLength;
  final String? lastTimeoutBanner;
  final AnimeChainSettlement? settlement;
  final int serverClockOffsetMs;
  final bool isSubmitting;
  final String? inlineError;
  final String? inlineErrorCode;
  final int errorShakeNonce;
  final List<AnimeChainSuggestion> suggestions;
  final bool loading;
  final String? error;
  final ReverbConnectionState connection;

  bool get isFinished => phase == AnimeChainPhase.finished;
  int get myId => room?.myProgressionId ?? 0;
  bool get isMyTurn =>
      phase == AnimeChainPhase.turnActive && activeProgressionId == myId;

  int get nowMs =>
      DateTime.now().toUtc().millisecondsSinceEpoch + serverClockOffsetMs;

  int get remainingMs {
    final end = phaseEndsAt;
    if (end == null) return 0;
    return (end.millisecondsSinceEpoch - nowMs).clamp(0, 1 << 30);
  }

  /// 0 at turn start, 1 at turn end, on the server's clock.
  double get phaseProgress {
    final start = phaseStartedAt;
    final end = phaseEndsAt;
    if (start == null || end == null) return 0;
    final total = end.millisecondsSinceEpoch - start.millisecondsSinceEpoch;
    if (total <= 0) return 1;
    return ((nowMs - start.millisecondsSinceEpoch) / total).clamp(0.0, 1.0);
  }

  AnimeChainMatchState copyWith({
    GameRoom? room,
    String? phase,
    int? turnNumber,
    int? maxTurns,
    int? activeProgressionId,
    String? requiredLetter,
    int? turnDurationSeconds,
    DateTime? phaseStartedAt,
    DateTime? phaseEndsAt,
    Map<int, int>? lives,
    Map<int, int>? scores,
    List<AnimeChainLink>? chain,
    int? chainLength,
    String? lastTimeoutBanner,
    bool clearBanner = false,
    AnimeChainSettlement? settlement,
    int? serverClockOffsetMs,
    bool? isSubmitting,
    String? inlineError,
    String? inlineErrorCode,
    bool clearInlineError = false,
    int? errorShakeNonce,
    List<AnimeChainSuggestion>? suggestions,
    bool? loading,
    String? error,
    bool clearError = false,
    ReverbConnectionState? connection,
  }) => AnimeChainMatchState(
    room: room ?? this.room,
    phase: phase ?? this.phase,
    turnNumber: turnNumber ?? this.turnNumber,
    maxTurns: maxTurns ?? this.maxTurns,
    activeProgressionId: activeProgressionId ?? this.activeProgressionId,
    requiredLetter: requiredLetter ?? this.requiredLetter,
    turnDurationSeconds: turnDurationSeconds ?? this.turnDurationSeconds,
    phaseStartedAt: phaseStartedAt ?? this.phaseStartedAt,
    phaseEndsAt: phaseEndsAt ?? this.phaseEndsAt,
    lives: lives ?? this.lives,
    scores: scores ?? this.scores,
    chain: chain ?? this.chain,
    chainLength: chainLength ?? this.chainLength,
    lastTimeoutBanner: clearBanner
        ? null
        : (lastTimeoutBanner ?? this.lastTimeoutBanner),
    settlement: settlement ?? this.settlement,
    serverClockOffsetMs: serverClockOffsetMs ?? this.serverClockOffsetMs,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    inlineError: clearInlineError ? null : (inlineError ?? this.inlineError),
    inlineErrorCode: clearInlineError
        ? null
        : (inlineErrorCode ?? this.inlineErrorCode),
    errorShakeNonce: errorShakeNonce ?? this.errorShakeNonce,
    suggestions: suggestions ?? this.suggestions,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    connection: connection ?? this.connection,
  );
}
