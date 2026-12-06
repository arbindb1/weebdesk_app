import 'package:flutter/foundation.dart';

import 'date_key.dart';

/// Current on-disk schema version.
const int kArcadeSchemaVersion = 4;

enum DailyDropStatus { playing, won, lost }

/// Core modes that persist progress, so every stamp is reachable. Keep Bench
/// Cut and Squad Auction store nothing and cannot stamp.
enum PassportStamp {
  posterSnipe,
  redFlag,
  blindRank,
  animeBlitz,
  wouldYouRather,
}

int _int(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;
String? _str(Object? v) => v is String ? v : null;
List<String> _strings(Object? v) =>
    v is List ? List.unmodifiable(v.whereType<String>()) : const [];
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

/// Generic progress for arcade modes added after v1, keyed by mode id in
/// [ArcadeState.bonusModes]. New modes need no schema bump.
@immutable
class BonusModeState {
  const BonusModeState({
    this.plays = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.highScore = 0,
    this.lastCompletedDateKey,
  });

  factory BonusModeState.fromJson(Map<String, Object?> json) => BonusModeState(
    plays: _int(json['plays']),
    streak: _int(json['streak']),
    bestStreak: _int(json['bestStreak']),
    highScore: _int(json['highScore']),
    lastCompletedDateKey: _str(json['lastCompletedDateKey']),
  );

  final int plays;

  /// Consecutive local days with at least one completion.
  final int streak;
  final int bestStreak;
  final int highScore;

  /// Daily completion key (`yyyy-MM-dd`, local).
  final String? lastCompletedDateKey;

  bool completedOn(DateTime now) => lastCompletedDateKey == dateKeyOf(now);

  /// Records one finished run. Same day keeps the streak; yesterday extends
  /// it; a gap restarts at 1; a clock rollback grants no streak.
  BonusModeState completed(DateTime now, {int? score}) {
    final today = dateKeyOf(now);
    final last = lastCompletedDateKey;
    final rolledBack = last != null && today.compareTo(last) < 0;
    final nextStreak = rolledBack || last == today
        ? streak
        : (last == yesterdayKeyOf(now) ? streak + 1 : 1);
    final s = score ?? 0;
    return BonusModeState(
      plays: plays + 1,
      streak: nextStreak,
      bestStreak: nextStreak > bestStreak ? nextStreak : bestStreak,
      highScore: s > highScore ? s : highScore,
      lastCompletedDateKey: rolledBack ? last : today,
    );
  }

  /// Records a lost run: the day counts as played, but the streak resets.
  BonusModeState failed(DateTime now) {
    final run = completed(now);
    return BonusModeState(
      plays: run.plays,
      bestStreak: bestStreak,
      highScore: run.highScore,
      lastCompletedDateKey: run.lastCompletedDateKey,
    );
  }

  /// Zeroes the streak once a full day was missed.
  BonusModeState rolledOver(DateTime now) {
    final last = lastCompletedDateKey;
    if (streak == 0 || last == null) return this;
    if (last.compareTo(yesterdayKeyOf(now)) >= 0) return this;
    return BonusModeState(
      plays: plays,
      bestStreak: bestStreak,
      highScore: highScore,
      lastCompletedDateKey: last,
    );
  }

  Map<String, Object?> toJson() => {
    'plays': plays,
    'streak': streak,
    'bestStreak': bestStreak,
    'highScore': highScore,
    'lastCompletedDateKey': lastCompletedDateKey,
  };
}

/// Today's Poster Snipe round. Enough is stored to show a finished round
/// offline. The streak lives in [ArcadeState.bonusModes].
@immutable
class PosterSnipeState {
  const PosterSnipeState({
    this.dateKey,
    this.puzzleId,
    this.puzzleNumber = 0,
    this.imageUrl,
    this.answerTitle,
    this.guesses = const [],
    this.status = DailyDropStatus.playing,
  });

  factory PosterSnipeState.fromJson(Map<String, Object?> json) {
    final rawGuesses = json['guesses'];
    return PosterSnipeState(
      dateKey: _str(json['dateKey']),
      puzzleId: _str(json['puzzleId']),
      puzzleNumber: _int(json['puzzleNumber']),
      imageUrl: _str(json['imageUrl']),
      answerTitle: _str(json['answerTitle']),
      guesses: rawGuesses is List
          ? List.unmodifiable(rawGuesses.whereType<String>())
          : const [],
      status: DailyDropStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => DailyDropStatus.playing,
      ),
    );
  }

  final String? dateKey;
  final String? puzzleId;
  final int puzzleNumber;
  final String? imageUrl;
  final String? answerTitle;

  /// An empty string is a skip.
  final List<String> guesses;
  final DailyDropStatus status;

  bool get isFinished => status != DailyDropStatus.playing;

  Map<String, Object?> toJson() => {
    'dateKey': dateKey,
    'puzzleId': puzzleId,
    'puzzleNumber': puzzleNumber,
    'imageUrl': imageUrl,
    'answerTitle': answerTitle,
    'guesses': guesses,
    'status': status.name,
  };
}

