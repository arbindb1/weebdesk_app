import 'package:flutter/foundation.dart';

import 'date_key.dart';

/// Current on-disk schema version.
const int kArcadeSchemaVersion = 1;

enum DailyDropStatus { playing, won, lost }

/// The four modes that stamp the Otaku Passport.
enum PassportStamp { dailyDrop, malClash, arena, redFlag }

int _int(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;
String? _str(Object? v) => v is String ? v : null;
DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
Map<String, Object?> _map(Object? v) =>
    v is Map ? v.cast<String, Object?>() : const <String, Object?>{};

@immutable
class DailyDropState {
  const DailyDropState({
    this.dateKey,
    this.puzzleId,
    this.guesses = const [],
    this.clipStage = 0,
    this.status = DailyDropStatus.playing,
    this.streak = 0,
    this.bestStreak = 0,
    this.lastWinDateKey,
  });

  factory DailyDropState.fromJson(Map<String, Object?> json) {
    final rawGuesses = json['guesses'];
    return DailyDropState(
      dateKey: _str(json['dateKey']),
      puzzleId: _str(json['puzzleId']),
      guesses: rawGuesses is List
          ? List.unmodifiable(rawGuesses.whereType<String>())
          : const [],
      clipStage: _int(json['clipStage']).clamp(0, 2),
      status: DailyDropStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => DailyDropStatus.playing,
      ),
      streak: _int(json['streak']),
      bestStreak: _int(json['bestStreak']),
      lastWinDateKey: _str(json['lastWinDateKey']),
    );
  }

  final String? dateKey;
  final String? puzzleId;
  final List<String> guesses;

  /// 0, 1, 2 -> 1s, 2s, 4s clip.
  final int clipStage;
  final DailyDropStatus status;
  final int streak;
  final int bestStreak;
  final String? lastWinDateKey;

  bool get isFinished => status != DailyDropStatus.playing;

  /// Clears puzzle progress for [dateKey]; keeps streak data.
  DailyDropState startDay(String dateKey) => DailyDropState(
    dateKey: dateKey,
    streak: streak,
    bestStreak: bestStreak,
    lastWinDateKey: lastWinDateKey,
  );

  DailyDropState copyWith({
    String? puzzleId,
    List<String>? guesses,
    int? clipStage,
    DailyDropStatus? status,
    int? streak,
    int? bestStreak,
    String? lastWinDateKey,
  }) {
    return DailyDropState(
      dateKey: dateKey,
      puzzleId: puzzleId ?? this.puzzleId,
      guesses: guesses ?? this.guesses,
      clipStage: clipStage ?? this.clipStage,
      status: status ?? this.status,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastWinDateKey: lastWinDateKey ?? this.lastWinDateKey,
    );
  }

  Map<String, Object?> toJson() => {
    'dateKey': dateKey,
    'puzzleId': puzzleId,
    'guesses': guesses,
    'clipStage': clipStage,
    'status': status.name,
    'streak': streak,
    'bestStreak': bestStreak,
    'lastWinDateKey': lastWinDateKey,
  };
}

@immutable
class MalClashState {
  const MalClashState({this.highScore = 0});

  factory MalClashState.fromJson(Map<String, Object?> json) =>
      MalClashState(highScore: _int(json['highScore']));

  final int highScore;

  Map<String, Object?> toJson() => {'highScore': highScore};
}

@immutable
class ArenaState {
  const ArenaState({this.championId, this.decidedAt});

  factory ArenaState.fromJson(Map<String, Object?> json) => ArenaState(
    championId: _str(json['championId']),
    decidedAt: _date(json['decidedAt']),
  );

  final String? championId;
  final DateTime? decidedAt;

  Map<String, Object?> toJson() => {
    'championId': championId,
    'decidedAt': decidedAt?.toIso8601String(),
  };
}

@immutable
class RedFlagState {
  const RedFlagState({this.archetypeId, this.diagnosedAt});

  factory RedFlagState.fromJson(Map<String, Object?> json) => RedFlagState(
    archetypeId: _str(json['archetypeId']),
    diagnosedAt: _date(json['diagnosedAt']),
  );

  final String? archetypeId;
  final DateTime? diagnosedAt;

  Map<String, Object?> toJson() => {
    'archetypeId': archetypeId,
    'diagnosedAt': diagnosedAt?.toIso8601String(),
  };
}

@immutable
class PassportState {
  const PassportState({this.unlocked = false, this.unlockedAt});

  factory PassportState.fromJson(Map<String, Object?> json) => PassportState(
    unlocked: json['unlocked'] == true,
    unlockedAt: _date(json['unlockedAt']),
  );

  final bool unlocked;
  final DateTime? unlockedAt;

  Map<String, Object?> toJson() => {
    'unlocked': unlocked,
    'unlockedAt': unlockedAt?.toIso8601String(),
  };
}

/// Whole on-device arcade progress. Immutable; transitions return new copies.
@immutable
class ArcadeState {
  const ArcadeState({
    this.schemaVersion = kArcadeSchemaVersion,
    this.dailyDrop = const DailyDropState(),
    this.malClash = const MalClashState(),
    this.arena = const ArenaState(),
    this.redFlag = const RedFlagState(),
    this.passport = const PassportState(),
  });

