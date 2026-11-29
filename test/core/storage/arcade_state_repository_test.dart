import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:weebdesk_app/core/storage/arcade_state/arcade_state.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state_migrations.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state_repository.dart';
import 'package:weebdesk_app/core/storage/arcade_state/date_key.dart';
import 'package:weebdesk_app/core/storage/hive_boxes.dart';
import 'package:weebdesk_app/core/storage/models/streak_model.dart';

import '../../test_utils/hive_test_setup.dart';

void main() {
  late Box<String> box;
  late Box<StreakModel> legacy;
  late DateTime now;

  ArcadeStateRepository repo() => ArcadeStateRepository(
    box: box,
    clock: () => now,
    legacyStreakBox: legacy,
  );

  Map<String, Object?> stored() =>
      jsonDecode(box.get(ArcadeStateRepository.stateKey)!) as Map<String, Object?>;

  setUp(() async {
    await initTestHive();
    box = Hive.box<String>(HiveBoxes.arcadeState);
    legacy = Hive.box<StreakModel>(HiveBoxes.streak);
    now = DateTime(2026, 11, 29, 10);
  });
  tearDown(tearDownTestHive);

  group('date keys', () {
    test('uses local calendar date', () {
      expect(dateKeyOf(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
    });

    test('yesterday is calendar-based across a DST change', () {
      // US DST starts 2026-03-08: that day has 23h. Calendar math must
      // still land on the 8th from just after midnight on the 9th.
      expect(yesterdayKeyOf(DateTime(2026, 3, 9, 0, 30)), '2026-03-08');
      expect(yesterdayKeyOf(DateTime(2026, 11, 2, 0, 30)), '2026-11-01');
      expect(yesterdayKeyOf(DateTime(2026, 3, 1)), '2026-02-28');
      expect(yesterdayKeyOf(DateTime(2026, 1, 1)), '2025-12-31');
    });
  });

  group('v1 migration', () {
    test('imports the legacy StreakModel streak', () async {
      await legacy.put(
        ArcadeStateRepository.legacyStreakKey,
        StreakModel(currentStreak: 12, lastPlayedDate: DateTime(2026, 11, 28, 21)),
      );

      final state = repo().load();

      expect(state.schemaVersion, 1);
      expect(state.dailyDrop.streak, 12);
      expect(state.dailyDrop.bestStreak, 12);
      expect(state.dailyDrop.lastWinDateKey, '2026-11-28');
      expect(state.dailyDrop.dateKey, '2026-11-29');
      expect((stored()['dailyDrop'] as Map)['streak'], 12);
    });

    test('legacy streak without a date is kept, not reset', () {
      final json = ArcadeStateMigrations.v1FromLegacy(
        const LegacyStreak(currentStreak: 5),
        now,
      );
      final state = ArcadeState.fromJson(json).rolledOver(now);
      expect(state.dailyDrop.streak, 5);
      expect(state.dailyDrop.lastWinDateKey, '2026-11-28');
    });

    test('next win after migration continues the streak', () async {
      await legacy.put(
        ArcadeStateRepository.legacyStreakKey,
        StreakModel(currentStreak: 3, lastPlayedDate: DateTime(2026, 11, 28)),
      );
      final state = repo().load().withDailyResult(won: true, now: now);
      expect(state.dailyDrop.streak, 4);
    });

    test('no legacy data gives a fresh state', () {
      final state = repo().load();
      expect(state.dailyDrop.streak, 0);
      expect(state.passportProgress, 0);
    });

    test('existing v1 state is not re-migrated from legacy', () async {
      await legacy.put(
        ArcadeStateRepository.legacyStreakKey,
        StreakModel(currentStreak: 99, lastPlayedDate: DateTime(2026, 11, 28)),
      );
      await box.put(
        ArcadeStateRepository.stateKey,
        jsonEncode(const ArcadeState(malClash: MalClashState(highScore: 7)).toJson()),
      );
      final state = repo().load();
      expect(state.dailyDrop.streak, 0);
      expect(state.malClash.highScore, 7);
    });
  });

  group('midnight reset', () {
    ArcadeState playedToday() => const ArcadeState(
      dailyDrop: DailyDropState(
        dateKey: '2026-11-29',
        puzzleId: 'p1',
        guesses: ['a', 'b'],
        clipStage: 2,
        status: DailyDropStatus.won,
        streak: 4,
        bestStreak: 6,
        lastWinDateKey: '2026-11-29',
      ),
      malClash: MalClashState(highScore: 30),
    );

    test('one minute past local midnight clears puzzle, keeps streaks', () {
      final next = playedToday().rolledOver(DateTime(2026, 11, 30, 0, 1));
      final d = next.dailyDrop;
      expect(d.dateKey, '2026-11-30');
      expect(d.puzzleId, isNull);
      expect(d.guesses, isEmpty);
      expect(d.clipStage, 0);
      expect(d.status, DailyDropStatus.playing);
      expect(d.streak, 4);
      expect(d.bestStreak, 6);
      expect(next.malClash.highScore, 30);
    });

    test('same day before midnight changes nothing', () {
      final s = playedToday();
      expect(identical(s.rolledOver(DateTime(2026, 11, 29, 23, 59)), s), isTrue);
    });

    test('missing a full day zeroes the streak', () {
      final next = playedToday().rolledOver(DateTime(2026, 12, 1, 8));
      expect(next.dailyDrop.streak, 0);
      expect(next.dailyDrop.bestStreak, 6);
    });

    test('win the day after a win increments; after a gap restarts at 1', () {
      final nextDay = DateTime(2026, 11, 30, 9);
      final won = playedToday()
          .rolledOver(nextDay)
          .withDailyResult(won: true, now: nextDay);
      expect(won.dailyDrop.streak, 5);

      final later = DateTime(2026, 12, 2, 9);
      final restarted = playedToday()
          .rolledOver(later)
          .withDailyResult(won: true, now: later);
      expect(restarted.dailyDrop.streak, 1);
    });

    test('loss zeroes the streak', () {
      final nextDay = DateTime(2026, 11, 30, 9);
      final lost = playedToday()
          .rolledOver(nextDay)
          .withDailyResult(won: false, now: nextDay);
      expect(lost.dailyDrop.streak, 0);
      expect(lost.dailyDrop.status, DailyDropStatus.lost);
    });

    test('clock rollback grants nothing', () {
      final s = playedToday();
      final past = DateTime(2026, 11, 28, 12);
      expect(s.isClockRolledBack(past), isTrue);
      expect(identical(s.rolledOver(past), s), isTrue);
      expect(identical(s.withDailyResult(won: true, now: past), s), isTrue);
    });

    test('repository applies reset on load and persists it', () async {
      await box.put(
        ArcadeStateRepository.stateKey,
        jsonEncode(playedToday().toJson()),
      );
      now = DateTime(2026, 11, 30, 0, 0, 5);
      final state = repo().load();
      expect(state.dailyDrop.dateKey, '2026-11-30');
      expect((stored()['dailyDrop'] as Map)['dateKey'], '2026-11-30');
    });
  });

  group('robustness', () {
    test('corrupt JSON falls back to defaults and keeps a backup', () {
      box.put(ArcadeStateRepository.stateKey, '{not json');
      final state = repo().load();
      expect(state.dailyDrop.streak, 0);
      expect(box.get(ArcadeStateRepository.backupKey), '{not json');
      expect(stored()['schemaVersion'], kArcadeSchemaVersion);
    });

    test('newer schemaVersion is never overwritten', () async {
      final raw = jsonEncode({'schemaVersion': 99, 'malClash': {'highScore': 5}});
      await box.put(ArcadeStateRepository.stateKey, raw);
      final r = repo();
      final state = r.load();
      expect(r.isReadOnly, isTrue);
      expect(state.malClash.highScore, 5);
      await r.save(state.withMalClashScore(50));
      expect(box.get(ArcadeStateRepository.stateKey), raw);
    });

    test('missing fields get defaults', () {
      final state = ArcadeState.fromJson({'schemaVersion': 1, 'dailyDrop': {}});
      expect(state.dailyDrop.status, DailyDropStatus.playing);
      expect(state.passport.unlocked, isFalse);
    });
  });

  group('passport', () {
    test('unlocks once all four stamps are earned', () {
      var s = const ArcadeState()
          .rolledOver(now)
          .withDailyResult(won: true, now: now)
          .withMalClashScore(10)
          .withArenaChampion('frieren', now)
          .withPassportEvaluated(now);
      expect(s.passportProgress, 3);
      expect(s.passport.unlocked, isFalse);

      s = s.withRedFlagResult('toxic-yandere', now).withPassportEvaluated(now);
      expect(s.passportProgress, 4);
      expect(s.passport.unlocked, isTrue);
      expect(s.passport.unlockedAt, now);
    });

    test('state round-trips through JSON', () {
      final s = const ArcadeState()
          .withMalClashScore(10)
          .withArenaChampion('frieren', now);
      final back = ArcadeState.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>,
      );
      expect(back.malClash.highScore, 10);
      expect(back.arena.championId, 'frieren');
      expect(back.arena.decidedAt, now);
    });
  });
}
