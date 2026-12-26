import 'package:flutter/foundation.dart';

import '../../data/reverb_client.dart';
import '../../domain/multiplayer_models.dart';
import '../../poster_snipe/domain/poster_snipe_models.dart';

/// Shared settlement; per-player `passes` and `remainingClockMs` ride on it.
typedef TheFloorSettlement = PosterSnipeSettlement;
typedef _P = PosterSnipeParse;

abstract final class TheFloorPhase {
  static const countdown = 'countdown';
  static const duelActive = 'duel_active';
  static const finished = 'finished';

  static bool isTimed(String p) => p == countdown || p == duelActive;
}

abstract final class TheFloorReason {
  static const clockExpired = 'clock_expired';
  static const deckExhausted = 'deck_exhausted';
  static const forfeit = 'forfeit';
}

abstract final class TheFloorOutcome {
  static const solved = 'solved';
  static const passed = 'passed';
}

String? _nonEmpty(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty ? null : s;
}

@immutable
class TheFloorCategory {
  const TheFloorCategory({required this.slug, required this.label});

  static TheFloorCategory? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    final label = _nonEmpty(j['label']) ?? _nonEmpty(j['slug']);
    if (label == null) return null;
    return TheFloorCategory(slug: _nonEmpty(j['slug']) ?? label, label: label);
  }

  final String slug;
  final String label;
}

@immutable
class TheFloorCurrentCard {
  const TheFloorCurrentCard({required this.index, required this.imageUrl});

  static TheFloorCurrentCard? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    return TheFloorCurrentCard(
      index: _P.integer(j['index']),
      imageUrl: _nonEmpty(j['image_url'] ?? j['poster_url']) ?? '',
    );
  }

  final int index;
  final String imageUrl;
}

@immutable
class TheFloorResolvedCard {
  const TheFloorResolvedCard({
    required this.index,
    required this.imageUrl,
    required this.displayTitle,
    required this.outcome,
    this.byProgressionId,
    this.elapsedMs,
  });

  static TheFloorResolvedCard? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    return TheFloorResolvedCard(
      index: _P.integer(j['index']),
      imageUrl: _nonEmpty(j['image_url'] ?? j['poster_url']) ?? '',
      displayTitle: (j['display_title'] ?? j['title'] ?? '').toString(),
      outcome: _nonEmpty(j['outcome']) ?? TheFloorOutcome.solved,
      byProgressionId: j['by_progression_id'] == null
          ? null
          : _P.integer(j['by_progression_id']),
      elapsedMs: j['elapsed_ms'] == null ? null : _P.integer(j['elapsed_ms']),
    );
  }

  final int index;
  final String imageUrl;
  final String displayTitle;

  /// `solved` or `passed`.
  final String outcome;
  final int? byProgressionId;
  final int? elapsedMs;

  bool get isSolved => outcome == TheFloorOutcome.solved;
}

@immutable
class TheFloorActionBanner {
  const TheFloorActionBanner({
    required this.type,
    required this.displayTitle,
    this.progressionId,
    this.penaltyMs = 0,
    this.elapsedMs,
  });

  static TheFloorActionBanner? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    final type = _nonEmpty(j['type']);
    if (type == null) return null;
    return TheFloorActionBanner(
      type: type,
      displayTitle: (j['display_title'] ?? j['title'] ?? '').toString(),
      progressionId: j['progression_id'] == null
          ? null
          : _P.integer(j['progression_id']),
      penaltyMs: _P.integer(j['penalty_ms']),
      elapsedMs: j['elapsed_ms'] == null ? null : _P.integer(j['elapsed_ms']),
    );
  }

  /// `solved` or `passed`.
  final String type;
  final String displayTitle;
  final int? progressionId;
  final int penaltyMs;
  final int? elapsedMs;

  bool get isSolved => type == TheFloorOutcome.solved;

  /// Identity used to show each action's pill once.
  String get key => '$type:$progressionId:$displayTitle:$elapsedMs';
}

@immutable
class TheFloorSuggestion {
  const TheFloorSuggestion({required this.animeId, required this.title});

  static TheFloorSuggestion? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    final title = (j['title'] ?? '').toString();
    if (title.isEmpty) return null;
    return TheFloorSuggestion(
      animeId: _P.integer(j['anime_id'] ?? j['id']),
      title: title,
    );
  }

  final int animeId;
  final String title;
}

@immutable
class TheFloorMatchState {
  const TheFloorMatchState({
    this.room,
    this.phase = TheFloorPhase.countdown,
    this.category,
    this.startingClockMs = 45000,
    this.passPenaltyMs = 3000,
    this.activeProgressionId,
    this.clocksMs = const {},
    this.scores = const {},
    this.passes = const {},
    this.streaks = const {},
    this.deckTotal = 0,
    this.currentCard,
    this.recentCards = const [],
    this.lastAction,
    this.lastResolvedCard,
    this.turnStartedAt,
    this.phaseStartedAt,
    this.phaseEndsAt,
    this.settlement,
    this.serverClockOffsetMs = 0,
    this.isSubmitting = false,
    this.isPassing = false,
    this.wrongGuessMessage,
    this.wrongGuessNonce = 0,
    this.passPenaltyFlashNonce = 0,
    this.suggestions = const [],
    this.loading = true,
    this.error,
    this.connection = ReverbConnectionState.disconnected,
  });