/// Today's Emoji Plot round. Enough is stored to resume or show it offline.
/// The streak lives in [ArcadeState.bonusModes].
@immutable
class EmojiPlotState {
  const EmojiPlotState({
    this.dateKey,
    this.puzzleId,
    this.puzzleNumber = 0,
    this.emojis = const [],
    this.answerTitle,
    this.posterUrl,
    this.guesses = const [],
    this.status = DailyDropStatus.playing,
  });

  factory EmojiPlotState.fromJson(Map<String, Object?> json) => EmojiPlotState(
    dateKey: _str(json['dateKey']),
    puzzleId: _str(json['puzzleId']),
    puzzleNumber: _int(json['puzzleNumber']),
    emojis: _strings(json['emojis']),
    answerTitle: _str(json['answerTitle']),
    posterUrl: _str(json['posterUrl']),
    guesses: _strings(json['guesses']),
    status: DailyDropStatus.values.firstWhere(
      (s) => s.name == json['status'],
      orElse: () => DailyDropStatus.playing,
    ),
  );

  final String? dateKey;
  final String? puzzleId;
  final int puzzleNumber;

  /// The whole sequence; the screen decides how much of it to show.
  final List<String> emojis;
  final String? answerTitle;
  final String? posterUrl;
  final List<String> guesses;
  final DailyDropStatus status;

  bool get isFinished => status != DailyDropStatus.playing;

