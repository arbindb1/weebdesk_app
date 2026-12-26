import 'package:flutter/foundation.dart';

import '../../data/reverb_client.dart';
import '../../domain/multiplayer_models.dart';
import '../../poster_snipe/domain/poster_snipe_models.dart';

/// Settlement is shared with the other 1v1 modes; per-player `mark` and
/// `cellsClaimed`, plus `winningLine`, ride on it.
typedef TicTacToeSettlement = PosterSnipeSettlement;
typedef _P = PosterSnipeParse;

abstract final class TicTacToePhase {
  static const countdown = 'countdown';
  static const turnActive = 'turn_active';
  static const finished = 'finished';

  static bool isTimed(String p) => p == countdown || p == turnActive;
}

abstract final class TicTacToeReason {
  static const threeInARow = 'three_in_a_row';
  static const boardFull = 'board_full';
  static const afkTimeout = 'afk_timeout';
  static const forfeit = 'forfeit';
}

abstract final class TicTacToeActionType {
  static const claimed = 'claimed';
  static const wrongGuess = 'wrong_guess';
  static const timeout = 'timeout';
}

String? _nonEmpty(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty ? null : s;
}

@immutable
class TicTacToeCriterion {
  const TicTacToeCriterion({
    required this.id,
    required this.type,
    required this.value,
    required this.label,
    required this.shortLabel,
  });

  static TicTacToeCriterion? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    final label = (j['label'] ?? j['value'] ?? '').toString();
    return TicTacToeCriterion(
      id: (j['id'] ?? '').toString(),
      type: (j['type'] ?? '').toString(),
      value: (j['value'] ?? '').toString(),
      label: label,
      shortLabel: _nonEmpty(j['short_label']) ?? label,
    );
  }

  static List<TicTacToeCriterion> parseList(Object? raw) => [
    if (raw is List)
      for (final e in raw) ?tryParse(e),
  ];

  final String id;
  final String type;
  final String value;
  final String label;
  final String shortLabel;
}

@immutable
class TicTacToeCell {
  const TicTacToeCell({
    required this.ownerProgressionId,
    required this.mark,
    required this.animeId,
    required this.title,
    this.posterUrl,
    this.claimedAtTurn = 0,
  });

  static TicTacToeCell? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    return TicTacToeCell(
      ownerProgressionId: _P.integer(j['owner_progression_id']),
      mark: (j['mark'] ?? 'X').toString().toUpperCase(),
      animeId: _P.integer(j['anime_id']),
      title: (j['title'] ?? '').toString(),
      posterUrl: _nonEmpty(j['poster_url']),
      claimedAtTurn: _P.integer(j['claimed_at_turn']),
    );
  }

  static List<TicTacToeCell?> parseBoard(Object? raw) {
    final out = <TicTacToeCell?>[
      if (raw is List) for (final e in raw) tryParse(e),
    ];
    while (out.length < 9) {
      out.add(null);
    }
    return out.take(9).toList(growable: false);
  }

  final int ownerProgressionId;

  /// `X` or `O`.
  final String mark;
  final int animeId;
  final String title;
  final String? posterUrl;
  final int claimedAtTurn;
}

@immutable
class TicTacToeActionBanner {
  const TicTacToeActionBanner({
    required this.type,
    this.progressionId,
    this.cellIndex,
    this.animeTitle,
    this.message = '',
  });

  static TicTacToeActionBanner? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    return TicTacToeActionBanner(
      type: (j['type'] ?? '').toString(),
      progressionId: j['progression_id'] == null
          ? null
          : _P.integer(j['progression_id']),
      cellIndex: j['cell_index'] == null ? null : _P.integer(j['cell_index']),
      animeTitle: _nonEmpty(j['anime_title']),
      message: (j['message'] ?? '').toString(),
    );
  }

  /// `claimed`, `wrong_guess` or `timeout`.
  final String type;
  final int? progressionId;
  final int? cellIndex;
  final String? animeTitle;
  final String message;
}

@immutable
class TicTacToeSuggestion {
  const TicTacToeSuggestion({
    required this.animeId,
    required this.title,
    this.posterUrl,
  });

  static TicTacToeSuggestion? tryParse(Object? raw) {
    final j = _P.map(raw);
    if (j == null) return null;
    return TicTacToeSuggestion(
      animeId: _P.integer(j['anime_id'] ?? j['id']),
      title: (j['title'] ?? '').toString(),
      posterUrl: _nonEmpty(j['poster_url']),
    );
  }

  final int animeId;
  final String title;
  final String? posterUrl;
}

/// Outcome of [TicTacToeMatchController.submitMove].
@immutable
class TicTacToeMoveResult {
  const TicTacToeMoveResult({
    this.accepted = false,
    this.softErrorMessage,
    this.softErrorCode,
    this.turnEnded = false,
  });

  /// The anime fit the square and it was claimed.
  final bool accepted;

  /// 422: the turn keeps running; show this inside the picker.
  final String? softErrorMessage;

