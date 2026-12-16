import 'package:flutter/foundation.dart';

import '../../mascot/domain/mascot_models.dart';

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

int? _intOrNull(Object? v) => v == null ? null : _int(v);

Map<String, dynamic> _map(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

List<Map<String, dynamic>> _maps(Object? v) => v is List
    ? [
        for (final e in v)
          if (e is Map) Map<String, dynamic>.from(e),
      ]
    : const [];

DateTime _date(Object? v) =>
    DateTime.tryParse('${v ?? ''}')?.toUtc() ??
    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

/// Where a rank sits relative to this week's cut lines.
enum LeagueZone {
  promotion,
  safe,
  demotion;

  static LeagueZone parse(Object? v) =>
      values.asNameMap()['$v'] ?? LeagueZone.safe;
}

/// How a settled week ended.
enum LeagueOutcome {
  promoted,
  stayed,
  demoted;

  static LeagueOutcome parse(Object? v) =>
      values.asNameMap()['$v'] ?? LeagueOutcome.stayed;
}

@immutable
class LeagueSeason {
  const LeagueSeason({
    required this.weekKey,
    required this.startsAt,
    required this.endsAt,
    required this.secondsRemaining,
  });

  factory LeagueSeason.fromJson(Map<String, dynamic> j) => LeagueSeason(
    weekKey: '${j['week_key'] ?? ''}',
    startsAt: _date(j['starts_at']),
    endsAt: _date(j['ends_at']),
    secondsRemaining: _int(j['seconds_remaining']),
  );

  final String weekKey;
  final DateTime startsAt;
  final DateTime endsAt;
  final int secondsRemaining;

  Map<String, dynamic> toJson() => {
    'week_key': weekKey,
    'starts_at': startsAt.toIso8601String(),
    'ends_at': endsAt.toIso8601String(),
    'seconds_remaining': secondsRemaining,
  };
}

@immutable
class LeagueTierInfo {
  const LeagueTierInfo({
    required this.level,
    required this.key,
    required this.name,
  });

  factory LeagueTierInfo.fromJson(Map<String, dynamic> j) => LeagueTierInfo(
    level: _int(j['level']).clamp(1, 6),
    key: '${j['key'] ?? 'bronze'}',
    name: '${j['name'] ?? 'Bronze Guild'}',
  );

  final int level;
  final String key;
  final String name;

  Map<String, dynamic> toJson() => {'level': level, 'key': key, 'name': name};
}

@immutable
class LeagueStanding {
  const LeagueStanding({
    required this.rank,
    required this.weeklyXp,
    required this.zone,
    required this.totalMembers,
  });

  factory LeagueStanding.fromJson(Map<String, dynamic> j) => LeagueStanding(
    rank: _int(j['rank']),
    weeklyXp: _int(j['weekly_xp']),
    zone: LeagueZone.parse(j['zone']),
    totalMembers: _int(j['total_members']),
  );

  final int rank;
  final int weeklyXp;
  final LeagueZone zone;
  final int totalMembers;

  Map<String, dynamic> toJson() => {
    'rank': rank,
    'weekly_xp': weeklyXp,
    'zone': zone.name,
    'total_members': totalMembers,
  };
}

@immutable
class LeagueZones {
  const LeagueZones({this.promotionCutoffRank, this.demotionStartRank});

  factory LeagueZones.fromJson(Map<String, dynamic> j) => LeagueZones(
    promotionCutoffRank: _intOrNull(j['promotion_cutoff_rank']),
    demotionStartRank: _intOrNull(j['demotion_start_rank']),
  );

  final int? promotionCutoffRank;
  final int? demotionStartRank;

  Map<String, dynamic> toJson() => {
    'promotion_cutoff_rank': promotionCutoffRank,
    'demotion_start_rank': demotionStartRank,
  };
}

@immutable
class LeagueEntry {
  const LeagueEntry({
    required this.rank,
    required this.displayName,
    required this.rankTier,
    required this.level,
    required this.weeklyXp,
    required this.zone,
    required this.isMe,
    this.mascotLoadout = MascotLoadout.starter,
  });

  factory LeagueEntry.fromJson(Map<String, dynamic> j) => LeagueEntry(
    rank: _int(j['rank']),
    displayName: '${j['display_name'] ?? 'Otaku'}',
    rankTier: '${j['rank_tier'] ?? 'E-Rank'}',
    level: _int(j['level']),
    weeklyXp: _int(j['weekly_xp']),
    zone: LeagueZone.parse(j['zone']),
    isMe: j['is_me'] == true,
    mascotLoadout: MascotLoadout.fromJson(
      j['mascot_loadout'] is Map ? _map(j['mascot_loadout']) : null,
    ),
  );

  final int rank;
  final String displayName;
  final String rankTier;
  final int level;
  final int weeklyXp;
  final LeagueZone zone;
  final bool isMe;
  final MascotLoadout mascotLoadout;

  Map<String, dynamic> toJson() => {
    'rank': rank,
    'display_name': displayName,
    'rank_tier': rankTier,
    'level': level,
    'weekly_xp': weeklyXp,
    'zone': zone.name,
    'is_me': isMe,
    'mascot_loadout': mascotLoadout.toJson(),
  };
}

/// A settled week: the unclaimed reward, and the core of a history row.
@immutable
class UnclaimedLeagueResult {
  const UnclaimedLeagueResult({
    required this.participantId,
    required this.weekKey,
    required this.previousTier,
    required this.newTier,
    required this.finalRank,
    required this.outcome,
    required this.rewardCoins,
  });

  factory UnclaimedLeagueResult.fromJson(Map<String, dynamic> j) =>
      UnclaimedLeagueResult(
        participantId: _int(j['participant_id']),
        weekKey: '${j['week_key'] ?? ''}',
        previousTier: _int(j['previous_tier']),
        newTier: _int(j['new_tier']),
        finalRank: _int(j['final_rank']),
        outcome: LeagueOutcome.parse(j['outcome']),
        rewardCoins: _int(j['reward_coins']),
      );

  final int participantId;
  final String weekKey;
  final int previousTier;
  final int newTier;
  final int finalRank;
  final LeagueOutcome outcome;
  final int rewardCoins;

  Map<String, dynamic> toJson() => {
    'participant_id': participantId,
    'week_key': weekKey,
    'previous_tier': previousTier,
    'new_tier': newTier,
    'final_rank': finalRank,
    'outcome': outcome.name,
    'reward_coins': rewardCoins,
  };
}

/// One settled week from `/leagues/history`.
@immutable
class LeagueHistoryItem {
  const LeagueHistoryItem({
    required this.participantId,
    required this.weekKey,
    required this.previousTier,
    required this.newTier,
    required this.finalRank,
    required this.outcome,
    required this.rewardCoins,
    required this.weeklyXp,
    required this.claimed,
  });

  factory LeagueHistoryItem.fromJson(Map<String, dynamic> j) {
    final r = UnclaimedLeagueResult.fromJson(j);
    return LeagueHistoryItem(
      participantId: r.participantId,
      weekKey: r.weekKey,
      previousTier: r.previousTier,
      newTier: r.newTier,
      finalRank: r.finalRank,
      outcome: r.outcome,
      rewardCoins: r.rewardCoins,
      weeklyXp: _int(j['weekly_xp']),
      claimed: j['claimed'] == true,
    );
  }

  final int participantId;
  final String weekKey;
  final int previousTier;
  final int newTier;
  final int finalRank;
  final LeagueOutcome outcome;
  final int rewardCoins;
  final int weeklyXp;
  final bool claimed;
}

/// What `/leagues/claim-reward` answered. [coins] is the new balance, null
/// when there was nothing left to claim.
@immutable
class LeagueClaim {
  const LeagueClaim({required this.claimed, this.coins});

  factory LeagueClaim.fromJson(Map<String, dynamic> j) =>
      LeagueClaim(claimed: j['claimed'] == true, coins: _intOrNull(j['coins']));

  final bool claimed;
  final int? coins;
}

/// Everything `/leagues/current` returns.
@immutable
class LeagueSnapshot {
  const LeagueSnapshot({
    required this.season,
    required this.tier,
    required this.myStanding,
    required this.zones,
    required this.leaderboard,
    this.unclaimedResult,
  });

  factory LeagueSnapshot.fromJson(Map<String, dynamic> j) => LeagueSnapshot(
    season: LeagueSeason.fromJson(_map(j['season'])),
    tier: LeagueTierInfo.fromJson(_map(j['tier'])),
    myStanding: LeagueStanding.fromJson(_map(j['my_standing'])),
    zones: LeagueZones.fromJson(_map(j['zones'])),
    leaderboard: [
      for (final e in _maps(j['leaderboard'])) LeagueEntry.fromJson(e),
    ],
    unclaimedResult: j['unclaimed_result'] is Map
        ? UnclaimedLeagueResult.fromJson(_map(j['unclaimed_result']))
        : null,
  );

  final LeagueSeason season;
  final LeagueTierInfo tier;
  final LeagueStanding myStanding;
  final LeagueZones zones;
  final List<LeagueEntry> leaderboard;
  final UnclaimedLeagueResult? unclaimedResult;

  LeagueSnapshot withoutUnclaimedResult() => LeagueSnapshot(
    season: season,
    tier: tier,
    myStanding: myStanding,
    zones: zones,
    leaderboard: leaderboard,
  );

  Map<String, dynamic> toJson() => {
    'season': season.toJson(),
    'tier': tier.toJson(),
    'my_standing': myStanding.toJson(),
    'zones': zones.toJson(),
    'leaderboard': [for (final e in leaderboard) e.toJson()],
    'unclaimed_result': unclaimedResult?.toJson(),
  };
}
