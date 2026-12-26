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
import '../data/anime_chain_pvp_repository.dart';
import '../domain/anime_chain_models.dart';

typedef _Json = Map<String, dynamic>;
typedef _P = PosterSnipeParse;

class AnimeChainMatchController
    extends AutoDisposeFamilyNotifier<AnimeChainMatchState, String> {
  static const Duration _uiTick = Duration(milliseconds: 100);
  static const Duration _debounce = Duration(milliseconds: 180);
  static const Duration _bannerFor = Duration(milliseconds: 2500);
  static const int _tickGraceMs = 150;
  static const int _tickRetryMs = 600;

  late AnimeChainPvpRepository _repo;
  late MultiplayerRepository _roomRepo;
  late ReverbClient _client;

  StreamSubscription<ReverbEvent>? _eventSub;
  StreamSubscription<ReverbConnectionState>? _stateSub;
  Timer? _ticker;
  Timer? _searchTimer;
  Timer? _bannerTimer;
  String? _channel;
  bool _dropped = false;
  bool _disposed = false;
  bool _settled = false;

  bool _tickInFlight = false;
  String? _tickedKey;
  bool _tickRetried = false;
  int _lastTickAtMs = 0;

  int _searchSeq = 0;

  String get _code => arg;

  @override
  AnimeChainMatchState build(String code) {
    _repo = ref.watch(animeChainPvpRepositoryProvider);
    _roomRepo = ref.watch(multiplayerRepositoryProvider);
    _client = ref.watch(reverbClientProvider);
    ref.onDispose(() {
      _disposed = true;
      _stopTimers();
      _searchTimer?.cancel();
      _bannerTimer?.cancel();
      _detach();
    });
    Future.microtask(_init);
    return AnimeChainMatchState(connection: _client.state);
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
      final json = await _repo.fetchAnimeChainState(_code);
      if (_disposed) return;
      _merge(json, replaceChain: true);
      state = state.copyWith(loading: false, clearError: true);
    } catch (e) {
      if (_disposed) return;
      if (initial) {
        state = state.copyWith(loading: false, error: apiErrorMessage(e));
      } else {
        debugPrint('Anime Chain resync failed: $e');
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
  /// their current value. Links dedupe by `index`, so an HTTP reply and its
  /// WebSocket broadcast never double-append.
  /// Returns true when [extra] links were new.
  bool _merge(
    _Json j, {
    String? phase,
    bool replaceChain = false,
    List<AnimeChainLink> extra = const [],
  }) {
    _syncClock(j);
    final prev = state;

    var chain = prev.chain;
    final full = j['chain'];
    if (full is List) {
      final parsed = [for (final l in full) ?AnimeChainLink.tryParse(l)];
      chain = replaceChain ? parsed : _withLinks(chain, parsed);
    }
    final before = chain.length;
    chain = _withLinks(chain, extra);
    final added = chain.length > before;

    final active = j.containsKey('active_progression_id')
        ? (j['active_progression_id'] == null
              ? null
              : _P.integer(j['active_progression_id']))
        : prev.activeProgressionId;
    final reportedLen = j['chain_length'] == null
        ? 0
        : _P.integer(j['chain_length']);

    state = AnimeChainMatchState(
      room: prev.room,
      phase: phase ?? (j['phase'] as String?) ?? prev.phase,
      turnNumber: j['turn_number'] == null
          ? prev.turnNumber
          : _P.integer(j['turn_number']),
      maxTurns: j['max_turns'] == null
          ? prev.maxTurns
          : _P.integer(j['max_turns']),
      activeProgressionId: active,
      requiredLetter: j['required_letter'] == null
          ? prev.requiredLetter
          : j['required_letter'].toString().toUpperCase(),
      turnDurationSeconds: j['turn_duration_seconds'] == null
          ? prev.turnDurationSeconds
          : _P.integer(j['turn_duration_seconds']),
      phaseStartedAt: _P.time(j['phase_started_at']) ?? prev.phaseStartedAt,
      phaseEndsAt: _P.time(j['phase_ends_at']) ?? prev.phaseEndsAt,
      lives: j['lives'] is Map ? _P.intMap(j['lives']) : prev.lives,
      scores: j['scores'] is Map ? _P.intMap(j['scores']) : prev.scores,
      chain: chain,
      chainLength: [
        reportedLen,
        chain.length,
        if (j['chain_length'] == null) prev.chainLength,
      ].reduce((a, b) => a > b ? a : b),
      lastTimeoutBanner: prev.lastTimeoutBanner,
      settlement:
          AnimeChainSettlement.tryParse(j['settlement']) ?? prev.settlement,
      serverClockOffsetMs: state.serverClockOffsetMs,
      isSubmitting: prev.isSubmitting,
      inlineError: prev.inlineError,
      inlineErrorCode: prev.inlineErrorCode,
      errorShakeNonce: prev.errorShakeNonce,
      suggestions: prev.suggestions,
      loading: false,
      error: prev.error,
      connection: prev.connection,
    );
    // A new turn invalidates anything typed for the previous letter.
    if (state.activeProgressionId != prev.activeProgressionId ||
        state.turnNumber != prev.turnNumber) {
      state = state.copyWith(clearInlineError: true, suggestions: const []);
    }
    _afterPhaseChange();
    return added;
  }

  List<AnimeChainLink> _withLinks(
    List<AnimeChainLink> base,
    List<AnimeChainLink> incoming,
  ) {
    if (incoming.isEmpty) return base;
    final byIndex = {for (final l in base) l.index: l};
    for (final l in incoming) {
      byIndex[l.index] = l;
    }
    return byIndex.values.toList()..sort((a, b) => a.index - b.index);
  }

  // ---- Live events ---------------------------------------------------------

  void _onEvent(ReverbEvent e) {
    if (_disposed || e.channel != _channel) return;
    final data = e.data;
    switch (e.event.startsWith('.') ? e.event.substring(1) : e.event) {
      case 'chain.turn_started':
        _merge(data, phase: AnimeChainPhase.turnActive);
      case 'chain.link_accepted':
        _onLinkAccepted(data);
      case 'chain.turn_timed_out':
        _onTimedOut(data);
      case 'chain.finished':
        _onFinished(data);
    }
  }

  void _onLinkAccepted(_Json d) {
    final link = AnimeChainLink.tryParse(d['link']);
    final added = _merge(d, phase: AnimeChainPhase.turnActive, extra: [?link]);
    state = state.copyWith(clearInlineError: true);
    if (added) HapticFeedback.lightImpact();
  }

  void _onTimedOut(_Json d) {
    final wasMine = state.activeProgressionId == state.myId;
    final who = d['timed_out_progression_id'] ?? d['progression_id'];
    final mine = who == null ? wasMine : _P.integer(who) == state.myId;
    final seed = AnimeChainLink.tryParse(d['new_seed_link']);
    _merge(d, phase: AnimeChainPhase.turnActive, extra: [?seed]);
    _showBanner(mine ? "Time's up! -1 ❤️" : 'Opponent timed out! -1 ❤️');
    HapticFeedback.mediumImpact();
  }

  void _onFinished(_Json d) {
    _merge(d, phase: AnimeChainPhase.finished);
    if (state.settlement == null) {
      state = state.copyWith(settlement: AnimeChainSettlement.tryParse(d));
    }
  }

  void _showBanner(String text) {
    _bannerTimer?.cancel();
    state = state.copyWith(lastTimeoutBanner: text);
    _bannerTimer = Timer(_bannerFor, () {
      if (!_disposed) state = state.copyWith(clearBanner: true);
    });
  }

  // ---- Phase / ticker ------------------------------------------------------

  void _afterPhaseChange() {
    if (state.isFinished) {
      _stopTimers();
      _bannerTimer?.cancel();
      _searchTimer?.cancel();
      state = state.copyWith(
        clearBanner: true,
        suggestions: const [],
        isSubmitting: false,
      );
      _settleOnce();
      return;
    }
    if (AnimeChainPhase.isTimed(state.phase)) {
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
    if (!AnimeChainPhase.isTimed(s.phase) || end == null) return;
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
      final json = await _repo.tickAnimeChain(_code);
      if (!_disposed) _merge(json);
    } catch (e) {
      debugPrint('Anime Chain tick failed: $e');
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
        final list = await _repo.suggestAnimeChainTitles(_code, q);
        if (_disposed || seq != _searchSeq || !state.isMyTurn) return;
        state = state.copyWith(suggestions: list);
      } catch (e) {
        debugPrint('Anime Chain suggest failed: $e');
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

  void clearInlineError() {
    if (state.inlineError == null && state.inlineErrorCode == null) return;
    state = state.copyWith(clearInlineError: true);
  }

  // ---- Player actions ------------------------------------------------------

  /// Returns true when the server accepted the link. 422s are soft errors:
  /// the turn keeps running and the UI shows an inline chip.
  Future<bool> submitLink({int? animeId, String? title}) async {
    final s = state;
    if (s.isSubmitting || !s.isMyTurn) return false;
    if (animeId == null && (title == null || title.trim().isEmpty)) {
      return false;
    }
    _searchSeq++;
    _searchTimer?.cancel();
    state = s.copyWith(isSubmitting: true, clearInlineError: true);
    try {
      final json = await _repo.submitAnimeChainLink(
        _code,
        animeId: animeId,
        title: title?.trim(),
      );
      if (_disposed) return true;
      final link = AnimeChainLink.tryParse(json['link']);
      final added = _merge(json, extra: [?link]);
      state = state.copyWith(
        isSubmitting: false,
        clearInlineError: true,
        suggestions: const [],
      );
      if (added) HapticFeedback.lightImpact();
      return true;
    } on DioException catch (e) {
      if (_disposed) return false;
      final code = e.response?.statusCode;
      if (code == 422) {
        _softError(e);
        return false;
      }
      // 409 / late submit: the server already moved on; adopt its state.
      state = state.copyWith(isSubmitting: false);
      await _fetch();
      return false;
    } catch (e) {
      if (_disposed) return false;
      debugPrint('Anime Chain submit failed: $e');
      state = state.copyWith(isSubmitting: false);
      await _fetch();
      return false;
    }
  }

  void _softError(DioException e) {
    final data = e.response?.data;
    String? code;
    var message = apiErrorMessage(e);
    if (data is Map) {
      code = (data['code'] ?? data['error_code'] ?? data['error'])?.toString();
      final inner = data['data'];
      if (code == null && inner is Map) code = inner['code']?.toString();
      if (data['message'] is String) message = data['message'] as String;
    }
    state = state.copyWith(
      isSubmitting: false,
      inlineError: message,
      inlineErrorCode: code ?? 'INVALID',
      errorShakeNonce: state.errorShakeNonce + 1,
    );
    HapticFeedback.vibrate();
  }

  /// Returns true once the server accepted the forfeit.
  Future<bool> forfeit() async {
    try {
      final json = await _repo.forfeitAnimeChain(_code);
      if (_disposed) return true;
      _merge(json);
      return true;
    } catch (e) {
      debugPrint('Anime Chain forfeit failed: $e');
      await _fetch();
      return state.isFinished;
    }
  }
}

final animeChainMatchControllerProvider = NotifierProvider.autoDispose
    .family<AnimeChainMatchController, AnimeChainMatchState, String>(
      AnimeChainMatchController.new,
    );