  factory ArcadeState.fromJson(Map<String, Object?> json) => ArcadeState(
    schemaVersion: _int(json['schemaVersion'], kArcadeSchemaVersion),
    dailyDrop: DailyDropState.fromJson(_map(json['dailyDrop'])),
    malClash: MalClashState.fromJson(_map(json['malClash'])),
    arena: ArenaState.fromJson(_map(json['arena'])),
    redFlag: RedFlagState.fromJson(_map(json['redFlag'])),
    passport: PassportState.fromJson(_map(json['passport'])),
  );

  final int schemaVersion;
  final DailyDropState dailyDrop;
  final MalClashState malClash;
  final ArenaState arena;
  final RedFlagState redFlag;
  final PassportState passport;

  Map<String, Object?> toJson() => {
    'schemaVersion': schemaVersion,
    'dailyDrop': dailyDrop.toJson(),
    'malClash': malClash.toJson(),
    'arena': arena.toJson(),
    'redFlag': redFlag.toJson(),
    'passport': passport.toJson(),
  };

  // ---- Derived ----

  /// Daily Drop counts once a puzzle has been finished or any win recorded.
  Set<PassportStamp> get stamps => {
    if (dailyDrop.isFinished || dailyDrop.lastWinDateKey != null)
      PassportStamp.dailyDrop,
    if (malClash.highScore > 0) PassportStamp.malClash,
    if (arena.championId != null) PassportStamp.arena,
    if (redFlag.archetypeId != null) PassportStamp.redFlag,
  };

  int get passportProgress => stamps.length;

  static int get passportTotal => PassportStamp.values.length;

  /// True when the device clock is earlier than the stored day.
  bool isClockRolledBack(DateTime now) {
    final stored = dailyDrop.dateKey;
    return stored != null && dateKeyOf(now).compareTo(stored) < 0;
  }

  // ---- Transitions ----

  ArcadeState _with({
    DailyDropState? dailyDrop,
    MalClashState? malClash,
    ArenaState? arena,
    RedFlagState? redFlag,
    PassportState? passport,
  }) {
    return ArcadeState(
      schemaVersion: schemaVersion,
      dailyDrop: dailyDrop ?? this.dailyDrop,
      malClash: malClash ?? this.malClash,
      arena: arena ?? this.arena,
      redFlag: redFlag ?? this.redFlag,
      passport: passport ?? this.passport,
    );
  }

  /// Applies the local-midnight reset. New day clears puzzle progress and
  /// zeroes the streak if yesterday was missed. Clock rollback changes nothing.
  ArcadeState rolledOver(DateTime now) {
    if (isClockRolledBack(now)) return this;
    final today = dateKeyOf(now);
    var daily = dailyDrop.dateKey == today ? dailyDrop : dailyDrop.startDay(today);

    final lastWin = daily.lastWinDateKey;
    if (daily.streak > 0 &&
        lastWin != null &&
        lastWin.compareTo(yesterdayKeyOf(now)) < 0) {
      daily = daily.copyWith(streak: 0);
    }
    return identical(daily, dailyDrop) ? this : _with(dailyDrop: daily);
  }

  ArcadeState withDailyPuzzle(String puzzleId) {
    if (dailyDrop.puzzleId == puzzleId) return this;
    return _with(dailyDrop: dailyDrop.copyWith(puzzleId: puzzleId));
  }

  ArcadeState withDailyGuess(String guess) {
    if (dailyDrop.isFinished) return this;
    return _with(
      dailyDrop: dailyDrop.copyWith(
        guesses: List.unmodifiable([...dailyDrop.guesses, guess]),
        clipStage: (dailyDrop.clipStage + 1).clamp(0, 2),
      ),
    );
  }

  /// Win: +1 if the last win was yesterday, else 1. Loss: 0.
  ArcadeState withDailyResult({required bool won, required DateTime now}) {
    final today = dateKeyOf(now);
    if (dailyDrop.isFinished || dailyDrop.dateKey != today) return this;
    if (!won) {
      return _with(
        dailyDrop: dailyDrop.copyWith(status: DailyDropStatus.lost, streak: 0),
      );
    }
    final streak = dailyDrop.lastWinDateKey == yesterdayKeyOf(now)
        ? dailyDrop.streak + 1
        : 1;
    return _with(
      dailyDrop: dailyDrop.copyWith(
        status: DailyDropStatus.won,
        streak: streak,
        bestStreak: streak > dailyDrop.bestStreak ? streak : dailyDrop.bestStreak,
        lastWinDateKey: today,
      ),
    );
  }

  ArcadeState withMalClashScore(int score) {
    if (score <= malClash.highScore) return this;
    return _with(malClash: MalClashState(highScore: score));
  }

  ArcadeState withArenaChampion(String championId, DateTime now) =>
      _with(arena: ArenaState(championId: championId, decidedAt: now));

  ArcadeState withRedFlagResult(String archetypeId, DateTime now) =>
      _with(redFlag: RedFlagState(archetypeId: archetypeId, diagnosedAt: now));

  /// Unlocks the passport once every stamp is earned. Never re-locks.
  ArcadeState withPassportEvaluated(DateTime now) {
    if (passport.unlocked || passportProgress < passportTotal) return this;
    return _with(passport: PassportState(unlocked: true, unlockedAt: now));
  }
}
