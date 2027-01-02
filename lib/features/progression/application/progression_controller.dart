import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../mascot/domain/mascot_models.dart';
import '../../matches/application/match_providers.dart';
import '../data/match_outbox.dart';
import '../data/progression_repository.dart';
import '../domain/player_progression.dart';

/// App-wide XP / level / rank / coins snapshot. Cached for offline reads.
class ProgressionController extends Notifier<PlayerProgression> {
  static final Random _random = Random();

  /// Bumped by wardrobe changes, so a slower fetch cannot undo them.
  int _wardrobeRevision = 0;
  bool _disposed = false;
  bool _flushing = false;

  @override
  PlayerProgression build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    final repo = ref.read(progressionRepositoryProvider);
    Future.microtask(refresh);
    return repo.readCache() ?? const PlayerProgression();
  }

  /// Sends matches finished offline, then re-fetches `/progression/me`. Keeps
  /// the cached snapshot on failure.
  Future<void> refresh() async {
    if (_disposed) return;
    try {
      await _flushOutbox();
      if (_disposed) return;
      final repo = ref.read(progressionRepositoryProvider);
      final started = _wardrobeRevision;
      var fresh = await repo.fetchMe();
      if (_disposed) return;
      if (started != _wardrobeRevision) {
        fresh = _withWardrobe(fresh, state.coins, state.serverLoadout);
      }
      state = fresh;
      await repo.writeCache(fresh);
    } catch (e) {
      debugPrint('Progression refresh failed: $e');
    }
  }

  /// Replays queued matches, oldest first. One that still cannot be delivered
  /// stays queued; one the server refuses for good is dropped.
  Future<void> _flushOutbox() async {
    final outbox = ref.read(matchOutboxProvider);
    if (_flushing || outbox.pending().isEmpty) return;
    _flushing = true;
    final repo = ref.read(progressionRepositoryProvider);
    try {
      for (final match in outbox.pending()) {
        try {
          await repo.sendQueued(match);
        } catch (e) {
          if (e is DioException && e.response == null) return; // Still offline.
          if (MatchOutbox.shouldRetry(e)) continue;
          debugPrint('Dropped a rejected offline match: $e');
        }
        await outbox.remove(match.body['idempotency_key']);
        if (_disposed) return;
      }
      ref.invalidate(matchStatsProvider);
      ref.invalidate(matchHistoryProvider);
    } finally {
      _flushing = false;
    }
  }

  /// Claims a finished daily quest. Returns the coins paid, or a message.
  Future<({int coins, String? error})> claimQuest(String key) async {
    try {
      final repo = ref.read(progressionRepositoryProvider);
      final claim = await repo.claimQuest(key);
      if (_disposed) return (coins: claim.awarded, error: null);
      _wardrobeRevision++; // A slower refresh must not undo the new balance.
      state = PlayerProgression.fromJson({
        ...state.toJson(),
        'coins': claim.coins,
        'daily_quests': claim.quests.toJson(),
      });
      await repo.writeCache(state);
      return (coins: claim.awarded, error: null);
    } catch (e) {
      return (coins: 0, error: apiErrorMessage(e));
    }
  }

  /// Patches the balance from a server response ahead of the next refresh.
  Future<void> applyCoins(int coins) async {
    state = PlayerProgression.fromJson({...state.toJson(), 'coins': coins});
    await ref.read(progressionRepositoryProvider).writeCache(state);
  }

  /// Applies what the wardrobe just changed, ahead of the next refresh.
  Future<void> applyWardrobe({int? coins, MascotLoadout? loadout}) async {
    _wardrobeRevision++;
    state = _withWardrobe(
      state,
      coins ?? state.coins,
      loadout ?? state.serverLoadout,
    );
    await ref.read(progressionRepositoryProvider).writeCache(state);
  }

  static PlayerProgression _withWardrobe(
    PlayerProgression p,
    int coins,
    MascotLoadout? loadout,
  ) => PlayerProgression.fromJson({
    ...p.toJson(),
    'coins': coins,
    'mascot_loadout': ?loadout?.toJson(),
  });

  /// Equips a Guild License finish the player's level has unlocked. Returns a
  /// message on failure, and changes nothing then.
  Future<String?> equipLicenseTier(String tier, {required int minLevel}) async {
    if (state.level < minLevel) return 'Unlocks at Lv. $minLevel';
    try {
      final repo = ref.read(progressionRepositoryProvider);
      await repo.equipLicenseTier(tier);
      state = PlayerProgression.fromJson({
        ...state.toJson(),
        'license_tier': tier,
      });
      await repo.writeCache(state);
      return null;
    } catch (e) {
      return apiErrorMessage(e);
    }
  }

  /// Records one finished match. Returns null when offline or rejected, so
  /// callers just skip the reward UI; an offline match is queued and sent on
  /// the next [refresh]. Never throws.
  Future<RecordMatchResult?> recordMatch({
    required String source,
    required bool won,
    int score = 0,
    int roundsPlayed = 1,
    Map<String, dynamic>? metadata,
    String? idempotencyKey,
  }) async {
    // Revisitable results pass a stable key so reopening can't re-award.
    final key =
        idempotencyKey ??
        '${source}_${DateTime.now().millisecondsSinceEpoch}_'
            '${_random.nextInt(1 << 32).toRadixString(36)}';
    final match = <String, dynamic>{
      'source': source,
      'won': won,
      'score': score,
      'rounds_played': roundsPlayed,
      'idempotency_key': key,
      'metadata': ?metadata,
    };
    final outbox = ref.read(matchOutboxProvider);
    try {
      final repo = ref.read(progressionRepositoryProvider);
      final result = await repo.recordMatch(match);
      if (_disposed) return result;
      // The response carries no loadout, card finish or quests: keep those.
      state = PlayerProgression.fromJson({
        ..._withWardrobe(
          result.progression,
          result.progression.coins,
          result.progression.serverLoadout ?? state.serverLoadout,
        ).toJson(),
        'license_tier': ?(result.progression.licenseTier ?? state.licenseTier),
        'daily_quests': ?state.dailyQuests?.toJson(),
      });
      await repo.writeCache(state);
      if (!result.duplicate) {
        // New match: stats and the feed must show it without a restart.
        ref.invalidate(matchStatsProvider);
        ref.invalidate(matchHistoryProvider);
      }
      return result;
    } catch (e) {
      debugPrint('Record match failed: $e');
      if (MatchOutbox.shouldRetry(e)) {
        await outbox.add(ProgressionRepository.recordPath, match);
      }
      return null;
    }
  }
}

final progressionControllerProvider =
    NotifierProvider<ProgressionController, PlayerProgression>(
      ProgressionController.new,
    );
