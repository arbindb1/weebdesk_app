import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../hive_boxes.dart';
import '../models/streak_model.dart';
import 'arcade_state.dart';
import 'arcade_state_migrations.dart';
import 'date_key.dart';

/// The only reader/writer of arcade progress. Stores one versioned JSON
/// string under [stateKey] in a `Box<String>`.
class ArcadeStateRepository {
  ArcadeStateRepository({
    required Box<String> box,
    required Clock clock,
    Box<StreakModel>? legacyStreakBox,
  }) : _box = box,
       _clock = clock,
       _legacyBox = legacyStreakBox;

  static const String stateKey = 'arcade_state';
  static const String backupKey = 'arcade_state_corrupt_backup';
  static const String legacyStreakKey = 'current';
  static const String sfxMutedKey = 'sfx_muted';
  static const String redFlagPercentKey = 'playstyle_red_flag_percent';
  static const String blindRankPlaysKey = 'playstyle_blind_rank_plays';
  static const String blindRankBoldKey = 'playstyle_blind_rank_bold_locks';

  static const String unhingedKey = 'perk_kbc_unhinged';
  static const String basedKey = 'perk_kbc_based';
  static const String auctionWinsKey = 'perk_auction_wins';
  static const String allInKey = 'perk_auction_all_in';
  static const String truckKunFloorKey = 'truck_kun_best_floor';
  static const String greedKey = 'perk_greed_risks';

  final Box<String> _box;
  final Clock _clock;
  final Box<StreakModel>? _legacyBox;

  bool _readOnly = false;

  /// True when the stored schema is newer than this app; writes are skipped.
  bool get isReadOnly => _readOnly;

  /// Reads, migrates, and applies the daily reset. Persists if anything changed.
  ArcadeState load() {
    final now = _clock();
    final raw = _box.get(stateKey);
    var state = const ArcadeState();
    var dirty = true;

    if (raw == null) {
      state = ArcadeState.fromJson(
        ArcadeStateMigrations.upgrade(
          ArcadeStateMigrations.v1FromLegacy(_readLegacy(), now),
        ),
      );
    } else {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! Map) throw const FormatException('Not a JSON object');
        final json = decoded.cast<String, Object?>();
        final version = json['schemaVersion'];
        if (version is num && version > kArcadeSchemaVersion) {
          _readOnly = true;
          return ArcadeState.fromJson(json);
        }
        final upgraded = ArcadeStateMigrations.upgrade(json);
        state = ArcadeState.fromJson(upgraded);
        dirty = !identical(upgraded, json);
      } catch (_) {
        unawaited(_box.put(backupKey, raw));
        state = const ArcadeState();
      }
    }

    final next = state.rolledOver(now).withPassportEvaluated(now);
    if (dirty || !identical(next, state)) unawaited(save(next));
    return next;
  }

  Future<void> save(ArcadeState state) async {
    if (_readOnly) return;
    await _box.put(stateKey, jsonEncode(state.toJson()));
  }

  /// Device preference, kept outside the versioned progress JSON.
  bool get sfxMuted => _box.get(sfxMutedKey) == 'true';

  Future<void> setSfxMuted(bool value) => _box.put(sfxMutedKey, '$value');

  // Playstyle signals for perks: lightweight counters kept outside the
  // versioned progress JSON, like [sfxMuted].

  /// Most recent Red Flag scan meter (0-100), or null before the first scan.
  int? get latestRedFlagPercent =>
      int.tryParse(_box.get(redFlagPercentKey) ?? '');

  Future<void> setLatestRedFlagPercent(int percent) =>
      _box.put(redFlagPercentKey, '${percent.clamp(0, 100)}');

  /// Finished Blind Rank 5 rounds.
  int get blindRankPlays =>
      int.tryParse(_box.get(blindRankPlaysKey) ?? '') ?? 0;

  /// Rounds where #1 was locked on one of the first two cards.
  int get blindRankBoldLocks =>
      int.tryParse(_box.get(blindRankBoldKey) ?? '') ?? 0;

  Future<void> recordBlindRankRun({required bool boldTopLock}) async {
    await _box.put(blindRankPlaysKey, '${blindRankPlays + 1}');
    if (boldTopLock) {
      await _box.put(blindRankBoldKey, '${blindRankBoldLocks + 1}');
    }
  }

  // Perk counters for Keep Bench Cut and Squad Auction.

  /// Rounds that ended as a UNHINGED TAKE.
  int get unhingedCount => _count(unhingedKey);

  /// Rounds that ended as CERTIFIED BASED.
  int get basedCount => _count(basedKey);

  /// Squad Auction matches won in battle.
  int get auctionWins => _count(auctionWinsKey);

  /// Bids of at least half the remaining budget, including ALL IN.
  int get allInCount => _count(allInKey);

  Future<void> incrementUnhinged() => _bump(unhingedKey);
  Future<void> incrementBased() => _bump(basedKey);
  Future<void> incrementAuctionWins() => _bump(auctionWinsKey);
  Future<void> incrementAllIn() => _bump(allInKey);

  // Truck-kun Survival: highest floor cleared and the GREED playstyle signal.

  /// Highest floor (0-5) ever cleared in Truck-kun Survival.
  int get truckKunBestFloor => _count(truckKunFloorKey);

  Future<void> recordTruckKunFloor(int floor) async {
    if (floor > truckKunBestFloor) await _box.put(truckKunFloorKey, '$floor');
  }

  /// Times the player pushed their luck into Floor 4 or 5.
  int get greedCount => _count(greedKey);

  Future<void> incrementGreed() => _bump(greedKey);

  int _count(String key) => int.tryParse(_box.get(key) ?? '') ?? 0;

  Future<void> _bump(String key) => _box.put(key, '${_count(key) + 1}');

  LegacyStreak? _readLegacy() {
    final box = _legacyBox;
    if (box == null || !box.isOpen) return null;
    final model = box.get(legacyStreakKey);
    if (model == null) return null;
    return LegacyStreak(
      currentStreak: model.currentStreak,
      lastPlayedDate: model.lastPlayedDate,
    );
  }
}

final arcadeStateRepositoryProvider = Provider<ArcadeStateRepository>((ref) {
  return ArcadeStateRepository(
    box: Hive.box<String>(HiveBoxes.arcadeState),
    clock: ref.watch(clockProvider),
    legacyStreakBox: Hive.isBoxOpen(HiveBoxes.streak)
        ? Hive.box<StreakModel>(HiveBoxes.streak)
        : null,
  );
});
