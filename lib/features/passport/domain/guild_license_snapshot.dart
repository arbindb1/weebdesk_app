import 'package:flutter/foundation.dart';

import '../../mascot/domain/mascot_models.dart';
import '../../progression/domain/player_progression.dart';
import 'guild_card_tier_theme.dart';
import 'guild_profile.dart';

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

String _str(Object? v, String fallback) {
  final s = v?.toString().trim() ?? '';
  return s.isEmpty ? fallback : s;
}

/// Everything needed to draw any player's Guild License. Pure data, so the
/// same card renders the owner's profile, a share preview and a feed post.
@immutable
class GuildLicenseSnapshot {
  const GuildLicenseSnapshot({
    this.displayName = 'Adventurer',
    this.guildId = 'GLD-0000',
    this.level = 1,
    this.rankTier = 'E-Rank',
    this.xp = 0,
    this.nextLevelXp = 100,
    this.xpProgress = 0,
    this.currentStreak = 0,
    this.eloRating = 0,
    this.peakElo = 0,
    this.eloBracketName = '',
    this.archetypeTitle = 'Guild Member',
    this.gamesPlayed = 0,
    this.gamesWon = 0,
    this.mascotLoadout = MascotLoadout.starter,
  });

  /// The owner's live card.
  factory GuildLicenseSnapshot.fromProfile(
    GuildProfile profile, {
    required String displayName,
    required PlayerProgression progression,
    required MascotLoadout loadout,
  }) => GuildLicenseSnapshot(
    displayName: displayName,
    guildId: profile.serial,
    level: profile.level,
    rankTier: profile.rank.label,
    xp: progression.xp,
    nextLevelXp: progression.nextLevelXp,
    xpProgress: profile.xpProgress,
    currentStreak: profile.streak,
    eloRating: progression.eloRating,
    peakElo: progression.peakElo,
    eloBracketName: progression.eloBracket?.name ?? '',
    archetypeTitle: profile.archetype,
    gamesPlayed: progression.gamesPlayed,
    gamesWon: progression.gamesWon,
    mascotLoadout: loadout,
  );

  /// Reads new posts and legacy `guild_license` posts (which only carry
  /// `rank`, `archetype`, `streak`, `xp_pct`, ...). Never throws.
  factory GuildLicenseSnapshot.fromMetadataJson(
    Map<String, dynamic>? json, {
    String? fallbackAuthorName,
  }) {
    final j = json ?? const <String, dynamic>{};
    final level = _int(j['level']).clamp(1, 1 << 20);
    final xp = _int(j['xp']);
    final next = _int(j['next_level_xp']);
    final pct = j['xp_pct'];
    final progress = pct != null
        ? (_int(pct) / 100).clamp(0.0, 1.0)
        : (next > 0 ? (xp / next).clamp(0.0, 1.0) : 0.0);
    final loadout = j['mascot_loadout'];
    return GuildLicenseSnapshot(
      displayName: _str(
        j['display_name'],
        _str(fallbackAuthorName, 'Adventurer'),
      ),
      guildId: _str(j['guild_id'], 'GLD-0000'),
      level: level,
      rankTier: _str(
        j['rank_tier'],
        _str(j['rank_label'], GuildCardTierTheme.rankForLevel(level).label),
      ),
      xp: xp,
      nextLevelXp: next,
      xpProgress: progress.toDouble(),
      currentStreak: _int(j['current_streak'] ?? j['streak']),
      eloRating: _int(j['elo_rating']),
      peakElo: _int(j['peak_elo']),
      eloBracketName: _str(j['elo_bracket_name'], ''),
      archetypeTitle: _str(
        j['archetype_title'] ?? j['archetype'],
        'Guild Member',
      ),
      gamesPlayed: _int(j['games_played']),
      gamesWon: _int(j['games_won']),
      mascotLoadout: loadout is Map
          ? MascotLoadout.fromJson(Map<String, dynamic>.from(loadout))
          : MascotLoadout.starter,
    );
  }

  final String displayName;
  final String guildId;
  final int level;
  final String rankTier;
  final int xp;
  final int nextLevelXp;

  /// 0..1 progress through the current level.
  final double xpProgress;
  final int currentStreak;
  final int eloRating;

  /// 0 / empty on legacy posts that predate Elo brackets.
  final int peakElo;
  final String eloBracketName;
  final String archetypeTitle;
  final int gamesPlayed;
  final int gamesWon;
  final MascotLoadout mascotLoadout;

  GuildRank get rank =>
      GuildProfile.parseRank(rankTier) ??
      GuildCardTierTheme.rankForLevel(level);

  /// Whole percent, 0 when nothing has been played.
  int get winRatePercent => gamesPlayed <= 0
      ? 0
      : (100 * gamesWon / gamesPlayed).round().clamp(0, 100);

  GuildLicenseSnapshot copyWith({int? level, String? rankTier}) =>
      GuildLicenseSnapshot(
        displayName: displayName,
        guildId: guildId,
        level: level ?? this.level,
        rankTier: rankTier ?? this.rankTier,
        xp: xp,
        nextLevelXp: nextLevelXp,
        xpProgress: xpProgress,
        currentStreak: currentStreak,
        eloRating: eloRating,
        peakElo: peakElo,
        eloBracketName: eloBracketName,
        archetypeTitle: archetypeTitle,
        gamesPlayed: gamesPlayed,
        gamesWon: gamesWon,
        mascotLoadout: mascotLoadout,
      );

  /// The `metadata` of a `guild_license` post. Legacy keys stay so older app
  /// versions can still draw their mini card.
  Map<String, dynamic> toMetadataJson() => {
    'display_name': displayName,
    'guild_id': guildId,
    'level': level,
    'rank_tier': rankTier,
    'xp': xp,
    'next_level_xp': nextLevelXp,
    'xp_pct': (xpProgress * 100).round(),
    'current_streak': currentStreak,
    'elo_rating': eloRating,
    'peak_elo': peakElo,
    'elo_bracket_name': eloBracketName,
    'archetype_title': archetypeTitle,
    'games_played': gamesPlayed,
    'games_won': gamesWon,
    'mascot_loadout': mascotLoadout.toJson(),
    'rank': rank.letter,
    'rank_label': rank.label,
    'archetype': archetypeTitle,
    'streak': currentStreak,
  };
}
