import 'package:flutter/material.dart';

import '../../progression/domain/player_progression.dart';
import 'passport_stats.dart';

/// Hunter-guild rank, E up to Monarch.
enum GuildRank {
  e('E', 'E-Rank'),
  d('D', 'D-Rank'),
  c('C', 'C-Rank'),
  b('B', 'B-Rank'),
  a('A', 'A-Rank'),
  s('S', 'S-Rank'),
  monarch('S+', 'Monarch');

  const GuildRank(this.letter, this.label);

  final String letter;
  final String label;
}

/// One earned (or locked) stamp on the license back.
class GuildAchievement {
  const GuildAchievement(this.icon, this.label, {required this.earned});

  final IconData icon;
  final String label;
  final bool earned;
}

/// Collectible-card view of [PassportStats]: rank, level, archetype and the
/// back-of-card stats. Pure and derived, so it needs no storage of its own.
class GuildProfile {
  const GuildProfile({
    required this.rank,
    required this.level,
    required this.xpProgress,
    required this.archetype,
    required this.serial,
    required this.statBars,
    required this.highlight,
    required this.streak,
    this.xp,
    this.nextLevelXp,
  });

  /// Matches the server tier ("C", "C-Rank", "Monarch", "S+") to a rank.
  static GuildRank? parseRank(String tier) {
    final key = tier.trim().toLowerCase().replaceAll('-rank', '');
    for (final r in GuildRank.values) {
      if (r.letter.toLowerCase() == key || r.label.toLowerCase() == key) {
        return r;
      }
    }
    return null;
  }

  /// With [progression], level, rank, XP bar and streak are the live server
  /// values; the rest stays derived from [stats].
  factory GuildProfile.from(
    PassportStats stats, {
    String? archetype,
    PlayerProgression? progression,
  }) {
    final base = GuildProfile._derive(stats, archetype: archetype);
    if (progression == null) return base;
    return GuildProfile(
      rank: parseRank(progression.rankTier) ?? base.rank,
      level: progression.level,
      xpProgress: progression.progress,
      archetype: base.archetype,
      serial: base.serial,
      statBars: base.statBars,
      highlight: base.highlight,
      streak: progression.currentStreak,
      xp: progression.xp,
      nextLevelXp: progression.nextLevelXp,
    );
  }

  factory GuildProfile._derive(PassportStats stats, {String? archetype}) {
    final perkAvg = stats.perks.values.fold<int>(0, (a, b) => a + b) / 4;
    final stampPct = 100 * stats.stampCount / stats.stampTotal;
    final power = (perkAvg + stampPct) / 2;

    final xp = stats.stampCount * 100 + stats.bestStreak * 20 + perkAvg.round();
    const xpPerLevel = 150;

    final p = stats.perks;
    final bars = <(String, int)>[
      ('Poster Eye', p.iq),
      ('Trivia IQ', ((p.iq + p.heart) / 2).round()),
      ('Party Chaos', p.chaos),
      ('Win Rate', perkAvg.round()),
    ];

    return GuildProfile(
      rank: rankForPower(power),
      level: xp ~/ xpPerLevel + 1,
      xpProgress: (xp % xpPerLevel) / xpPerLevel,
      archetype: archetype ?? defaultArchetype(stats),
      serial: 'GLD-${stats.guestCode}',
      statBars: bars,
      highlight: stats.bestStreak > 0
          ? 'Best streak: ${stats.bestStreak} '
                '${stats.bestStreak == 1 ? 'day' : 'days'} · '
                'twin ${stats.twin.name}'
          : 'First quest still ahead · twin ${stats.twin.name}',
      streak: stats.currentStreak,
    );
  }

  static const List<String> archetypes = [
    'Shonen Menace',
    'Slice-of-Life Scholar',
    'Plot-Armor Tactician',
    'Gacha Goblin',
    'Isekai Truck Survivor',
    'Filler Arc Enjoyer',
  ];

  static GuildRank rankForPower(double power) {
    if (power < 20) return GuildRank.e;
    if (power < 35) return GuildRank.d;
    if (power < 50) return GuildRank.c;
    if (power < 65) return GuildRank.b;
    if (power < 80) return GuildRank.a;
    if (power < 92) return GuildRank.s;
    return GuildRank.monarch;
  }

  /// The title that fits the player's strongest perk.
  static String defaultArchetype(PassportStats stats) {
    final p = stats.perks;
    final top = [
      p.iq,
      p.chaos,
      p.greed,
      p.heart,
    ].reduce((a, b) => a > b ? a : b);
    if (top == p.chaos) return archetypes[0];
    if (top == p.heart) return archetypes[1];
    if (top == p.iq) return archetypes[2];
    return archetypes[3];
  }

  final GuildRank rank;
  final int level;

  /// 0..1 through the current level.
  final double xpProgress;
  final String archetype;
  final String serial;
  final List<(String, int)> statBars;
  final String highlight;
  final int streak;

  /// Live totals, only when backed by server progression.
  final int? xp;
  final int? nextLevelXp;
}
