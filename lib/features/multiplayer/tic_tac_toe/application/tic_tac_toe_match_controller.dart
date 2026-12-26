import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error.dart';
import '../../../leagues/application/league_controller.dart';
import '../../../matches/application/match_providers.dart';
import '../../../progression/application/progression_controller.dart';
import '../../application/reverb_providers.dart';
import '../../data/multiplayer_repository.dart';
import '../../data/reverb_client.dart';
import '../../poster_snipe/domain/poster_snipe_models.dart';
import '../data/tic_tac_toe_pvp_repository.dart';
import '../domain/tic_tac_toe_models.dart';

typedef _Json = Map<String, dynamic>;
typedef _P = PosterSnipeParse;

class TicTacToeMatchController
    extends AutoDisposeFamilyNotifier<TicTacToeMatchState, String> {
  static const Duration _uiTick = Duration(milliseconds: 100);
  static const Duration _debounce = Duration(milliseconds: 180);
  static const int _tickGraceMs = 150;
  static const int _tickRetryMs = 600;

  late TicTacToePvpRepository _repo;
  late MultiplayerRepository _roomRepo;
  late ReverbClient _client;

  StreamSubscription<ReverbEvent>? _eventSub;
  StreamSubscription<ReverbConnectionState>? _stateSub;
  Timer? _ticker;
  Timer? _searchTimer;
  String? _channel;
  bool _dropped = false;
  bool _disposed = false;
  bool _settled = false;

  bool _tickInFlight = false;
  String? _tickedKey;
  bool _tickRetried = false;
  int _lastTickAtMs = 0;

  int _searchSeq = 0;

  /// Turn number a red flash was already played for (HTTP reply and the
  /// WebSocket event describe the same miss).
  int _flashedTurn = -1;

  String get _code => arg;

  @override
  TicTacToeMatchState build(String code) {
    _repo = ref.watch(ticTacToePvpRepositoryProvider);
    _roomRepo = ref.watch(multiplayerRepositoryProvider);
    _client = ref.watch(reverbClientProvider);
    ref.onDispose(() {
      _disposed = true;
      _stopTimers();
      _searchTimer?.cancel();
      _detach();
    });
    Future.microtask(_init);
    return TicTacToeMatchState(connection: _client.state);
  }

  // ---- Setup ---------------------------------------------------------------

  Future<void> _init() async {
    try {
      final room = await _roomRepo.getRoom(_code);
      if (_disposed) return;
      state = state.copyWith(room: room);
      await _attach(room.wsChannel);
      await _fetch(initial: true);
    } catch (e) {
      if (_disposed) return;
      state = state.copyWith(loading: false, error: apiErrorMessage(e));
    }
  }

  Future<void> retry() async {
    state = state.copyWith(loading: true, clearError: true);
    _detach();
    await _init();
  }

  Future<void> _attach(String channel) async {
    _channel = channel;
    _eventSub = _client.events.listen(_onEvent);
    _stateSub = _client.states.listen(_onConnection);
    await _client.subscribePrivate(channel);
  }

  void _detach() {
    _eventSub?.cancel();
    _stateSub?.cancel();
    _eventSub = null;
    _stateSub = null;
    final c = _channel;
    _channel = null;
    if (c != null) _client.unsubscribe(c);
  }

  void _stopTimers() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _onConnection(ReverbConnectionState s) {
    if (_disposed) return;
    if (s == ReverbConnectionState.reconnecting) _dropped = true;
    if (s == ReverbConnectionState.connected && _dropped) {
      _dropped = false;
      unawaited(_fetch());
    }
    state = state.copyWith(connection: s);
  }

  Future<void> _fetch({bool initial = false}) async {
    try {
      final json = await _repo.fetchTicTacToeState(_code);
      if (_disposed) return;
      _merge(json);
      state = state.copyWith(loading: false, clearError: true);
    } catch (e) {
      if (_disposed) return;
      if (initial) {
        state = state.copyWith(loading: false, error: apiErrorMessage(e));
      } else {
        debugPrint('Tic-Tac-Toe resync failed: $e');
      }
    }
  }

  // ---- Clock ---------------------------------------------------------------

  void _syncClock(_Json j) {
    final now = _P.time(j['server_now']);
    if (now == null) return;
    state = state.copyWith(
      serverClockOffsetMs:
          now.millisecondsSinceEpoch -
          DateTime.now().toUtc().millisecondsSinceEpoch,
    );
  }

  // ---- Merge ---------------------------------------------------------------

  static Map<int, String> _markMap(Object? v) => {
    if (v is Map)
      for (final e in v.entries)
        ?int.tryParse('${e.key}'): '${e.value}'.toUpperCase(),
  };

  /// Adopts any payload (HTTP snapshot or live event). Missing fields keep
  /// their current value, so a partial event never wipes the board.
  void _merge(_Json j, {String? phase}) {
    _syncClock(j);
    final prev = state;
    final active = j['active_progression_id'] == null
        ? prev.activeProgressionId
        : _P.integer(j['active_progression_id']);
    final rows = TicTacToeCriterion.parseList(j['rows']);
    final cols = TicTacToeCriterion.parseList(j['cols']);
    final used = j['used_anime_ids'];
    final line = j['winning_line'];
    state = state.copyWith(
      phase: phase ?? j['phase'] as String?,
      turnNumber: j['turn_number'] == null
          ? null
          : _P.integer(j['turn_number']),
      turnDurationSeconds: j['turn_duration_seconds'] == null
          ? null
          : _P.integer(j['turn_duration_seconds']),
      activeProgressionId: active,
      marks: j['marks'] is Map ? _markMap(j['marks']) : null,
      rows: rows.length == 3 ? rows : null,
      cols: cols.length == 3 ? cols : null,
      board: j['board'] is List ? TicTacToeCell.parseBoard(j['board']) : null,
      usedAnimeIds: used is List ? [for (final v in used) _P.integer(v)] : null,
      winningLine: line is List ? [for (final v in line) _P.integer(v)] : null,
      scores: j['scores'] is Map ? _P.intMap(j['scores']) : null,
      consecutiveTimeouts: j['consecutive_timeouts'] is Map
          ? _P.intMap(j['consecutive_timeouts'])
          : null,
      lastAction: TicTacToeActionBanner.tryParse(j['last_action']),
      phaseStartedAt: _P.time(j['phase_started_at']),
      phaseEndsAt: _P.time(j['phase_ends_at']),
      settlement: TicTacToeSettlement.tryParse(j['settlement']),
      loading: false,
    );
    // A new turn invalidates anything typed or suggested for the old one.
    if (state.activeProgressionId != prev.activeProgressionId ||
        state.turnNumber != prev.turnNumber) {
      _searchSeq++;
      _searchTimer?.cancel();
      state = state.copyWith(suggestions: const []);
    }
    _afterPhaseChange();
  }

  /// Plays the red flash once per missed turn.
  void _flashMiss(int cellIndex) {
    if (_flashedTurn == state.turnNumber) return;
    _flashedTurn = state.turnNumber;
    state = state.copyWith(
      missedCellIndex: cellIndex,
      missedCellNonce: state.missedCellNonce + 1,
    );
  }

  // ---- Live events ---------------------------------------------------------

  void _onEvent(ReverbEvent e) {
    if (_disposed || e.channel != _channel) return;
    final data = e.data;
    switch (e.event.startsWith('.') ? e.event.substring(1) : e.event) {
      case 'ttt.turn_started':
        _merge(data, phase: TicTacToePhase.turnActive);
      case 'ttt.cell_claimed':
        _merge(data, phase: TicTacToePhase.turnActive);
        HapticFeedback.lightImpact();
      case 'ttt.turn_missed':
        _onTurnMissed(data);
      case 'ttt.finished':
        _merge(data, phase: TicTacToePhase.finished);
    }
  }

  void _onTurnMissed(_Json d) {
    _merge(d, phase: TicTacToePhase.turnActive);
    final cell = d['cell_index'];
    if (d['reason'] == 'wrong_guess' && cell != null) {
      _flashMiss(_P.integer(cell));
    }
    HapticFeedback.mediumImpact();
  }

  // ---- Phase / ticker ------------------------------------------------------

  void _afterPhaseChange() {
    if (state.isFinished) {
      _stopTimers();
      _searchTimer?.cancel();
      state = state.copyWith(suggestions: const [], isSubmitting: false);
      _settleOnce();
      return;
    }
    if (TicTacToePhase.isTimed(state.phase)) {
      _ticker ??= Timer.periodic(_uiTick, (_) => _maybeTick());
    }
  }

  /// Rewards and Elo changed on the server: refresh everything showing them.
  void _settleOnce() {
    if (_settled) return;
    _settled = true;
    ref.invalidate(progressionControllerProvider);
    ref.invalidate(matchStatsProvider);
    ref.invalidate(matchHistoryProvider);
    ref.invalidate(globalEloLeaderboardProvider);
    ref.invalidate(leagueControllerProvider);
    ref.invalidate(leagueHistoryProvider);
  }

  String get _phaseKey => '${state.phase}:${state.turnNumber}';

  /// Idempotent: the server resolves the turn only once it has really ended.
  void _maybeTick() {
    if (_disposed || _tickInFlight) return;
    final s = state;
    final end = s.phaseEndsAt;
    if (!TicTacToePhase.isTimed(s.phase) || end == null) return;
    if (s.nowMs <= end.millisecondsSinceEpoch + _tickGraceMs) return;

    final key = _phaseKey;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_tickedKey == key) {
      if (_tickRetried || now - _lastTickAtMs < _tickRetryMs) return;
      _tickRetried = true;
    } else {
      _tickedKey = key;
      _tickRetried = false;
    }
    _lastTickAtMs = now;
    unawaited(_tick());
  }

  Future<void> _tick() async {
    _tickInFlight = true;
    try {
      final json = await _repo.tickTicTacToe(_code);
      if (!_disposed) _merge(json);
    } catch (e) {
      debugPrint('Tic-Tac-Toe tick failed: $e');
    } finally {
      _tickInFlight = false;
    }
  }

  // ---- Autocomplete --------------------------------------------------------

  /// Debounced (180ms). Stale, out-of-order responses are ignored.
  void searchSuggestions(String query) {
    _searchTimer?.cancel();
    final q = query.trim();
    final seq = ++_searchSeq;
    if (q.length < 2) {
      if (state.suggestions.isNotEmpty) {
        state = state.copyWith(suggestions: const []);
      }
      return;
    }
    _searchTimer = Timer(_debounce, () async {
      try {
        final list = await _repo.suggestTicTacToeTitles(_code, q);
        if (_disposed || seq != _searchSeq || !state.isMyTurn) return;
        state = state.copyWith(suggestions: list);
      } catch (e) {
        debugPrint('Tic-Tac-Toe suggest failed: $e');
      }
    });
  }

  void clearSuggestions() {
    _searchSeq++;
    _searchTimer?.cancel();
    if (state.suggestions.isNotEmpty) {
      state = state.copyWith(suggestions: const []);
    }
  }

  // ---- Player actions ------------------------------------------------------

  /// 200 ends the turn (claimed or wrong guess); 422 is a soft error that
  /// leaves the turn running; 409 resyncs and ends the turn.
  Future<TicTacToeMoveResult> submitMove({
    required int cellIndex,
    int? animeId,
    String? title,
  }) async {
    final s = state;
    if (s.isSubmitting || !s.isMyTurn) {
      return const TicTacToeMoveResult(turnEnded: true);
    }
    if (animeId == null && (title == null || title.trim().isEmpty)) {
      return const TicTacToeMoveResult();
    }
    _searchSeq++;
    _searchTimer?.cancel();
    state = s.copyWith(isSubmitting: true, suggestions: const []);
    try {
      final json = await _repo.submitTicTacToeMove(
        _code,
        cellIndex: cellIndex,
        animeId: animeId,
        title: title?.trim(),
      );
      if (_disposed) return const TicTacToeMoveResult(turnEnded: true);
      final accepted = _P.boolean(json['accepted']);
      final st = _P.map(json['state']) ?? json;
      _merge(st);
      state = state.copyWith(isSubmitting: false);
      if (accepted) {
        HapticFeedback.lightImpact();
      } else if (state.lastAction?.type == TicTacToeActionType.wrongGuess) {
        _flashMiss(cellIndex);
        HapticFeedback.vibrate();
      }
      return TicTacToeMoveResult(accepted: accepted, turnEnded: true);
    } on DioException catch (e) {
      if (_disposed) return const TicTacToeMoveResult(turnEnded: true);
      if (e.response?.statusCode == 422) {
        state = state.copyWith(isSubmitting: false);
        HapticFeedback.vibrate();
        return _softError(e);
      }
      // 409 / late submit: the server already moved on; adopt its state.
      state = state.copyWith(isSubmitting: false);
      await _fetch();
      return const TicTacToeMoveResult(turnEnded: true);
    } catch (e) {
      if (_disposed) return const TicTacToeMoveResult(turnEnded: true);
      debugPrint('Tic-Tac-Toe move failed: $e');
      state = state.copyWith(isSubmitting: false);
      await _fetch();
      return const TicTacToeMoveResult(turnEnded: true);
    }
  }

  TicTacToeMoveResult _softError(DioException e) {
    final data = e.response?.data;
    String? code;
    var message = apiErrorMessage(e);
    if (data is Map) {
      code = (data['error_code'] ?? data['code'] ?? data['error'])?.toString();
      if (data['message'] is String) message = data['message'] as String;
    }
    return TicTacToeMoveResult(
      softErrorMessage: message,
      softErrorCode: code ?? 'INVALID',
    );
  }

  /// Returns true once the server accepted the forfeit.
  Future<bool> forfeit() async {
    try {
      final json = await _repo.forfeitTicTacToe(_code);
      if (_disposed) return true;
      _merge(json);
      return true;
    } catch (e) {
      debugPrint('Tic-Tac-Toe forfeit failed: $e');
      await _fetch();
      return state.isFinished;
    }
  }
}

final ticTacToeMatchControllerProvider = NotifierProvider.autoDispose
    .family<TicTacToeMatchController, TicTacToeMatchState, String>(
      TicTacToeMatchController.new,
    );