  Map<String, Object?> toJson() => {
    'dateKey': dateKey,
    'puzzleId': puzzleId,
    'puzzleNumber': puzzleNumber,
    'emojis': emojis,
    'answerTitle': answerTitle,
    'posterUrl': posterUrl,
    'guesses': guesses,
    'status': status.name,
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
    this.bonusModes = const {},
    this.posterSnipe = const PosterSnipeState(),
    this.emojiPlot = const EmojiPlotState(),
  });

  factory ArcadeState.fromJson(Map<String, Object?> json) => ArcadeState(
    schemaVersion: _int(json['schemaVersion'], kArcadeSchemaVersion),
    dailyDrop: DailyDropState.fromJson(_map(json['dailyDrop'])),
    malClash: MalClashState.fromJson(_map(json['malClash'])),
    arena: ArenaState.fromJson(_map(json['arena'])),
    redFlag: RedFlagState.fromJson(_map(json['redFlag'])),
    passport: PassportState.fromJson(_map(json['passport'])),
    bonusModes: Map.unmodifiable({
      for (final e in _map(json['bonusModes']).entries)
        e.key: BonusModeState.fromJson(_map(e.value)),
    }),
    posterSnipe: PosterSnipeState.fromJson(_map(json['posterSnipe'])),
    emojiPlot: EmojiPlotState.fromJson(_map(json['emojiPlot'])),
  );

  final int schemaVersion;
  final DailyDropState dailyDrop;
  final MalClashState malClash;
  final ArenaState arena;
  final RedFlagState redFlag;
  final PassportState passport;

  /// Progress for post-v1 modes, keyed by mode id (e.g. `blindRank`).
  final Map<String, BonusModeState> bonusModes;
  final PosterSnipeState posterSnipe;
  final EmojiPlotState emojiPlot;

  BonusModeState bonus(String modeId) =>
      bonusModes[modeId] ?? const BonusModeState();

  Map<String, Object?> toJson() => {
    'schemaVersion': schemaVersion,
    'dailyDrop': dailyDrop.toJson(),
    'malClash': malClash.toJson(),
    'arena': arena.toJson(),
    'redFlag': redFlag.toJson(),
    'passport': passport.toJson(),
    'bonusModes': {for (final e in bonusModes.entries) e.key: e.value.toJson()},
    'posterSnipe': posterSnipe.toJson(),
    'emojiPlot': emojiPlot.toJson(),
  };

  // ---- Derived ----

  Set<PassportStamp> get stamps => {
    if (bonus('posterSnipe').plays > 0) PassportStamp.posterSnipe,
    if (redFlag.archetypeId != null) PassportStamp.redFlag,
    if (bonus('blindRank').plays > 0) PassportStamp.blindRank,
    if (bonus('animeBlitz').plays > 0) PassportStamp.animeBlitz,
    if (bonus('wouldYouRather').plays > 0) PassportStamp.wouldYouRather,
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
    Map<String, BonusModeState>? bonusModes,
    PosterSnipeState? posterSnipe,
    EmojiPlotState? emojiPlot,
  }) {
    return ArcadeState(
      schemaVersion: schemaVersion,
      dailyDrop: dailyDrop ?? this.dailyDrop,
      malClash: malClash ?? this.malClash,
      arena: arena ?? this.arena,
      redFlag: redFlag ?? this.redFlag,
      passport: passport ?? this.passport,
      bonusModes: bonusModes ?? this.bonusModes,
      posterSnipe: posterSnipe ?? this.posterSnipe,
      emojiPlot: emojiPlot ?? this.emojiPlot,
    );
  }

  /// Applies the local-midnight reset. New day clears puzzle progress and
  /// zeroes the streak if yesterday was missed. Clock rollback changes nothing.
  ArcadeState rolledOver(DateTime now) {
    if (isClockRolledBack(now)) return this;
    final today = dateKeyOf(now);
    var daily = dailyDrop.dateKey == today
        ? dailyDrop
        : dailyDrop.startDay(today);

    final lastWin = daily.lastWinDateKey;
    if (daily.streak > 0 &&
        lastWin != null &&
        lastWin.compareTo(yesterdayKeyOf(now)) < 0) {
      daily = daily.copyWith(streak: 0);
    }

    final bonus = {
      for (final e in bonusModes.entries) e.key: e.value.rolledOver(now),
    };
    final bonusChanged = bonus.entries.any(
      (e) => !identical(e.value, bonusModes[e.key]),
    );
    if (identical(daily, dailyDrop) && !bonusChanged) return this;
    return _with(
      dailyDrop: daily,
      bonusModes: bonusChanged ? Map.unmodifiable(bonus) : null,
    );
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
        bestStreak: streak > dailyDrop.bestStreak
            ? streak
            : dailyDrop.bestStreak,
        lastWinDateKey: today,
      ),
    );
  }

  ArcadeState withMalClashScore(int score) {
    if (score <= malClash.highScore) return this;
    return _with(malClash: MalClashState(highScore: score));
  }

  ArcadeState withArenaChampion(String championId, DateTime now) => _with(
    arena: ArenaState(championId: championId, decidedAt: now),
  );

  ArcadeState withRedFlagResult(String archetypeId, DateTime now) => _with(
    redFlag: RedFlagState(archetypeId: archetypeId, diagnosedAt: now),
  );

  ArcadeState withBonusRun(
    String modeId,
    DateTime now, {
    int? score,
    bool won = true,
  }) => _with(
    bonusModes: Map.unmodifiable({
      ...bonusModes,
      modeId: won
          ? bonus(modeId).completed(now, score: score)
          : bonus(modeId).failed(now),
    }),
  );

  /// Stores today's poster. Attempts already used today carry over if the
  /// puzzle changed, and a finished or later-dated round is never replaced.
  ArcadeState withPosterPuzzle({
    required String puzzleId,
    required int number,
    required String? imageUrl,
    required DateTime now,
  }) {
    final today = dateKeyOf(now);
    final stored = posterSnipe.dateKey;
    if (stored != null && stored.compareTo(today) > 0) return this;
    final sameDay = stored == today;
    if (sameDay && posterSnipe.isFinished) return this;
    return _with(
      posterSnipe: PosterSnipeState(
        dateKey: today,
        puzzleId: puzzleId,
        puzzleNumber: number,
        imageUrl: imageUrl,
        guesses: sameDay ? posterSnipe.guesses : const [],
      ),
    );
  }

  /// Records one guess. The round ends when [correct], which extends
  /// [modeId]'s streak, or on the [maxAttempts]th miss, which resets it.
  ArcadeState withPosterGuess({
    required String modeId,
    required String guess,
    required bool correct,
    required int maxAttempts,
    required DateTime now,
    String? answerTitle,
  }) {
    final round = posterSnipe;
    if (round.isFinished || round.dateKey != dateKeyOf(now)) return this;
    final guesses = List<String>.unmodifiable([...round.guesses, guess]);
    final status = correct
        ? DailyDropStatus.won
        : guesses.length >= maxAttempts
        ? DailyDropStatus.lost
        : DailyDropStatus.playing;
    final next = _with(
      posterSnipe: PosterSnipeState(
        dateKey: round.dateKey,
        puzzleId: round.puzzleId,
        puzzleNumber: round.puzzleNumber,
        imageUrl: round.imageUrl,
        answerTitle: answerTitle,
        guesses: guesses,
        status: status,
      ),
    );
    return switch (status) {
      DailyDropStatus.playing => next,
      DailyDropStatus.won => next.withBonusRun(modeId, now),
      DailyDropStatus.lost => next._with(
        bonusModes: Map.unmodifiable({
          ...bonusModes,
          modeId: bonus(modeId).failed(now),
        }),
      ),
    };
  }

  /// Stores today's emoji puzzle. Attempts already used today carry over if
  /// the puzzle changed, and a finished or later-dated round is never replaced.
  ArcadeState withEmojiPuzzle({
    required String puzzleId,
    required int number,
    required List<String> emojis,
    required DateTime now,
  }) {
    final today = dateKeyOf(now);
    final stored = emojiPlot.dateKey;
    if (stored != null && stored.compareTo(today) > 0) return this;
    final sameDay = stored == today;
    if (sameDay && emojiPlot.isFinished) return this;
    return _with(
      emojiPlot: EmojiPlotState(
        dateKey: today,
        puzzleId: puzzleId,
        puzzleNumber: number,
        emojis: List.unmodifiable(emojis),
        guesses: sameDay ? emojiPlot.guesses : const [],
      ),
    );
  }

  /// Records one guess. The round ends when [correct], which extends
  /// [modeId]'s streak, or on the [maxAttempts]th miss, which resets it.
  ArcadeState withEmojiGuess({
    required String modeId,
    required String guess,
    required bool correct,
    required int maxAttempts,
    required DateTime now,
    String? answerTitle,
    String? posterUrl,
  }) {
    final round = emojiPlot;
    if (round.isFinished || round.dateKey != dateKeyOf(now)) return this;
    final guesses = List<String>.unmodifiable([...round.guesses, guess]);
    final status = correct
        ? DailyDropStatus.won
        : guesses.length >= maxAttempts
        ? DailyDropStatus.lost
        : DailyDropStatus.playing;
    final next = _with(
      emojiPlot: EmojiPlotState(
        dateKey: round.dateKey,
        puzzleId: round.puzzleId,
        puzzleNumber: round.puzzleNumber,
        emojis: round.emojis,
        answerTitle: answerTitle,
        posterUrl: posterUrl,
        guesses: guesses,
        status: status,
      ),
    );
    return status == DailyDropStatus.playing
        ? next
        : next.withBonusRun(modeId, now, won: correct);
  }

  /// Unlocks the passport once every stamp is earned. Never re-locks.
  ArcadeState withPassportEvaluated(DateTime now) {
    if (passport.unlocked || passportProgress < passportTotal) return this;
    return _with(passport: PassportState(unlocked: true, unlockedAt: now));
  }
}
