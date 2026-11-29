import 'arcade_state.dart';
import 'date_key.dart';

typedef JsonMap = Map<String, Object?>;

/// Streak data from the pre-v1 `StreakModel` box.
class LegacyStreak {
  const LegacyStreak({required this.currentStreak, this.lastPlayedDate});

  final int currentStreak;
  final DateTime? lastPlayedDate;
}

/// Pure schema migrations. Add `vN -> vN+1` steps to [_steps] with a test.
abstract final class ArcadeStateMigrations {
  /// Keyed by source version; each step returns JSON at version + 1.
  static final Map<int, JsonMap Function(JsonMap)> _steps = {
    1: v1ToV2,
    2: v2ToV3,
    3: v3ToV4,
  };

  /// v2 adds an extensible `bonusModes` map (mode id -> streak, high score,
  /// daily completion key). Every v1 section is carried over untouched.
  static JsonMap v1ToV2(JsonMap json) => {
    ...json,
    'bonusModes': json['bonusModes'] is Map
        ? json['bonusModes']
        : <String, Object?>{},
    'schemaVersion': 2,
  };

  /// v3 adds the `posterSnipe` round. Everything else is carried over.
  static JsonMap v2ToV3(JsonMap json) => {
    ...json,
    'posterSnipe': json['posterSnipe'] is Map
        ? json['posterSnipe']
        : <String, Object?>{},
    'schemaVersion': 3,
  };

  /// v4 adds the `emojiPlot` round. Everything else is carried over.
  static JsonMap v3ToV4(JsonMap json) => {
    ...json,
    'emojiPlot': json['emojiPlot'] is Map
        ? json['emojiPlot']
        : <String, Object?>{},
    'schemaVersion': 4,
  };

  /// Builds the first v1 state, importing the legacy streak so existing users
  /// keep it. A streak without a last-played date is treated as last won
  /// yesterday, so the next win continues it instead of resetting.
  static JsonMap v1FromLegacy(LegacyStreak? legacy, DateTime now) {
    final streak = legacy == null || legacy.currentStreak < 0
        ? 0
        : legacy.currentStreak;
    String? lastWin;
    if (streak > 0) {
      final played = legacy!.lastPlayedDate;
      lastWin = played == null ? yesterdayKeyOf(now) : dateKeyOf(played);
    }
    return ArcadeState(
      schemaVersion: 1,
      dailyDrop: DailyDropState(
        streak: streak,
        bestStreak: streak,
        lastWinDateKey: lastWin,
      ),
    ).toJson();
  }

  /// Runs every step from the stored version up to [kArcadeSchemaVersion].
  /// Throws [StateError] if a step is missing.
  static JsonMap upgrade(JsonMap json) {
    var current = json;
    var version = current['schemaVersion'] is num
        ? (current['schemaVersion'] as num).toInt()
        : 1;
    while (version < kArcadeSchemaVersion) {
      final step = _steps[version];
      if (step == null) throw StateError('No migration from v$version');
      current = step(current);
      version++;
      current = {...current, 'schemaVersion': version};
    }
    return current;
  }
}