  /// `CELL_OCCUPIED`, `ALREADY_USED` or `NOT_FOUND`.
  final String? softErrorCode;

  /// The turn is over (claimed, wrong guess or a timeout race).
  final bool turnEnded;

  bool get isSoftError => softErrorMessage != null;
}

@immutable
class TicTacToeMatchState {
  const TicTacToeMatchState({
    this.room,
    this.phase = TicTacToePhase.countdown,
    this.turnNumber = 0,
    this.turnDurationSeconds = 25,
    this.activeProgressionId,
    this.marks = const {},
    this.rows = const [],
    this.cols = const [],
    this.board = const [
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      null,
    ],
    this.usedAnimeIds = const [],
    this.winningLine,
    this.scores = const {},
    this.consecutiveTimeouts = const {},
    this.lastAction,
    this.phaseStartedAt,
    this.phaseEndsAt,
    this.settlement,
    this.serverClockOffsetMs = 0,
    this.isSubmitting = false,
    this.missedCellIndex,
    this.missedCellNonce = 0,
    this.suggestions = const [],
    this.loading = true,
    this.error,
    this.connection = ReverbConnectionState.disconnected,
  });

  final GameRoom? room;
  final String phase;
  final int turnNumber;
  final int turnDurationSeconds;
  final int? activeProgressionId;

  /// Progression id → `X` | `O`.
  final Map<int, String> marks;
  final List<TicTacToeCriterion> rows;
  final List<TicTacToeCriterion> cols;
  final List<TicTacToeCell?> board;
  final List<int> usedAnimeIds;
  final List<int>? winningLine;
  final Map<int, int> scores;
  final Map<int, int> consecutiveTimeouts;
  final TicTacToeActionBanner? lastAction;
  final DateTime? phaseStartedAt;
  final DateTime? phaseEndsAt;
  final TicTacToeSettlement? settlement;
  final int serverClockOffsetMs;
  final bool isSubmitting;

  /// Square to flash red after a wrong guess; replay keyed on the nonce.
  final int? missedCellIndex;
  final int missedCellNonce;
  final List<TicTacToeSuggestion> suggestions;
  final bool loading;
  final String? error;
  final ReverbConnectionState connection;

  bool get isFinished => phase == TicTacToePhase.finished;
  int get myId => room?.myProgressionId ?? 0;
  bool get isMyTurn =>
      phase == TicTacToePhase.turnActive && activeProgressionId == myId;
  bool get hasGrid => rows.length == 3 && cols.length == 3;

  String? markOf(int? id) => marks[id];

  int cellsOf(int? id) =>
      board.where((c) => c != null && c.ownerProgressionId == id).length;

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

  TicTacToeMatchState copyWith({
    GameRoom? room,
    String? phase,
    int? turnNumber,
    int? turnDurationSeconds,
    int? activeProgressionId,
    Map<int, String>? marks,
    List<TicTacToeCriterion>? rows,
    List<TicTacToeCriterion>? cols,
    List<TicTacToeCell?>? board,
    List<int>? usedAnimeIds,
    List<int>? winningLine,
    Map<int, int>? scores,
    Map<int, int>? consecutiveTimeouts,
    TicTacToeActionBanner? lastAction,
    DateTime? phaseStartedAt,
    DateTime? phaseEndsAt,
    TicTacToeSettlement? settlement,
    int? serverClockOffsetMs,
    bool? isSubmitting,
    int? missedCellIndex,
    int? missedCellNonce,
    List<TicTacToeSuggestion>? suggestions,
    bool? loading,
    String? error,
    bool clearError = false,
    ReverbConnectionState? connection,
  }) => TicTacToeMatchState(
    room: room ?? this.room,
    phase: phase ?? this.phase,
    turnNumber: turnNumber ?? this.turnNumber,
    turnDurationSeconds: turnDurationSeconds ?? this.turnDurationSeconds,
    activeProgressionId: activeProgressionId ?? this.activeProgressionId,
    marks: marks ?? this.marks,
    rows: rows ?? this.rows,
    cols: cols ?? this.cols,
    board: board ?? this.board,
    usedAnimeIds: usedAnimeIds ?? this.usedAnimeIds,
    winningLine: winningLine ?? this.winningLine,
    scores: scores ?? this.scores,
    consecutiveTimeouts: consecutiveTimeouts ?? this.consecutiveTimeouts,
    lastAction: lastAction ?? this.lastAction,
    phaseStartedAt: phaseStartedAt ?? this.phaseStartedAt,
    phaseEndsAt: phaseEndsAt ?? this.phaseEndsAt,
    settlement: settlement ?? this.settlement,
    serverClockOffsetMs: serverClockOffsetMs ?? this.serverClockOffsetMs,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    missedCellIndex: missedCellIndex ?? this.missedCellIndex,
    missedCellNonce: missedCellNonce ?? this.missedCellNonce,
    suggestions: suggestions ?? this.suggestions,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    connection: connection ?? this.connection,
  );
}
