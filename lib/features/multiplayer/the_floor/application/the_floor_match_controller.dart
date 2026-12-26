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
import '../data/the_floor_pvp_repository.dart';
import '../domain/the_floor_models.dart';

typedef _Json = Map<String, dynamic>;
typedef _P = PosterSnipeParse;

class TheFloorMatchController
    extends AutoDisposeFamilyNotifier<TheFloorMatchState, String> {
  static const Duration _uiTick = Duration(milliseconds: 50);
  static const Duration _debounce = Duration(milliseconds: 150);
  static const Duration _actionFor = Duration(milliseconds: 2200);
  static const Duration _wrongFor = Duration(milliseconds: 2000);
  static const int _tickGraceMs = 120;
  static const int _tickRetryMs = 500;
  static const int _maxRecent = 40;

  late TheFloorPvpRepository _repo;
  late MultiplayerRepository _roomRepo;
  late ReverbClient _client;

  StreamSubscription<ReverbEvent>? _eventSub;
  StreamSubscription<ReverbConnectionState>? _stateSub;
  Timer? _ticker;
  Timer? _searchTimer;
  Timer? _actionTimer;
  Timer? _wrongTimer;
  String? _channel;
  bool _dropped = false;
  bool _disposed = false;
  bool _settled = false;
  bool _hydrated = false;

  bool _tickInFlight = false;
  String? _tickedKey;
  int _tickTries = 0;
  int _lastTickAtMs = 0;

  int _searchSeq = 0;
  final Set<int> _seenCards = {};
  String? _lastActionKey;

  String get _code => arg;

  @override
  TheFloorMatchState build(String code) {
    _repo = ref.watch(theFloorPvpRepositoryProvider);
    _roomRepo = ref.watch(multiplayerRepositoryProvider);
    _client = ref.watch(reverbClientProvider);
    ref.onDispose(() {
      _disposed = true;
      _stopTimers();
      _searchTimer?.cancel();
      _actionTimer?.cancel();
      _wrongTimer?.cancel();
      _detach();
    });
    Future.microtask(_init);
    return TheFloorMatchState(connection: _client.state);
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
      final json = await _repo.fetchTheFloorState(_code);
      if (_disposed) return;
      _merge(json);
      _hydrated = true;
      state = state.copyWith(loading: false, clearError: true);
    } catch (e) {
      if (_disposed) return;
      if (initial) {
        state = state.copyWith(loading: false, error: apiErrorMessage(e));
      } else {
        debugPrint('The Floor resync failed: $e');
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
  /// their current value. Resolved cards dedupe by `index`, so an HTTP reply
  /// and its broadcast never double-fire haptics or the -3s flash.
  void _merge(_Json j, {String? phase}) {
    _syncClock(j);
    final prev = state;

    final incoming = <TheFloorResolvedCard>[
      if (j['recent_cards'] is List)
        for (final c in j['recent_cards'] as List)
          ?TheFloorResolvedCard.tryParse(c),
      ?TheFloorResolvedCard.tryParse(j['resolved_card']),
    ];
    final fresh = [
      for (final c in incoming)
        if (_seenCards.add(c.index)) c,
    ];
    final recent = _withCards(prev.recentCards, incoming);

    final action = TheFloorActionBanner.tryParse(j['last_action']);
    final showAction =
        action != null && _hydrated && action.key != _lastActionKey;
    if (action != null) _lastActionKey = action.key;

    state = prev.copyWith(
      phase: phase ?? (j['phase'] as String?),
      category: TheFloorCategory.tryParse(j['category']),
      startingClockMs: j['starting_clock_ms'] == null
          ? null
          : _P.integer(j['starting_clock_ms']),
      passPenaltyMs: j['pass_penalty_ms'] == null
          ? null
          : _P.integer(j['pass_penalty_ms']),
      activeProgressionId: j['active_progression_id'] == null
          ? null
          : _P.integer(j['active_progression_id']),
      clearActive:
          j.containsKey('active_progression_id') &&
          j['active_progression_id'] == null,
      clocksMs: j['clocks_ms'] is Map ? _P.intMap(j['clocks_ms']) : null,
      scores: j['scores'] is Map ? _P.intMap(j['scores']) : null,
      passes: j['passes'] is Map ? _P.intMap(j['passes']) : null,
      streaks: j['streaks'] is Map ? _P.intMap(j['streaks']) : null,
      deckTotal: j['deck_total'] == null ? null : _P.integer(j['deck_total']),
      currentCard: TheFloorCurrentCard.tryParse(j['current_card']),
      recentCards: recent,
      lastAction: showAction ? action : null,
      lastResolvedCard: TheFloorResolvedCard.tryParse(j['last_resolved_card']),
      turnStartedAt: _P.time(j['turn_started_at']),
      phaseStartedAt: _P.time(j['phase_started_at']),
      phaseEndsAt: _P.time(j['phase_ends_at']),
      settlement: TheFloorSettlement.tryParse(j['settlement']),
      loading: false,
    );

    if (showAction) _scheduleActionClear();
    if (fresh.isNotEmpty) {
      state = state.copyWith(clearWrongGuess: true);
      if (_hydrated) _feedback(fresh);
    }
    if (state.activeProgressionId != prev.activeProgressionId) {
      _searchSeq++;
      _searchTimer?.cancel();
      state = state.copyWith(
        suggestions: const [],
        clearWrongGuess: true,
        isSubmitting: false,
      );
    }
    _afterPhaseChange();
  }

  void _feedback(List<TheFloorResolvedCard> fresh) {
    if (fresh.any((c) => !c.isSolved)) {
      state = state.copyWith(
        passPenaltyFlashNonce: state.passPenaltyFlashNonce + 1,
      );
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  List<TheFloorResolvedCard> _withCards(
    List<TheFloorResolvedCard> base,
    List<TheFloorResolvedCard> incoming,
  ) {
    if (incoming.isEmpty) return base;
    final byIndex = {for (final c in base) c.index: c};
    for (final c in incoming) {
      byIndex[c.index] = c;
    }
    final all = byIndex.values.toList()..sort((a, b) => b.index - a.index);
    return all.take(_maxRecent).toList();
  }

  void _scheduleActionClear() {
    _actionTimer?.cancel();
    _actionTimer = Timer(_actionFor, () {
      if (!_disposed) state = state.copyWith(clearAction: true);
    });
  }

  // ---- Live events ---------------------------------------------------------

  void _onEvent(ReverbEvent e) {
    if (_disposed || e.channel != _channel) return;
    final data = e.data;
    switch (e.event.startsWith('.') ? e.event.substring(1) : e.event) {
      case 'floor.duel_started':
        _merge(data, phase: TheFloorPhase.duelActive);
      case 'floor.card_solved':
      case 'floor.card_passed':
        _merge(data, phase: TheFloorPhase.duelActive);
      case 'floor.finished':
        _onFinished(data);
    }
  }

  void _onFinished(_Json d) {
    _merge(d, phase: TheFloorPhase.finished);
    if (state.settlement == null && d['players'] is Map) {
      state = state.copyWith(settlement: TheFloorSettlement.tryParse(d));
    }
  }

  // ---- Phase / ticker ------------------------------------------------------

  void _afterPhaseChange() {
    if (state.isFinished) {
      _stopTimers();
      _searchTimer?.cancel();
      _wrongTimer?.cancel();
      state = state.copyWith(
        suggestions: const [],
        isSubmitting: false,
        isPassing: false,
        clearWrongGuess: true,
      );
      _settleOnce();
      return;
    }
    if (TheFloorPhase.isTimed(state.phase)) {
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

  /// Idempotent: the server only acts once the phase has really ended.
  void _maybeTick() {
    if (_disposed || _tickInFlight) return;
    final s = state;
    final end = s.phaseEndsAt;
    if (!TheFloorPhase.isTimed(s.phase) || end == null) return;
    if (s.nowMs <= end.millisecondsSinceEpoch + _tickGraceMs) return;

    final key = '${s.phase}:${end.millisecondsSinceEpoch}';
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
      final json = await _repo.tickTheFloor(_code);
      if (!_disposed) _merge(_stateOf(json));
    } catch (e) {
      debugPrint('The Floor tick failed: $e');
    } finally {
      _tickInFlight = false;
    }
  }

  // ---- Autocomplete --------------------------------------------------------

  /// Debounced (150ms). Stale, out-of-order responses are ignored.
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
        final list = await _repo.suggestTheFloorTitles(_code, q);
        if (_disposed || seq != _searchSeq || !state.isMyTurn) return;
        state = state.copyWith(suggestions: list);
      } catch (e) {
        debugPrint('The Floor suggest failed: $e');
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

  /// Returns true when the guess was accepted. A wrong guess is a soft
  /// outcome: the clock keeps running and the input stays usable.
  Future<bool> submitGuess({int? animeId, String? title}) async {
    final s = state;
    if (s.isSubmitting || !s.isMyTurn) return false;
    if (animeId == null && (title == null || title.trim().isEmpty)) {
      return false;
    }
    _searchSeq++;
    _searchTimer?.cancel();
    state = s.copyWith(isSubmitting: true);
    try {
      final json = await _repo.submitTheFloorGuess(
        _code,
        animeId: animeId,
        title: title?.trim(),
      );
      if (_disposed) return true;
      final accepted = json['accepted'] != false;
      _merge(_stateOf(json));
      state = state.copyWith(isSubmitting: false, suggestions: const []);
      if (!accepted) {
        _wrongGuess(json['message']?.toString());
      }
      return accepted;
    } on DioException catch (e) {
      if (_disposed) return false;
      final code = e.response?.statusCode;
      state = state.copyWith(isSubmitting: false);
      if (code == 422) {
        _wrongGuess(apiErrorMessage(e));
      } else {
        // 409 / late guess: the server already moved on; adopt its state.
        await _fetch();
      }
      return false;
    } catch (e) {
      if (_disposed) return false;
      debugPrint('The Floor guess failed: $e');
      state = state.copyWith(isSubmitting: false);
      await _fetch();
      return false;
    }
  }

  void _wrongGuess(String? message) {
    _wrongTimer?.cancel();
    state = state.copyWith(
      wrongGuessMessage: (message == null || message.isEmpty)
          ? 'Not quite — keep guessing or Pass!'
          : message,
      wrongGuessNonce: state.wrongGuessNonce + 1,
    );
    HapticFeedback.vibrate();
    _wrongTimer = Timer(_wrongFor, () {
      if (!_disposed) state = state.copyWith(clearWrongGuess: true);
    });
  }

  /// Guarded by [TheFloorMatchState.isPassing] so a double-tap can't burn the
  /// penalty twice.
  Future<void> passCard() async {
    final s = state;
    if (s.isPassing || !s.isMyTurn) return;
    state = s.copyWith(isPassing: true);
    try {
      final json = await _repo.passTheFloorCard(_code);
      if (_disposed) return;
      _merge(_stateOf(json));
    } on DioException catch (e) {
      if (_disposed) return;
      debugPrint('The Floor pass failed: $e');
      if (e.response?.statusCode == 409) await _fetch();
    } catch (e) {
      if (_disposed) return;
      debugPrint('The Floor pass failed: $e');
      await _fetch();
    } finally {
      if (!_disposed) state = state.copyWith(isPassing: false);
    }
  }

  /// Returns true once the server accepted the forfeit.
  Future<bool> forfeit() async {
    try {
      final json = await _repo.forfeitTheFloor(_code);
      if (_disposed) return true;
      _merge(_stateOf(json), phase: TheFloorPhase.finished);
      return true;
    } catch (e) {
      debugPrint('The Floor forfeit failed: $e');
      await _fetch();
      return state.isFinished;
    }
  }
}

final theFloorMatchControllerProvider = NotifierProvider.autoDispose
    .family<TheFloorMatchController, TheFloorMatchState, String>(
      TheFloorMatchController.new,
    );
