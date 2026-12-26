import 'package:flutter/foundation.dart';

import '../../mascot/domain/mascot_models.dart';

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

int? _intOrNull(Object? v) =>
    v == null ? null : (v is num ? v.toInt() : int.tryParse('$v'));

double _double(Object? v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

bool _bool(Object? v) => v == true || v == 1 || v == 'true';

String _str(Object? v, [String fallback = '']) {
  final s = v?.toString().trim() ?? '';
  return s.isEmpty ? fallback : s;
}

Map<String, dynamic>? _map(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : null;

List<Map<String, dynamic>> _list(Object? v) => v is List
    ? [
        for (final e in v)
          if (e is Map) Map<String, dynamic>.from(e),
      ]
    : const [];

DateTime? _date(Object? v) => DateTime.tryParse('${v ?? ''}')?.toLocal();

MascotLoadout _loadout(Object? v) {
  final m = _map(v);
  return m == null ? MascotLoadout.starter : MascotLoadout.fromJson(m);
}

/// Elo band the player sits in. [nextElo] is null at the top bracket.
@immutable
class EloBracket {
  const EloBracket({
    this.key = 'guild_novice',
    this.name = 'Guild Novice',
    this.minElo = 0,
    this.nextElo,
  });

  factory EloBracket.fromJson(Object? body) {
    final j = _map(body);
    if (j == null) return const EloBracket();
    return EloBracket(
      key: _str(j['key'], 'guild_novice'),
      name: _str(j['name'], 'Guild Novice'),
      minElo: _int(j['min_elo']),
      nextElo: _intOrNull(j['next_elo']),
    );
  }

  final String key;
  final String name;
  final int minElo;
  final int? nextElo;

  bool get isMax => nextElo == null;

  /// 0..1 from this bracket's floor to the next one.
  double progressFor(int elo) {
    final next = nextElo;
    if (next == null || next <= minElo) return 1;
    return ((elo - minElo) / (next - minElo)).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
    'key': key,
    'name': name,
    'min_elo': minElo,
    'next_elo': nextElo,
  };
}

@immutable
class MatchOpponent {
  const MatchOpponent({
    this.displayName = 'Adventurer',
    this.rankTier = 'E',
    this.level = 1,
    this.eloRating = 0,
    this.mascotLoadout = MascotLoadout.starter,
  });

  factory MatchOpponent.fromJson(Map<String, dynamic> j) => MatchOpponent(
    displayName: _str(j['display_name'], 'Adventurer'),
    rankTier: _str(j['rank_tier'], 'E'),
    level: _int(j['level']).clamp(1, 1 << 20),
    eloRating: _int(j['elo_rating']),
    mascotLoadout: _loadout(j['mascot_loadout']),
  );

  final String displayName;
  final String rankTier;
  final int level;
  final int eloRating;
  final MascotLoadout mascotLoadout;
}

enum MatchResult { win, loss, draw }

@immutable
class MatchHistoryItem {
  const MatchHistoryItem({
    required this.matchId,
    required this.gameType,
    this.mode = 'solo',
    this.isRanked = false,
    this.result = MatchResult.loss,
    this.score = 0,
    this.eloBefore,
    this.eloAfter,
    this.eloDelta,
    this.xpEarned = 0,
    this.coinsEarned = 0,
    this.playedAt,
    this.opponent,
  });

  factory MatchHistoryItem.fromJson(Map<String, dynamic> j) {
    final opp = _map(j['opponent']);
    return MatchHistoryItem(
      matchId: _str(j['match_id'] ?? j['id']),
      gameType: _str(j['game_type'], 'unknown'),
      mode: _str(j['mode'], 'solo'),
      isRanked: _bool(j['is_ranked']),
      result: switch (_str(j['result']).toLowerCase()) {
        'win' || 'won' => MatchResult.win,
        'draw' || 'tie' => MatchResult.draw,
        _ => MatchResult.loss,
      },
      score: _int(j['score']),
      eloBefore: _intOrNull(j['elo_before']),
      eloAfter: _intOrNull(j['elo_after']),
      eloDelta: _intOrNull(j['elo_delta']),
      xpEarned: _int(j['xp_earned']),
      coinsEarned: _int(j['coins_earned']),
      playedAt: _date(j['played_at']),
      opponent: opp == null ? null : MatchOpponent.fromJson(opp),
    );
  }

  final String matchId;
  final String gameType;
  final String mode;
  final bool isRanked;
  final MatchResult result;
  final int score;
  final int? eloBefore;
  final int? eloAfter;
  final int? eloDelta;
  final int xpEarned;
  final int coinsEarned;
  final DateTime? playedAt;
  final MatchOpponent? opponent;
}

@immutable
class PaginatedMatchHistory {
  const PaginatedMatchHistory({
    this.items = const [],
    this.currentPage = 0,
    this.lastPage = 0,
    this.hasMore = false,
  });

  factory PaginatedMatchHistory.fromJson(Object? body) {
    final root = _map(body) ?? const <String, dynamic>{};
    final data = root['data'];
    final rows = data is List ? data : (_map(data)?['items'] ?? root['items']);
    final meta = _map(root['meta']) ?? _map(root['pagination']) ?? root;
    final current = _int(meta['current_page']);
    final last = _int(meta['last_page']);
    return PaginatedMatchHistory(
      items: [for (final r in _list(rows)) MatchHistoryItem.fromJson(r)],
      currentPage: current,
      lastPage: last,
      hasMore: meta.containsKey('has_more')
          ? _bool(meta['has_more'])
          : current < last,
    );
  }

  final List<MatchHistoryItem> items;
  final int currentPage;
  final int lastPage;
  final bool hasMore;
}

@immutable
class MatchStatsSummary {
  const MatchStatsSummary({
    this.eloRating = 0,
    this.peakElo = 0,
    this.eloBracket = const EloBracket(),
    this.rankedMatchesPlayed = 0,
    this.rankedWins = 0,
    this.rankedWinRate = 0,
    this.totalMatches = 0,
    this.totalWins = 0,
    this.overallWinRate = 0,
  });

  factory MatchStatsSummary.fromJson(Map<String, dynamic> j) =>
      MatchStatsSummary(
        eloRating: _int(j['elo_rating']),
        peakElo: _int(j['peak_elo']),
        eloBracket: EloBracket.fromJson(j['elo_bracket']),
        rankedMatchesPlayed: _int(j['ranked_matches_played']),
        rankedWins: _int(j['ranked_wins']),
        rankedWinRate: _double(j['ranked_win_rate']),
        totalMatches: _int(j['total_matches']),
        totalWins: _int(j['total_wins']),
        overallWinRate: _double(j['overall_win_rate']),
      );

  final int eloRating;
  final int peakElo;
  final EloBracket eloBracket;
  final int rankedMatchesPlayed;
  final int rankedWins;
  final double rankedWinRate;
  final int totalMatches;
  final int totalWins;
  final double overallWinRate;

  int get rankedLosses =>
      (rankedMatchesPlayed - rankedWins).clamp(0, rankedMatchesPlayed);

  Map<String, dynamic> toJson() => {
    'elo_rating': eloRating,
    'peak_elo': peakElo,
    'elo_bracket': eloBracket.toJson(),
    'ranked_matches_played': rankedMatchesPlayed,
    'ranked_wins': rankedWins,
    'ranked_win_rate': rankedWinRate,
    'total_matches': totalMatches,
    'total_wins': totalWins,
    'overall_win_rate': overallWinRate,
  };
}

@immutable
class PerGameStat {
  const PerGameStat({
    required this.gameType,
    this.played = 0,
    this.wins = 0,
    this.winRate = 0,
    this.bestScore = 0,
    this.lastPlayedAt,
  });

  factory PerGameStat.fromJson(Map<String, dynamic> j) => PerGameStat(
    gameType: _str(j['game_type'], 'unknown'),
    played: _int(j['played']),
    wins: _int(j['wins']),
    winRate: _double(j['win_rate']),
    bestScore: _int(j['best_score']),
    lastPlayedAt: _date(j['last_played_at']),
  );

  final String gameType;
  final int played;
  final int wins;
  final double winRate;
  final int bestScore;
  final DateTime? lastPlayedAt;

  Map<String, dynamic> toJson() => {
    'game_type': gameType,
    'played': played,
    'wins': wins,
    'win_rate': winRate,
    'best_score': bestScore,
    'last_played_at': lastPlayedAt?.toUtc().toIso8601String(),
  };
}

@immutable
class EloTrendPoint {
  const EloTrendPoint({
    required this.matchId,
    required this.eloAfter,
    this.eloDelta = 0,
    this.playedAt,
  });

  factory EloTrendPoint.fromJson(Map<String, dynamic> j) => EloTrendPoint(
    matchId: _str(j['match_id']),
    eloAfter: _int(j['elo_after']),
    eloDelta: _int(j['elo_delta']),
    playedAt: _date(j['played_at']),
  );

  final String matchId;
  final int eloAfter;
  final int eloDelta;
  final DateTime? playedAt;

  Map<String, dynamic> toJson() => {
    'match_id': matchId,
    'elo_after': eloAfter,
    'elo_delta': eloDelta,
    'played_at': playedAt?.toUtc().toIso8601String(),
  };
}

@immutable
class MatchStatsSnapshot {
  const MatchStatsSnapshot({
    this.summary = const MatchStatsSummary(),
    this.perGame = const [],
    this.eloTrend = const [],
  });

  factory MatchStatsSnapshot.fromJson(Object? body) {
    final root = _map(body) ?? const <String, dynamic>{};
    final j = _map(root['data']) ?? root;
    return MatchStatsSnapshot(
      summary: MatchStatsSummary.fromJson(_map(j['summary']) ?? const {}),
      perGame: [for (final r in _list(j['per_game'])) PerGameStat.fromJson(r)],
      eloTrend: [
        for (final r in _list(j['elo_trend'])) EloTrendPoint.fromJson(r),
      ],
    );
  }

  final MatchStatsSummary summary;
  final List<PerGameStat> perGame;
  final List<EloTrendPoint> eloTrend;

  Map<String, dynamic> toJson() => {
    'summary': summary.toJson(),
    'per_game': [for (final g in perGame) g.toJson()],
    'elo_trend': [for (final p in eloTrend) p.toJson()],
  };
}

@immutable
class GlobalEloEntry {
  const GlobalEloEntry({
    required this.rank,
    this.displayName = 'Adventurer',
    this.rankTier = 'E',
    this.level = 1,
    this.eloRating = 0,
    this.peakElo = 0,
    this.eloBracket = const EloBracket(),
    this.rankedWins = 0,
    this.mascotLoadout = MascotLoadout.starter,
    this.isMe = false,
  });

  factory GlobalEloEntry.fromJson(Map<String, dynamic> j) => GlobalEloEntry(
    rank: _int(j['rank']),
    displayName: _str(j['display_name'], 'Adventurer'),
    rankTier: _str(j['rank_tier'], 'E'),
    level: _int(j['level']).clamp(1, 1 << 20),
    eloRating: _int(j['elo_rating']),
    peakElo: _int(j['peak_elo']),
    eloBracket: EloBracket.fromJson(j['elo_bracket']),
    rankedWins: _int(j['ranked_wins']),
    mascotLoadout: _loadout(j['mascot_loadout']),
    isMe: _bool(j['is_me']),
  );

  final int rank;
  final String displayName;
  final String rankTier;
  final int level;
  final int eloRating;
  final int peakElo;
  final EloBracket eloBracket;
  final int rankedWins;
  final MascotLoadout mascotLoadout;
  final bool isMe;

  Map<String, dynamic> toJson() => {
    'rank': rank,
    'display_name': displayName,
    'rank_tier': rankTier,
    'level': level,
    'elo_rating': eloRating,
    'peak_elo': peakElo,
    'elo_bracket': eloBracket.toJson(),
    'ranked_wins': rankedWins,
    'mascot_loadout': mascotLoadout.toJson(),
    'is_me': isMe,
  };
}

@immutable
class MyEloRank {
  const MyEloRank({
    this.rank,
    this.eloRating = 0,
    this.peakElo = 0,
    this.eloBracket = const EloBracket(),
    this.totalPlayers = 0,
  });

  factory MyEloRank.fromJson(Map<String, dynamic> j) => MyEloRank(
    rank: _intOrNull(j['rank']),
    eloRating: _int(j['elo_rating']),
    peakElo: _int(j['peak_elo']),
    eloBracket: EloBracket.fromJson(j['elo_bracket']),
    totalPlayers: _int(j['total_players']),
  );

  final int? rank;
  final int eloRating;
  final int peakElo;
  final EloBracket eloBracket;
  final int totalPlayers;

  /// Whole percent, or null when it cannot be computed safely.
  int? get topPercent {
    final r = rank;
    if (r == null || r <= 0 || totalPlayers <= 0) return null;
    return (100 * r / totalPlayers).ceil().clamp(1, 100);
  }

  Map<String, dynamic> toJson() => {
    'rank': rank,
    'elo_rating': eloRating,
    'peak_elo': peakElo,
    'elo_bracket': eloBracket.toJson(),
    'total_players': totalPlayers,
  };
}

@immutable
class GlobalEloLeaderboard {
  const GlobalEloLeaderboard({this.entries = const [], this.myRank});

  factory GlobalEloLeaderboard.fromJson(Object? body) {
    final root = _map(body) ?? const <String, dynamic>{};
    final data = root['data'];
    final j = data is Map ? Map<String, dynamic>.from(data) : root;
    final rows = data is List ? data : (j['entries'] ?? j['leaderboard']);
    final me = _map(j['my_rank'] ?? root['my_rank']);
    return GlobalEloLeaderboard(
      entries: [for (final r in _list(rows)) GlobalEloEntry.fromJson(r)],
      myRank: me == null ? null : MyEloRank.fromJson(me),
    );
  }

  final List<GlobalEloEntry> entries;
  final MyEloRank? myRank;

  Map<String, dynamic> toJson() => {
    'entries': [for (final e in entries) e.toJson()],
    'my_rank': myRank?.toJson(),
  };
}