  final GameRoom? room;
  final String phase;
  final TheFloorCategory? category;
  final int startingClockMs;
  final int passPenaltyMs;
  final int? activeProgressionId;
  final Map<int, int> clocksMs;
  final Map<int, int> scores;
  final Map<int, int> passes;
  final Map<int, int> streaks;
  final int deckTotal;
  final TheFloorCurrentCard? currentCard;

  /// Newest first, unique by `index`.
  final List<TheFloorResolvedCard> recentCards;
  final TheFloorActionBanner? lastAction;
  final TheFloorResolvedCard? lastResolvedCard;
  final DateTime? turnStartedAt;
  final DateTime? phaseStartedAt;
  final DateTime? phaseEndsAt;
  final TheFloorSettlement? settlement;
  final int serverClockOffsetMs;
  final bool isSubmitting;
  final bool isPassing;
  final String? wrongGuessMessage;
  final int wrongGuessNonce;
  final int passPenaltyFlashNonce;
  final List<TheFloorSuggestion> suggestions;
  final bool loading;
  final String? error;
  final ReverbConnectionState connection;

  bool get isFinished => phase == TheFloorPhase.finished;
  bool get isDuel => phase == TheFloorPhase.duelActive;
  int get myId => room?.myProgressionId ?? 0;
  bool get isMyTurn => isDuel && activeProgressionId == myId;

  int get nowMs =>
      DateTime.now().toUtc().millisecondsSinceEpoch + serverClockOffsetMs;

  /// Milliseconds until the current phase ends on the server's clock.
  int get remainingMs {
    final end = phaseEndsAt;
    if (end == null) return 0;
    return (end.millisecondsSinceEpoch - nowMs).clamp(0, 1 << 30);
  }

  /// The clock to show for a player. Only the active player's clock runs
  /// (derived from `phaseEndsAt`); the other one stays frozen.
  int displayClockMs(int? id) {
    final frozen = clocksMs[id] ?? startingClockMs;
    if (!isDuel || id == null || id != activeProgressionId) return frozen;
    if (phaseEndsAt == null) return frozen;
    return remainingMs.clamp(0, startingClockMs);
  }

  TheFloorMatchState copyWith({
    GameRoom? room,
    String? phase,
    TheFloorCategory? category,
    int? startingClockMs,
    int? passPenaltyMs,
    int? activeProgressionId,
    bool clearActive = false,
    Map<int, int>? clocksMs,
    Map<int, int>? scores,
    Map<int, int>? passes,
    Map<int, int>? streaks,
    int? deckTotal,
    TheFloorCurrentCard? currentCard,
    List<TheFloorResolvedCard>? recentCards,
    TheFloorActionBanner? lastAction,
    bool clearAction = false,
    TheFloorResolvedCard? lastResolvedCard,
    DateTime? turnStartedAt,
    DateTime? phaseStartedAt,
    DateTime? phaseEndsAt,
    TheFloorSettlement? settlement,
    int? serverClockOffsetMs,
    bool? isSubmitting,
    bool? isPassing,
    String? wrongGuessMessage,
    bool clearWrongGuess = false,
    int? wrongGuessNonce,
    int? passPenaltyFlashNonce,
    List<TheFloorSuggestion>? suggestions,
    bool? loading,
    String? error,
    bool clearError = false,
    ReverbConnectionState? connection,
  }) => TheFloorMatchState(
    room: room ?? this.room,
    phase: phase ?? this.phase,
    category: category ?? this.category,
    startingClockMs: startingClockMs ?? this.startingClockMs,
    passPenaltyMs: passPenaltyMs ?? this.passPenaltyMs,
    activeProgressionId: clearActive
        ? null
        : (activeProgressionId ?? this.activeProgressionId),
    clocksMs: clocksMs ?? this.clocksMs,
    scores: scores ?? this.scores,
    passes: passes ?? this.passes,
    streaks: streaks ?? this.streaks,
    deckTotal: deckTotal ?? this.deckTotal,
    currentCard: currentCard ?? this.currentCard,
    recentCards: recentCards ?? this.recentCards,
    lastAction: clearAction ? null : (lastAction ?? this.lastAction),
    lastResolvedCard: lastResolvedCard ?? this.lastResolvedCard,
    turnStartedAt: turnStartedAt ?? this.turnStartedAt,
    phaseStartedAt: phaseStartedAt ?? this.phaseStartedAt,
    phaseEndsAt: phaseEndsAt ?? this.phaseEndsAt,
    settlement: settlement ?? this.settlement,
    serverClockOffsetMs: serverClockOffsetMs ?? this.serverClockOffsetMs,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    isPassing: isPassing ?? this.isPassing,
    wrongGuessMessage: clearWrongGuess
        ? null
        : (wrongGuessMessage ?? this.wrongGuessMessage),
    wrongGuessNonce: wrongGuessNonce ?? this.wrongGuessNonce,
    passPenaltyFlashNonce: passPenaltyFlashNonce ?? this.passPenaltyFlashNonce,
    suggestions: suggestions ?? this.suggestions,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    connection: connection ?? this.connection,
  );
}
