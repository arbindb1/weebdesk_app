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
      jsonDecode(box.get(ArcadeStateRepository.stateKey)!)
          as Map<String, Object?>;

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
        StreakModel(
          currentStreak: 12,
          lastPlayedDate: DateTime(2026, 11, 28, 21),
        ),
      );

      final state = repo().load();

      expect(state.schemaVersion, kArcadeSchemaVersion);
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
        jsonEncode(
          const ArcadeState(malClash: MalClashState(highScore: 7)).toJson(),
        ),
      );
      final state = repo().load();
      expect(state.dailyDrop.streak, 0);
      expect(state.malClash.highScore, 7);
    });
  });

  group('v1 -> v2 migration', () {
    // A realistic v1 payload as written by the previous app version.
    Map<String, Object?> v1Json() => {
      'schemaVersion': 1,
      'dailyDrop': {
        'dateKey': '2026-11-29',
        'puzzleId': 'p9',
        'guesses': ['naruto'],
        'clipStage': 1,
        'status': 'playing',
        'streak': 7,
        'bestStreak': 11,
        'lastWinDateKey': '2026-11-28',
      },
      'malClash': {'highScore': 23},
      'arena': {
        'championId': 'frieren',
        'decidedAt': '2026-11-20T10:00:00.000',
      },
      'redFlag': {'archetypeId': 'yandere', 'diagnosedAt': null},
      'passport': {'unlocked': false, 'unlockedAt': null},
    };

    test('pure step adds an empty bonusModes map and keeps v1 data', () {
      final input = v1Json();
      final out = ArcadeStateMigrations.v1ToV2(input);

      expect(out['schemaVersion'], 2);
      expect(out['bonusModes'], isEmpty);
      for (final key in input.keys.where((k) => k != 'schemaVersion')) {
        expect(out[key], input[key], reason: key);
      }
      expect(input['schemaVersion'], 1, reason: 'input is not mutated');
      expect(input.containsKey('bonusModes'), isFalse);
    });

    test('keeps a bonusModes map that is already present', () {
      final out = ArcadeStateMigrations.v1ToV2({
        ...v1Json(),
        'bonusModes': {
          'blindRank': {'plays': 2},
        },
      });
      expect((out['bonusModes'] as Map)['blindRank'], {'plays': 2});
    });

    test('upgrade runs v1 -> v2', () {
      final out = ArcadeStateMigrations.upgrade(v1Json());
      expect(out['schemaVersion'], kArcadeSchemaVersion);
      expect(out['bonusModes'], isA<Map>());
    });

    test('repository loads a stored v1 state without resetting it', () async {
      await box.put(ArcadeStateRepository.stateKey, jsonEncode(v1Json()));

      final state = repo().load();

      expect(state.schemaVersion, kArcadeSchemaVersion);
      expect(state.dailyDrop.streak, 7);
      expect(state.dailyDrop.bestStreak, 11);
      expect(state.dailyDrop.guesses, ['naruto']);
      expect(state.malClash.highScore, 23);
      expect(state.arena.championId, 'frieren');
      expect(state.redFlag.archetypeId, 'yandere');
      expect(state.bonusModes, isEmpty);
      expect(stored()['schemaVersion'], kArcadeSchemaVersion);
      expect(stored()['bonusModes'], isEmpty);
      expect((stored()['dailyDrop'] as Map)['streak'], 7);
    });
  });

  group('v2 -> v3 migration', () {
    test('v3ToV4 adds an empty emojiPlot round and keeps v3 data', () {
      final input = <String, Object?>{
        'schemaVersion': 3,
        'malClash': {'highScore': 9},
      };

      final out = ArcadeStateMigrations.v3ToV4(input);

      expect(out['schemaVersion'], 4);
      expect(out['emojiPlot'], isEmpty);
      expect(out['malClash'], {'highScore': 9});
      expect(input.containsKey('emojiPlot'), isFalse);
    });

    test('adds an empty posterSnipe round and keeps v2 data', () {
      final input = <String, Object?>{
        'schemaVersion': 2,
        'malClash': {'highScore': 23},
        'bonusModes': {
          'blindRank': {'plays': 2},
        },
      };
      final out = ArcadeStateMigrations.v2ToV3(input);

      expect(out['schemaVersion'], 3);
      expect(out['posterSnipe'], isEmpty);
      expect(out['malClash'], input['malClash']);
      expect(out['bonusModes'], input['bonusModes']);
      expect(input.containsKey('posterSnipe'), isFalse);
    });
  });

  group('bonus modes', () {
    const id = 'blindRank';

    test(
      'streak extends on consecutive days, holds same day, resets on gap',
      () {
        var s = const ArcadeState().withBonusRun(id, now, score: 3);
        expect(s.bonus(id).plays, 1);
        expect(s.bonus(id).streak, 1);
        expect(s.bonus(id).highScore, 3);
        expect(s.bonus(id).completedOn(now), isTrue);

        s = s.withBonusRun(id, now.add(const Duration(hours: 2)), score: 1);
        expect(s.bonus(id).plays, 2);
        expect(s.bonus(id).streak, 1);
        expect(s.bonus(id).highScore, 3);

        final tomorrow = DateTime(2026, 11, 30, 9);
        s = s.withBonusRun(id, tomorrow);
        expect(s.bonus(id).streak, 2);
        expect(s.bonus(id).bestStreak, 2);

        final later = DateTime(2026, 12, 3, 9);
        expect(s.rolledOver(later).bonus(id).streak, 0);
        expect(s.rolledOver(later).bonus(id).bestStreak, 2);
        expect(s.withBonusRun(id, later).bonus(id).streak, 1);
      },
    );

    test('clock rollback grants no streak', () {
      final s = const ArcadeState().withBonusRun(id, now);
      final past = DateTime(2026, 11, 28, 9);
      final back = s.withBonusRun(id, past).bonus(id);
      expect(back.streak, 1);
      expect(back.lastCompletedDateKey, '2026-11-29');
    });

    test('rollover with no bonus changes keeps identity', () {
      final s = const ArcadeState().rolledOver(now).withBonusRun(id, now);
      expect(identical(s.rolledOver(now), s), isTrue);
      // Next day: streak still alive (completed yesterday), nothing to zero.
      final tomorrow = DateTime(2026, 11, 30, 9);
      final next = s.rolledOver(tomorrow);
      expect(identical(next.bonusModes, s.bonusModes), isTrue);
    });

    test('round-trips through JSON and survives repository reload', () async {
      final s = const ArcadeState().withBonusRun(id, now, score: 9);
      await repo().save(s);
      final back = repo().load().bonus(id);
      expect(back.plays, 1);
      expect(back.highScore, 9);
      expect(back.lastCompletedDateKey, '2026-11-29');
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
      expect(
        identical(s.rolledOver(DateTime(2026, 11, 29, 23, 59)), s),
        isTrue,
      );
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
      final raw = jsonEncode({
        'schemaVersion': 99,
        'malClash': {'highScore': 5},
      });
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
