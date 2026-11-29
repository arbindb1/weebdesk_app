import 'package:flutter/material.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../domain/arcade_mode.dart';

/// Per-mode accent, copy, and passport mapping.
extension ArcadeModeStyle on ArcadeMode {
  Color accent(ArcadeTokens t) => switch (this) {
    ArcadeMode.dailyDrop => t.dailyDrop,
    ArcadeMode.malClash => t.malClash,
    ArcadeMode.arena1v1 => t.arena,
    ArcadeMode.redFlagScanner => t.redFlag,
    ArcadeMode.tierList => t.tierList,
    ArcadeMode.blindRank => t.blindRank,
  };

  IconData get icon => switch (this) {
    ArcadeMode.dailyDrop => Icons.music_note_rounded,
    ArcadeMode.malClash => Icons.swap_vert_rounded,
    ArcadeMode.arena1v1 => Icons.emoji_events_rounded,
    ArcadeMode.redFlagScanner => Icons.flag_rounded,
    ArcadeMode.tierList => Icons.leaderboard_rounded,
    ArcadeMode.blindRank => Icons.visibility_off_rounded,
  };

  String get tagline => switch (this) {
    ArcadeMode.dailyDrop => 'Name the opening in 1s, 2s, 4s.',
    ArcadeMode.malClash => 'Higher or lower on MAL score.',
    ArcadeMode.arena1v1 => 'Bracket your faves down to one.',
    ArcadeMode.redFlagScanner => 'Get your anime red flags diagnosed.',
    ArcadeMode.tierList => 'Rank the season, S to F.',
    ArcadeMode.blindRank => 'Lock a top 5 before you see what is next.',
  };

  String? get route => switch (this) {
    ArcadeMode.dailyDrop => '/arcade/daily-drop',
    ArcadeMode.malClash => '/arcade/mal-clash',
    ArcadeMode.redFlagScanner => '/arcade/red-flag-scanner',
    ArcadeMode.tierList => '/arcade/tier-list',
    ArcadeMode.arena1v1 => '/arcade/arena',
    ArcadeMode.blindRank => '/arcade/blind-rank',
  };

  PassportStamp? get stamp => switch (this) {
    ArcadeMode.dailyDrop => PassportStamp.dailyDrop,
    ArcadeMode.malClash => PassportStamp.malClash,
    ArcadeMode.arena1v1 => PassportStamp.arena,
    ArcadeMode.redFlagScanner => PassportStamp.redFlag,
    ArcadeMode.tierList || ArcadeMode.blindRank => null,
  };
}

extension PassportStampMode on PassportStamp {
  ArcadeMode get mode => switch (this) {
    PassportStamp.dailyDrop => ArcadeMode.dailyDrop,
    PassportStamp.malClash => ArcadeMode.malClash,
    PassportStamp.arena => ArcadeMode.arena1v1,
    PassportStamp.redFlag => ArcadeMode.redFlagScanner,
  };
}
