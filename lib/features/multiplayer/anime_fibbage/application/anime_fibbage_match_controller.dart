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
import '../../domain/multiplayer_models.dart';
import '../../poster_snipe/domain/poster_snipe_models.dart';
import '../data/anime_fibbage_repository.dart';
import '../domain/anime_fibbage_models.dart';

typedef _Json = Map<String, dynamic>;
typedef _P = PosterSnipeParse;

class AnimeFibbageMatchController
    extends AutoDisposeFamilyNotifier<FibbageMatchState, String> {
  static const int _tickGraceMs = 150;
  static const int _tickRetryMs = 600;
  static const Duration _uiTick = Duration(milliseconds: 100);
  static const Duration _bannerFor = Duration(seconds: 3);

  late AnimeFibbageRepository _repo;
  late MultiplayerRepository _roomRepo;
  late ReverbClient _client;

  StreamSubscription<ReverbEvent>? _eventSub;
  StreamSubscription<ReverbConnectionState>? _stateSub;
  Timer? _ticker;
  Timer? _bannerTimer;
  String? _channel;
  bool _dropped = false;
  bool _disposed = false;
  bool _settled = false;
  bool _left = false;

  bool _tickInFlight = false;
  String? _tickedKey;
  int _tickTries = 0;
  int _lastTickAtMs = 0;
  bool _resolveFetchInFlight = false;

  String get _code => arg;

  @override
  FibbageMatchState build(String code) {
    _repo = ref.watch(animeFibbageRepositoryProvider);
    _roomRepo = ref.watch(multiplayerRepositoryProvider);
    _client = ref.watch(reverbClientProvider);
    ref.onDispose(() {
      _disposed = true;
      _ticker?.cancel();
      _bannerTimer?.cancel();
      _detach();
    });
    Future.microtask(_init);
    return FibbageMatchState(connection: _client.state);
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
      final json = await _repo.fetchFibbageState(_code);
      if (_disposed) return;
      _merge(json);
      state = state.copyWith(loading: false, clearError: true);
    } catch (e) {
      if (_disposed) return;
      if (initial) {
        state = state.copyWith(loading: false, error: apiErrorMessage(e));
      } else {
        debugPrint('Fibbage resync failed: $e');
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

  /// Adopts any payload (HTTP snapshot or live event). Missing fields keep
  /// their current value.
  void _merge(_Json j, {String? phase}) {
    _syncClock(j);
    final reveal = FibbageReveal.tryParse(j['last_reveal'] ?? j['reveal']);
    final settlement = FibbageSettlement.tryParse(j['settlement']);
    final choices = j['choices'] is List
        ? FibbageChoice.parseList(j['choices'])
        : null;
    final myLie = _s(j['my_lie']);
    state = state.copyWith(
      room: j['room'] is Map ? _mergeRoom(j['room']) : null,
      phase: phase ?? _s(j['phase']),
      currentRound: _intOrNull(j['current_round'] ?? j['round_index']),
      totalRounds: _intOrNull(j['total_rounds']),
      prompt: FibbagePrompt.tryParse(j['prompt']),
      scores: j['scores'] is Map ? _P.intMap(j['scores']) : null,
      activeProgressionIds: j['active_progression_ids'] is List
          ? _ids(j['active_progression_ids'])
          : null,
      leftProgressionIds: j['left_progression_ids'] is List
          ? _ids(j['left_progression_ids'])
          : null,
      phaseStartedAt: _P.time(j['phase_started_at']),
      phaseEndsAt: _P.time(j['phase_ends_at']),
      submittedProgressionIds: j['submitted_progression_ids'] is List
          ? _ids(j['submitted_progression_ids'])
          : null,
      votedProgressionIds: j['voted_progression_ids'] is List
          ? _ids(j['voted_progression_ids'])
          : null,
      myLie: myLie,
      choices: choices,
      myLieChoiceId: _s(j['my_lie_choice_id']),
      myVoteChoiceId: _s(j['my_vote_choice_id']),
      lastReveal: reveal,
      settlement: settlement,
      loading: false,
    );
    if (state.phase == FibbagePhase.voting && state.myLieChoiceId == null) {
      _resolveMyLieChoice();
    }
    _afterPhaseChange();
  }

  GameRoom _mergeRoom(Object? raw) {
    final cur = state.room;
    final incoming = GameRoom.fromJson(raw);
    return cur == null ? incoming : cur.adoptBroadcast(incoming);
  }

  static String? _s(Object? v) {
    final s = v?.toString();
    return s == null || s.isEmpty ? null : s;
  }

  static int? _intOrNull(Object? v) => v == null ? null : _P.integer(v);

  static List<int> _ids(Object? v) => [
    if (v is List)
      for (final e in v) _P.integer(e),
  ];

  /// `voting_started` is a shared broadcast with no `my_lie_choice_id`: match
  /// my bluff locally, and fall back to a quiet resync when that fails.
  void _resolveMyLieChoice() {
    final mine = state.myLie;
    if (mine != null && mine.isNotEmpty) {
      final want = fibbageNormalize(mine);
      for (final c in state.choices) {
        if (c.authorProgressionId == state.myId && state.myId != 0 ||
            fibbageNormalize(c.text) == want) {
          state = state.copyWith(myLieChoiceId: c.choiceId);
          return;
        }
      }
    }
    if (!_resolveFetchInFlight && !_left) {
      _resolveFetchInFlight = true;
      unawaited(_fetch().whenComplete(() => _resolveFetchInFlight = false));
    }
  }

  // ---- Live events ---------------------------------------------------------

  void _onEvent(ReverbEvent e) {
    if (_disposed || e.channel != _channel) return;
    final data = e.data;
    switch (e.event.startsWith('.') ? e.event.substring(1) : e.event) {
      case 'fibbage.round_started':
        _onRoundStarted(data);
      case 'fibbage.lie_submitted':
        _syncClock(data);
        _addId(data['progression_id'], submitted: true);
      case 'fibbage.voting_started':
        _onVotingStarted(data);
      case 'fibbage.vote_submitted':
        _syncClock(data);
        _addId(data['progression_id'], submitted: false);
      case 'fibbage.round_revealed':
        _onRevealed(data);
      case 'fibbage.player_left':
        _onPlayerLeft(data);
      case 'fibbage.finished':
        _merge(data, phase: FibbagePhase.finished);
    }
  }

  void _onRoundStarted(_Json d) {
    state = state.copyWith(
      clearMyLie: true,
      clearMyLieChoice: true,
      clearMyVote: true,
      clearReveal: true,
      clearInlineError: true,
      submittedProgressionIds: const [],
      votedProgressionIds: const [],
      choices: const [],
      isSubmitting: false,
    );
    _merge(d, phase: FibbagePhase.submittingLies);
  }

  void _onVotingStarted(_Json d) {
    state = state.copyWith(
      votedProgressionIds: const [],
      clearInlineError: true,
      isSubmitting: false,
    );
    _merge(d, phase: FibbagePhase.voting);
  }

  void _onRevealed(_Json d) {
    _merge(d, phase: FibbagePhase.roundReveal);
    state = state.copyWith(clearInlineError: true, isSubmitting: false);
    final delta = state.lastReveal?.roundDeltas[state.myId];
    if (delta != null && delta.totalDelta > 0) HapticFeedback.lightImpact();
  }

  void _addId(Object? raw, {required bool submitted}) {
    final id = _P.integer(raw);
    if (id == 0) return;
    final cur = submitted
        ? state.submittedProgressionIds
        : state.votedProgressionIds;
    if (cur.contains(id)) return;
    final next = [...cur, id];
    state = submitted
        ? state.copyWith(submittedProgressionIds: next)
        : state.copyWith(votedProgressionIds: next);
  }

  void _onPlayerLeft(_Json d) {
    _syncClock(d);
    final id = _P.integer(d['progression_id']);
    final left = {...state.leftProgressionIds, if (id != 0) id}.toList();
    final active = d['active_progression_ids'] is List
        ? _ids(d['active_progression_ids'])
        : [
            for (final a in state.activeProgressionIds)
              if (a != id) a,
          ];
    final name =
        _s(d['display_name']) ??
        state.playerById(id)?.displayName ??
        'A player';
    state = state.copyWith(
      leftProgressionIds: left,
      activeProgressionIds: active,
      systemBanner: '$name left the party',
    );
    _bannerTimer?.cancel();
    _bannerTimer = Timer(_bannerFor, () {
      if (!_disposed) state = state.copyWith(clearBanner: true);
    });
  }

  // ---- Phase / ticker ------------------------------------------------------

  void _afterPhaseChange() {
    if (state.isFinished) {
      _ticker?.cancel();
      _ticker = null;
      state = state.copyWith(isSubmitting: false, clearBanner: true);
      _settleOnce();
      return;
    }
    if (FibbagePhase.isTimed(state.phase)) {
      _ticker ??= Timer.periodic(_uiTick, (_) => _maybeTick());
    }
  }

  /// Rewards changed on the server: refresh everything showing them.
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

  /// Idempotent: the server only advances once the phase has really ended.
  void _maybeTick() {
    if (_disposed || _tickInFlight || _left) return;
    final s = state;
    final end = s.phaseEndsAt;
    if (!FibbagePhase.isTimed(s.phase) || end == null) return;
    if (s.nowMs <= end.millisecondsSinceEpoch + _tickGraceMs) return;

    final key = '${s.phase}:${s.currentRound}:${end.millisecondsSinceEpoch}';
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_tickedKey == key) {
      if (now - _lastTickAtMs < _tickRetryMs || _tickTries >= 8) return;
      _tickTries++;
    } else {
      _tickedKey = key;
      _tickTries = 1;
    }
    _lastTickAtMs = now;
    unawaited(_tick());
  }

  Future<void> _tick() async {
    _tickInFlight = true;
    try {
      final json = await _repo.tickFibbage(_code);
      if (!_disposed) _adopt(json);
    } catch (e) {
      debugPrint('Fibbage tick failed: $e');
    } finally {
      _tickInFlight = false;
    }
  }

  // ---- Player actions ------------------------------------------------------

  /// `{accepted, state}` or a bare state: the state part either way.
  _Json _stateOf(_Json json) {
    final inner = json['state'];
    if (inner is Map) {
      return {
        if (json['server_now'] != null) 'server_now': json['server_now'],
        ...Map<String, dynamic>.from(inner),
      };
    }
    return json;
  }

  /// Merges a response that may belong to a newer phase. A reveal or finish
  /// payload without an explicit phase still flips the phase.
  void _adopt(_Json json) {
    final j = _stateOf(json);
    final p = _s(j['phase']);
    if (p != null && p != state.phase) {
      state = state.copyWith(
        clearMyLieChoice: p == FibbagePhase.submittingLies,
        clearMyVote: p == FibbagePhase.submittingLies,
        clearMyLie: p == FibbagePhase.submittingLies,
      );
    }
    _merge(j);
  }

  static String? _errCode(DioException e) {
    final d = e.response?.data;
    if (d is Map) {
      final c = d['code'] ?? d['error_code'] ?? d['error'];
      if (c is String) return c;
    }
    return null;
  }

  void _softError(String code, String message) {
    state = state.copyWith(
      inlineError: message,
      inlineErrorCode: code,
      errorShakeNonce: state.errorShakeNonce + 1,
      isSubmitting: false,
    );
    HapticFeedback.vibrate();
  }

  Future<void> submitLie(String raw) async {
    final text = raw.trim();
    final s = state;
    if (s.isSubmitting || s.phase != FibbagePhase.submittingLies) return;
    if (s.hasLockedLie || s.prompt == null) return;
    if (text.isEmpty || text.length > kFibbageMaxLieLength) return;
    state = s.copyWith(isSubmitting: true, clearInlineError: true);
    try {
      final json = await _repo.submitFibbageLie(
        _code,
        roundIndex: s.currentRound,
        lieText: text,
      );
      if (_disposed) return;
      state = state.copyWith(myLie: text, isSubmitting: false);
      _addId(state.myId, submitted: true);
      _adopt(json);
    } on DioException catch (e) {
      if (_disposed) return;
      final status = e.response?.statusCode;
      if (status == 422) {
        final code = _errCode(e);
        _softError(code ?? 'INVALID_LIE', switch (code) {
          FibbageError.tooCloseToTruth =>
            "That's actually the TRUTH! Write a convincing lie instead.",
          FibbageError.duplicateLie => 'Someone already wrote that lie',
          _ => apiErrorMessage(e),
        });
      } else {
        // 409 / timeout race: the server already moved on; adopt its state.
        state = state.copyWith(isSubmitting: false);
        final body = e.response?.data;
        if (body is Map && (body['phase'] != null || body['state'] != null)) {
          _adopt(_unwrapBodyOf(body));
        } else {
          await _fetch();
        }
      }
    } catch (e) {
      if (_disposed) return;
      debugPrint('Fibbage lie failed: $e');
      state = state.copyWith(isSubmitting: false);
      await _fetch();
    }
  }

  Future<void> submitVote(String choiceId) async {
    final s = state;
    if (s.phase != FibbagePhase.voting || s.isSubmitting || s.hasVoted) return;
    if (choiceId == s.myLieChoiceId) return;
    HapticFeedback.selectionClick();
    state = s.copyWith(
      myVoteChoiceId: choiceId,
      isSubmitting: true,
      clearInlineError: true,
    );
    try {
      final json = await _repo.submitFibbageVote(
        _code,
        roundIndex: s.currentRound,
        choiceId: choiceId,
      );
      if (_disposed) return;
      state = state.copyWith(isSubmitting: false);
      _addId(state.myId, submitted: false);
      _adopt(json);
      if (state.phase == FibbagePhase.voting && state.myVoteChoiceId == null) {
        state = state.copyWith(myVoteChoiceId: choiceId);
      }
    } on DioException catch (e) {
      if (_disposed) return;
      final status = e.response?.statusCode;
      state = state.copyWith(isSubmitting: false);
      if (status == 422) {
        state = state.copyWith(clearMyVote: true);
        _softError(
          _errCode(e) ?? 'INVALID_VOTE',
          _errCode(e) == FibbageError.cannotVoteOwnLie
              ? "You can't vote for your own lie"
              : apiErrorMessage(e),
        );
        Timer(const Duration(seconds: 2), () {
          if (!_disposed) state = state.copyWith(clearInlineError: true);
        });
      } else {
        final body = e.response?.data;
        if (body is Map && (body['phase'] != null || body['state'] != null)) {
          _adopt(_unwrapBodyOf(body));
        } else {
          await _fetch();
        }
      }
    } catch (e) {
      if (_disposed) return;
      debugPrint('Fibbage vote failed: $e');
      state = state.copyWith(isSubmitting: false);
      await _fetch();
    }
  }

  static _Json _unwrapBodyOf(Map<dynamic, dynamic> body) {
    final data = body['data'];
    return Map<String, dynamic>.from(data is Map ? data : body);
  }

  /// Tells the server, then stops all timers and the socket subscription.
  Future<void> leaveMatch() async {
    if (_left) return;
    _left = true;
    _ticker?.cancel();
    _ticker = null;
    _detach();
    try {
      await _repo.leaveFibbage(_code);
    } catch (e) {
      debugPrint('Fibbage leave failed: $e');
    }
  }
}

final animeFibbageMatchControllerProvider = NotifierProvider.autoDispose
    .family<AnimeFibbageMatchController, FibbageMatchState, String>(
      AnimeFibbageMatchController.new,
    );
