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
  static final Map<int, JsonMap Function(JsonMap)> _steps = {};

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
