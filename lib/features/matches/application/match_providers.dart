import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../data/match_repository.dart';
import '../domain/match_models.dart';

// ---- Stats -----------------------------------------------------------------

@immutable
class MatchStatsState {
  const MatchStatsState({this.snapshot, this.error, this.loading = false});

  final MatchStatsSnapshot? snapshot;
  final String? error;
  final bool loading;
}

/// `/matches/stats`, cached so the screen renders at once and offline.
class MatchStatsController extends Notifier<MatchStatsState> {
  Future<void>? _inFlight;
  bool _disposed = false;

  MatchRepository get _repo => ref.read(matchRepositoryProvider);

  @override
  MatchStatsState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(refresh);
    return MatchStatsState(snapshot: _repo.readStatsCache(), loading: true);
  }

  Future<void> refresh() =>
      _inFlight ??= _fetch().whenComplete(() => _inFlight = null);

  Future<void> _fetch() async {
    if (_disposed) return;
    try {
      final fresh = await _repo.fetchStats();
      if (_disposed) return;
      state = MatchStatsState(snapshot: fresh);
      await _repo.writeStatsCache(fresh);
    } catch (e) {
      if (_disposed) return;
      debugPrint('Match stats refresh failed: $e');
      state = MatchStatsState(
        snapshot: state.snapshot,
        error: apiErrorMessage(e),
      );
    }
  }
}

final matchStatsProvider =
    NotifierProvider<MatchStatsController, MatchStatsState>(
      MatchStatsController.new,
    );

// ---- History ---------------------------------------------------------------

/// Mode chips. [ranked] is a separate server flag, not a `mode`.
enum MatchModeFilter {
  all('All', null, false),
  ranked('Ranked', null, true),
  solo('Solo', 'solo', false),
  party('Party', 'party', false),
  duel('1v1', 'pvp_1v1', false);

  const MatchModeFilter(this.label, this.mode, this.rankedOnly);

  final String label;
  final String? mode;
  final bool rankedOnly;
}

@immutable
class MatchHistoryState {
  const MatchHistoryState({
    this.items = const [],
    this.filter = MatchModeFilter.all,
    this.gameType,
    this.page = 0,
    this.hasMore = true,
    this.loading = false,
    this.loadingMore = false,
    this.error,
  });

  final List<MatchHistoryItem> items;
  final MatchModeFilter filter;
  final String? gameType;
  final int page;
  final bool hasMore;
  final bool loading;
  final bool loadingMore;
  final String? error;

  MatchHistoryState copyWith({
    List<MatchHistoryItem>? items,
    MatchModeFilter? filter,
    Object? gameType = _keep,
    int? page,
    bool? hasMore,
    bool? loading,
    bool? loadingMore,
    Object? error = _keep,
  }) => MatchHistoryState(
    items: items ?? this.items,
    filter: filter ?? this.filter,
    gameType: identical(gameType, _keep) ? this.gameType : gameType as String?,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    error: identical(error, _keep) ? this.error : error as String?,
  );
}

const Object _keep = Object();

/// Filtered, paged match feed with pull-to-refresh and infinite scroll.
class MatchHistoryController extends Notifier<MatchHistoryState> {
  static const int _perPage = 20;

  /// Bumped on every reload so a stale response is dropped.
  int _generation = 0;
  bool _disposed = false;

  MatchRepository get _repo => ref.read(matchRepositoryProvider);

  @override
  MatchHistoryState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(refresh);
    return const MatchHistoryState(loading: true);
  }

  Future<void> setFilter(MatchModeFilter filter) {
    if (filter == state.filter) return Future.value();
    state = state.copyWith(filter: filter);
    return refresh();
  }

  /// Tapping the active game again clears it.
  Future<void> toggleGameType(String gameType) {
    state = state.copyWith(
      gameType: state.gameType == gameType ? null : gameType,
    );
    return refresh();
  }

  Future<void> clearGameType() {
    state = state.copyWith(gameType: null);
    return refresh();
  }

  /// Reloads page 1. Keeps the current rows on failure.
  Future<void> refresh() async {
    if (_disposed) return;
    final gen = ++_generation;
    state = state.copyWith(loading: true, loadingMore: false, error: null);
    try {
      final page = await _fetchPage(1);
      if (_disposed || gen != _generation) return;
      state = state.copyWith(
        items: page.items,
        page: 1,
        hasMore: page.hasMore,
        loading: false,
      );
    } catch (e) {
      if (_disposed || gen != _generation) return;
      debugPrint('Match history refresh failed: $e');
      state = state.copyWith(loading: false, error: apiErrorMessage(e));
    }
  }

  /// Appends the next page. Ignored while any request is in flight.
  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final gen = _generation;
    state = state.copyWith(loadingMore: true, error: null);
    try {
      final page = await _fetchPage(state.page + 1);
      if (_disposed || gen != _generation) return;
      final seen = {for (final i in state.items) i.matchId};
      state = state.copyWith(
        items: [
          ...state.items,
          for (final i in page.items)
            if (seen.add(i.matchId)) i,
        ],
        page: state.page + 1,
        hasMore: page.hasMore,
        loadingMore: false,
      );
    } catch (e) {
      if (_disposed || gen != _generation) return;
      state = state.copyWith(loadingMore: false, error: apiErrorMessage(e));
    }
  }

  Future<PaginatedMatchHistory> _fetchPage(int page) => _repo.fetchHistory(
    page: page,
    perPage: _perPage,
    gameType: state.gameType,
    mode: state.filter.mode,
    rankedOnly: state.filter.rankedOnly ? true : null,
  );
}

final matchHistoryProvider =
    NotifierProvider<MatchHistoryController, MatchHistoryState>(
      MatchHistoryController.new,
    );

// ---- Global Elo ------------------------------------------------------------

@immutable
class GlobalEloState {
  const GlobalEloState({this.board, this.error, this.loading = false});

  final GlobalEloLeaderboard? board;
  final String? error;
  final bool loading;
}

class GlobalEloController extends Notifier<GlobalEloState> {
  Future<void>? _inFlight;
  bool _disposed = false;

  MatchRepository get _repo => ref.read(matchRepositoryProvider);

  @override
  GlobalEloState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(refresh);
    return GlobalEloState(board: _repo.readEloCache(), loading: true);
  }

  Future<void> refresh() =>
      _inFlight ??= _fetch().whenComplete(() => _inFlight = null);

  Future<void> _fetch() async {
    if (_disposed) return;
    try {
      final fresh = await _repo.fetchGlobalEloLeaderboard();
      if (_disposed) return;
      state = GlobalEloState(board: fresh);
      await _repo.writeEloCache(fresh);
    } catch (e) {
      if (_disposed) return;
      debugPrint('Global Elo refresh failed: $e');
      state = GlobalEloState(board: state.board, error: apiErrorMessage(e));
    }
  }
}

final globalEloLeaderboardProvider =
    NotifierProvider<GlobalEloController, GlobalEloState>(
      GlobalEloController.new,
    );
