import 'package:flutter/foundation.dart';

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

@immutable
class DailyQuest {
  const DailyQuest({
    required this.key,
    required this.title,
    required this.target,
    required this.progress,
    required this.coins,
    required this.claimed,
    this.source,
  });

  factory DailyQuest.fromJson(Map<String, dynamic> j) => DailyQuest(
    key: '${j['key']}',
    title: '${j['title']}',
    source: j['source'] as String?,
    target: _int(j['target']),
    progress: _int(j['progress']),
    coins: _int(j['coins']),
    claimed: j['claimed'] == true,
  );

  final String key;
  final String title;

  /// The server's name for the game to play, or null when any game counts.
  final String? source;
  final int target;
  final int progress;
  final int coins;
  final bool claimed;

  bool get completed => target > 0 && progress >= target;
  bool get claimable => completed && !claimed;

  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title,
    'source': source,
    'target': target,
    'progress': progress,
    'coins': coins,
    'claimed': claimed,
  };
}

/// Today's three quests and the bonus for clearing them all.
@immutable
class DailyQuests {
  const DailyQuests({
    required this.date,
    required this.quests,
    required this.bonusCoins,
    required this.bonusClaimed,
  });

  factory DailyQuests.fromJson(Map<String, dynamic> j) {
    final bonus = (j['all_clear'] as Map?) ?? const {};
    return DailyQuests(
      date: '${j['date'] ?? ''}',
      quests: [
        for (final q in (j['quests'] as List?) ?? const [])
          DailyQuest.fromJson(Map<String, dynamic>.from(q as Map)),
      ],
      bonusCoins: _int(bonus['coins']),
      bonusClaimed: bonus['claimed'] == true,
    );
  }

  /// Claims the bonus instead of a single quest.
  static const String bonusKey = 'all_clear';

  /// The UTC day these belong to, `yyyy-MM-dd`.
  final String date;
  final List<DailyQuest> quests;
  final int bonusCoins;
  final bool bonusClaimed;

  int get doneCount => quests.where((q) => q.completed).length;
  bool get allDone => quests.isNotEmpty && doneCount == quests.length;
  bool get bonusClaimable => allDone && !bonusClaimed;

  /// False for a cached board from an earlier UTC day.
  bool isCurrent(DateTime now) =>
      date == now.toUtc().toIso8601String().substring(0, 10);

  Map<String, dynamic> toJson() => {
    'date': date,
    'quests': [for (final q in quests) q.toJson()],
    'all_clear': {'coins': bonusCoins, 'claimed': bonusClaimed},
  };
}
