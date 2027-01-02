import 'package:flutter/foundation.dart';

import '../../mascot/domain/mascot_models.dart';
import '../../matches/domain/match_models.dart';
import 'daily_quests.dart';

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

bool _bool(Object? v) => v == true || v == 1 || v == 'true';

/// Accepts a bare object or a Laravel `{"data": {...}}` envelope.
Map<String, dynamic> _unwrap(Object? body) {
  final map = Map<String, dynamic>.from(body as Map);
  final data = map['data'];
  return data is Map ? Map<String, dynamic>.from(data) : map;
}

/// The player's server-side XP, level, rank, coins and streak snapshot.
@immutable
class PlayerProgression {
  const PlayerProgression({
    this.xp = 0,
    this.level = 1,
    this.currentLevelXp = 0,
    this.nextLevelXp = 100,
    this.progressPercent = 0,
    this.coins = 0,
    this.rankTier = 'E',
    this.eloRating = 0,
    this.peakElo = 0,
    this.rankedMatchesPlayed = 0,
    this.rankedWins = 0,
    this.eloBracket,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.streakFreezes = 0,
    this.dailyQuests,
    this.gamesPlayed = 0,
    this.gamesWon = 0,
    this.recentTransactions = const [],
    this.serverLoadout,
    this.licenseTier,
  });

  factory PlayerProgression.fromJson(Object? body) {
    final j = _unwrap(body);
    final tx = j['recent_transactions'];
    return PlayerProgression(
      xp: _int(j['xp']),
      level: _int(j['level']).clamp(1, 1 << 20),
      currentLevelXp: _int(j['current_level_xp']),
      nextLevelXp: _int(j['next_level_xp']),
      progressPercent: j['progress_percent'] is num
          ? (j['progress_percent'] as num).toDouble()
          : double.tryParse('${j['progress_percent'] ?? ''}') ?? 0,
      coins: _int(j['coins']),
      rankTier: '${j['rank_tier'] ?? 'E'}',
      eloRating: _int(j['elo_rating']),
      peakElo: _int(j['peak_elo']),
      rankedMatchesPlayed: _int(j['ranked_matches_played']),
      rankedWins: _int(j['ranked_wins']),
      eloBracket: j['elo_bracket'] is Map
          ? EloBracket.fromJson(j['elo_bracket'])
          : null,
      currentStreak: _int(j['current_streak']),
      longestStreak: _int(j['longest_streak']),
      streakFreezes: _int(j['streak_freezes']),
      dailyQuests: j['daily_quests'] is Map
          ? DailyQuests.fromJson(
              Map<String, dynamic>.from(j['daily_quests'] as Map),
            )
          : null,
      gamesPlayed: _int(j['games_played']),
      gamesWon: _int(j['games_won']),
      recentTransactions: tx is List
          ? [
              for (final e in tx)
                if (e is Map) Map<String, dynamic>.from(e),
            ]
          : const [],
      licenseTier: j['license_tier'] is String
          ? j['license_tier'] as String
          : null,
      serverLoadout: j['mascot_loadout'] is Map
          ? MascotLoadout.fromJson(
              Map<String, dynamic>.from(j['mascot_loadout'] as Map),
            )
          : null,
    );
  }

  /// Lifetime total. Never show it against [nextLevelXp].
  final int xp;
  final int level;

  /// XP earned inside the current level.
  final int currentLevelXp;

  /// Size of the current level: its XP from start to finish.
  final int nextLevelXp;
  final double progressPercent;
  final int coins;
  final String rankTier;
  final int eloRating;

  /// Highest Elo reached; 0 until the server sends it.
  final int peakElo;
  final int rankedMatchesPlayed;
  final int rankedWins;

  /// Null until the server sends `elo_bracket`.
  final EloBracket? eloBracket;
  final int currentStreak;
  final int longestStreak;

  /// Missed days the streak survives. One is earned every 7 streak days.
  final int streakFreezes;

  /// Null until the server sends them; only `/progression/me` does.
  final DailyQuests? dailyQuests;
  final int gamesPlayed;
  final int gamesWon;
  final List<Map<String, dynamic>> recentTransactions;

  /// The `mascot_loadout` as sent; null when the response had none
  /// (`record-match` does not send it).
  final MascotLoadout? serverLoadout;

  /// The equipped Guild License finish (e.g. `C-Rank`). Null until the server
  /// sends it; only `/progression/me` does.
  final String? licenseTier;

  MascotLoadout get mascotLoadout => serverLoadout ?? MascotLoadout.starter;

  /// 0..1 through the current level. The server may send 0..1 or 0..100.
  double get progress {
    if (progressPercent > 0) {
      final p = progressPercent > 1 ? progressPercent / 100 : progressPercent;
      return p.clamp(0.0, 1.0);
    }
    if (nextLevelXp <= 0) return 0;
    return (currentLevelXp / nextLevelXp).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
    'xp': xp,
    'level': level,
    'current_level_xp': currentLevelXp,
    'next_level_xp': nextLevelXp,
    'progress_percent': progressPercent,
    'coins': coins,
    'rank_tier': rankTier,
    'elo_rating': eloRating,
    'peak_elo': peakElo,
    'ranked_matches_played': rankedMatchesPlayed,
    'ranked_wins': rankedWins,
    'elo_bracket': ?eloBracket?.toJson(),
    'current_streak': currentStreak,
    'longest_streak': longestStreak,
    'streak_freezes': streakFreezes,
    'daily_quests': ?dailyQuests?.toJson(),
    'games_played': gamesPlayed,
    'games_won': gamesWon,
    'recent_transactions': recentTransactions,
    'mascot_loadout': ?serverLoadout?.toJson(),
    'license_tier': ?licenseTier,
  };
}

/// What one finished match paid out.
@immutable
class MatchAward {
  const MatchAward({
    this.xp = 0,
    this.coins = 0,
    this.streakBonusXp = 0,
    this.leveledUp = false,
    this.previousLevel = 1,
    this.newLevel = 1,
    this.reduced = false,
    this.rankedUp = false,
    this.newRank = '',
  });

  factory MatchAward.fromJson(Object? body) {
    if (body is! Map) return const MatchAward();
    final j = Map<String, dynamic>.from(body);
    return MatchAward(
      xp: _int(j['xp']),
      coins: _int(j['coins']),
      streakBonusXp: _int(j['streak_bonus_xp']),
      leveledUp: _bool(j['leveled_up']),
      previousLevel: _int(j['previous_level']),
      newLevel: _int(j['new_level']),
      reduced: _bool(j['reduced']),
      rankedUp: _bool(j['ranked_up']),
      newRank: '${j['new_rank'] ?? ''}',
    );
  }

  final int xp;
  final int coins;
  final int streakBonusXp;
  final bool leveledUp;
  final int previousLevel;
  final int newLevel;

  /// Past the day's full-reward plays of this game, so it paid a quarter.
  final bool reduced;
  final bool rankedUp;
  final String newRank;
}

@immutable
class RecordMatchResult {
  const RecordMatchResult({
    required this.duplicate,
    required this.awarded,
    required this.progression,
  });

  factory RecordMatchResult.fromJson(Object? body) {
    final j = _unwrap(body);
    return RecordMatchResult(
      duplicate: _bool(j['duplicate']),
      awarded: MatchAward.fromJson(j['awarded']),
      progression: PlayerProgression.fromJson(j['progression'] ?? const {}),
    );
  }

  final bool duplicate;
  final MatchAward awarded;
  final PlayerProgression progression;
}
