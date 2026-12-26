import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../leagues/application/league_controller.dart';
import '../../../matches/application/match_providers.dart';
import '../../../progression/application/progression_controller.dart';
import '../../../../core/network/api_error.dart';
import '../../application/reverb_providers.dart';
import '../../data/multiplayer_repository.dart';
import '../../data/reverb_client.dart';
import '../data/poster_snipe_pvp_repository.dart';
import '../domain/poster_snipe_models.dart';

typedef _Json = Map<String, dynamic>;

class PosterSnipeMatchController
    extends AutoDisposeFamilyNotifier<PosterSnipeMatchState, String> {
  static const Duration _uiTick = Duration(milliseconds: 100);
  static const int _tickGraceMs = 150;
  static const int _tickRetryMs = 600;

  late PosterSnipePvpRepository _repo;
  late MultiplayerRepository _roomRepo;
  late ReverbClient _client;

  StreamSubscription<ReverbEvent>? _eventSub;
  StreamSubscription<ReverbConnectionState>? _stateSub;
  Timer? _ticker;
  String? _channel;
  bool _dropped = false;
  bool _disposed = false;
  bool _settled = false;

  bool _tickInFlight = false;
  String? _tickedKey;
  bool _tickRetried = false;
  int _lastTickAtMs = 0;

  String get _code => arg;

  @override
  PosterSnipeMatchState build(String code) {
    _repo = ref.watch(posterSnipePvpRepositoryProvider);
    _roomRepo = ref.watch(multiplayerRepositoryProvider);
    _client = ref.watch(reverbClientProvider);
    ref.onDispose(() {
      _disposed = true;
      _stopTimers();
      _detach();
    });
    Future.microtask(_init);
    return PosterSnipeMatchState(connection: _client.state);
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
      final json = await _repo.fetchPosterSnipeState(_code);
      if (_disposed) return;
      _applyState(json);
      state = state.copyWith(loading: false, clearError: true);
    } catch (e) {
      if (_disposed) return;
      if (initial) {
        state = state.copyWith(loading: false, error: apiErrorMessage(e));
      } else {
        debugPrint('Poster Snipe resync failed: $e');
      }
    }
  }

  // ---- Clock ---------------------------------------------------------------

  void _syncClock(_Json j) {
    final now = PosterSnipeParse.time(j['server_now']);
    if (now == null) return;
    final offset =
        now.millisecondsSinceEpoch -
        DateTime.now().toUtc().millisecondsSinceEpoch;
    state = state.copyWith(serverClockOffsetMs: offset);
  }

  // ---- State payloads (HTTP) -----------------------------------------------

  /// Adopts a full state snapshot from `/state`, `/answer`, `/tick` or
  /// `/forfeit`. Missing fields keep their current value.
  void _applyState(_Json j) {
    _syncClock(j);
    final prev = state;
    final phase = (j['phase'] as String?) ?? prev.phase;
    final round = PosterSnipeRound.tryParse(
      j['active_round'] ?? j['round'] ?? j['current_round_data'],
    );
    final roundIndex = j['current_round'] != null && j['current_round'] is! Map
        ? PosterSnipeParse.integer(j['current_round'])
        : (round?.index ?? prev.currentRound);

    final newRound = roundIndex != prev.currentRound;
    final newPhase = phase != prev.phase;

    final reveal = PosterSnipeReveal.tryParse(
      j['last_reveal'] ?? j['reveal'],
      fallbackRound: roundIndex,
    );

    Object? selected = prev.mySelectedOptionId;
    var clearSelection = false;
    final my = PosterSnipeParse.map(j['my_answer']);
    if (my != null && my['option_id'] != null) {
      selected = my['option_id'];
    } else if (j.containsKey('my_selected_option_id')) {
      selected = j['my_selected_option_id'];
      clearSelection = selected == null;
    } else if (newRound) {
      clearSelection = true;
    }

    var opponentLocked = prev.opponentLocked;
    if (j['opponent_locked'] != null) {
      opponentLocked = PosterSnipeParse.boolean(j['opponent_locked']);
    } else if (j['opponent_answered'] != null) {
      opponentLocked = PosterSnipeParse.boolean(j['opponent_answered']);
    } else if (newRound ||
        (newPhase && phase == PosterSnipePhase.roundActive)) {
      opponentLocked = false;
    }

    final settlement = PosterSnipeSettlement.tryParse(j['settlement']);

    state = PosterSnipeMatchState(
      room: prev.room,
      phase: phase,
      currentRound: roundIndex,
      totalRounds: j['total_rounds'] == null
          ? prev.totalRounds
          : PosterSnipeParse.integer(j['total_rounds']),
      phaseStartedAt:
          PosterSnipeParse.time(j['phase_started_at']) ?? prev.phaseStartedAt,
      phaseEndsAt:
          PosterSnipeParse.time(j['phase_ends_at']) ?? prev.phaseEndsAt,
      scores: j['scores'] is Map
          ? PosterSnipeParse.intMap(j['scores'])
          : prev.scores,
      streaks: j['streaks'] is Map
          ? PosterSnipeParse.intMap(j['streaks'])
          : prev.streaks,
      activeRound: round ?? prev.activeRound,
      mySelectedOptionId: clearSelection ? null : selected,
      opponentLocked: opponentLocked,
      lastReveal: reveal ?? (newRound ? null : prev.lastReveal),
      settlement: settlement ?? prev.settlement,
      serverClockOffsetMs: state.serverClockOffsetMs,
      loading: false,
      error: prev.error,
      connection: prev.connection,
    );

    _precache(round?.posterUrl);
    _afterPhaseChange();
  }

  // ---- Live events ---------------------------------------------------------

  void _onEvent(ReverbEvent e) {
    if (_disposed || e.channel != _channel) return;
    final data = e.data;
    switch (e.event.startsWith('.') ? e.event.substring(1) : e.event) {
      case 'match.round_started':
        _onRoundStarted(data);
      case 'match.player_answered':
        _onPlayerAnswered(data);
      case 'match.round_revealed':
        _onRoundRevealed(data);
      case 'match.finished':
        _onFinished(data);
    }
  }

  void _onRoundStarted(_Json d) {
    _syncClock(d);
    final round = PosterSnipeRound.tryParse(d['round'] ?? d);
    state = PosterSnipeMatchState(
      room: state.room,
      phase: PosterSnipePhase.roundActive,
      currentRound: round?.index ?? state.currentRound,
      totalRounds: d['total_rounds'] == null
          ? state.totalRounds
          : PosterSnipeParse.integer(d['total_rounds']),
      phaseStartedAt:
          PosterSnipeParse.time(d['phase_started_at']) ?? state.phaseStartedAt,
      phaseEndsAt:
          PosterSnipeParse.time(d['phase_ends_at']) ?? state.phaseEndsAt,
      scores: d['scores'] is Map
          ? PosterSnipeParse.intMap(d['scores'])
          : state.scores,
      streaks: d['streaks'] is Map
          ? PosterSnipeParse.intMap(d['streaks'])
          : state.streaks,
      activeRound: round ?? state.activeRound,
      settlement: state.settlement,
      serverClockOffsetMs: state.serverClockOffsetMs,
      loading: false,
      connection: state.connection,
    );
    _precache(round?.posterUrl);
    _afterPhaseChange();
  }

  void _onPlayerAnswered(_Json d) {
    _syncClock(d);
    final who = PosterSnipeParse.integer(d['progression_id']);
    if (who != 0 && who != state.myId) {
      state = state.copyWith(opponentLocked: true);
    }
  }

  void _onRoundRevealed(_Json d) {
    _syncClock(d);
    final reveal = PosterSnipeReveal.tryParse(
      d['reveal'] ?? d,
      fallbackRound: state.currentRound,
    );
    state = state.copyWith(
      phase: PosterSnipePhase.roundReveal,
      scores: d['scores'] is Map ? PosterSnipeParse.intMap(d['scores']) : null,
      streaks: d['streaks'] is Map
          ? PosterSnipeParse.intMap(d['streaks'])
          : null,
      lastReveal: reveal,
      phaseStartedAt: PosterSnipeParse.time(d['phase_started_at']),
      phaseEndsAt: PosterSnipeParse.time(d['phase_ends_at']),
    );
    _afterPhaseChange();
  }

  void _onFinished(_Json d) {
    _syncClock(d);
    final settlement = PosterSnipeSettlement.tryParse(d['settlement'] ?? d);
    state = state.copyWith(
      phase: PosterSnipePhase.finished,
      settlement: settlement,
      scores: d['scores'] is Map ? PosterSnipeParse.intMap(d['scores']) : null,
    );
    _afterPhaseChange();
  }

  // ---- Phase / ticker ------------------------------------------------------

  void _afterPhaseChange() {
    if (state.isFinished) {
      _stopTimers();
      _settleOnce();
      return;
    }
    if (PosterSnipePhase.isTimed(state.phase)) {
      _ticker ??= Timer.periodic(_uiTick, (_) => _maybeTick());
    }
  }

  /// Rewards and Elo changed on the server: refresh everything that shows them.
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

  String get _phaseKey => '${state.phase}:${state.currentRound}';

  /// Idempotent: the server resolves the phase only once it has really ended.
  void _maybeTick() {
    if (_disposed || _tickInFlight) return;
    final s = state;
    final end = s.phaseEndsAt;
    if (!PosterSnipePhase.isTimed(s.phase) || end == null) return;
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
      final json = await _repo.tickPosterSnipe(_code);
      if (!_disposed) _applyState(json);
    } catch (e) {
      debugPrint('Poster Snipe tick failed: $e');
    } finally {
      _tickInFlight = false;
    }
  }

  // ---- Player actions ------------------------------------------------------

  /// Locks the pick instantly; the server's reply (or a timeout resolution)
  /// replaces local state without an error dialog.
  Future<void> submitAnswer(Object? optionId) async {
    final s = state;
    final round = s.activeRound;
    if (s.phase != PosterSnipePhase.roundActive ||
        s.mySelectedOptionId != null ||
        round == null ||
        optionId == null) {
      return;
    }
    state = s.copyWith(mySelectedOptionId: optionId);
    try {
      final json = await _repo.submitPosterSnipeAnswer(
        _code,
        roundIndex: round.index,
        optionId: optionId,
      );
      if (!_disposed) _applyState(json);
    } catch (e) {
      debugPrint('Poster Snipe answer rejected: $e');
      // Late answers are rejected; adopt whatever the server resolved.
      await _fetch();
    }
  }

  /// Returns true once the server accepted the forfeit.
  Future<bool> forfeit() async {
    try {
      final json = await _repo.forfeitPosterSnipe(_code);
      if (_disposed) return true;
      _applyState(json);
      return true;
    } catch (e) {
      debugPrint('Poster Snipe forfeit failed: $e');
      await _fetch();
      return state.isFinished;
    }
  }

  // ---- Poster warm-up ------------------------------------------------------

  final Set<String> _warmed = {};

  void _precache(String? url) {
    if (url == null || url.isEmpty || !_warmed.add(url)) return;
    final stream = CachedNetworkImageProvider(
      url,
    ).resolve(ImageConfiguration.empty);
    late ImageStreamListener listener;
    listener = ImageStreamListener(
      (_, _) => stream.removeListener(listener),
      onError: (_, _) => stream.removeListener(listener),
    );
    stream.addListener(listener);
  }
}

final posterSnipeMatchControllerProvider = NotifierProvider.autoDispose
    .family<PosterSnipeMatchController, PosterSnipeMatchState, String>(
      PosterSnipeMatchController.new,
    );
