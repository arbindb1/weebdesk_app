import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../mascot/domain/mascot_models.dart';
import '../../matches/application/match_providers.dart';
import '../data/progression_repository.dart';
import '../domain/player_progression.dart';

/// App-wide XP / level / rank / coins snapshot. Cached for offline reads.
class ProgressionController extends Notifier<PlayerProgression> {
  static final Random _random = Random();

  /// Bumped by wardrobe changes, so a slower fetch cannot undo them.
  int _wardrobeRevision = 0;

  @override
  PlayerProgression build() {
    final repo = ref.read(progressionRepositoryProvider);
    Future.microtask(refresh);
    return repo.readCache() ?? const PlayerProgression();
  }

  /// Re-fetches `/progression/me`. Keeps the cached snapshot on failure.
  Future<void> refresh() async {
    try {
      final repo = ref.read(progressionRepositoryProvider);
      final started = _wardrobeRevision;
      var fresh = await repo.fetchMe();
      if (started != _wardrobeRevision) {
        fresh = _withWardrobe(fresh, state.coins, state.serverLoadout);
      }
      state = fresh;
      await repo.writeCache(fresh);
    } catch (e) {
      debugPrint('Progression refresh failed: $e');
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

  /// Records one finished match. Returns null when offline or rejected, so
  /// callers just skip the reward UI. Never throws.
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
    try {
      final repo = ref.read(progressionRepositoryProvider);
      final result = await repo.recordMatch(
        source: source,
        won: won,
        score: score,
        roundsPlayed: roundsPlayed,
        idempotencyKey: key,
        metadata: metadata,
      );
      // The response carries no loadout: keep the one being worn.
      state = _withWardrobe(
        result.progression,
        result.progression.coins,
        result.progression.serverLoadout ?? state.serverLoadout,
      );
      await repo.writeCache(state);
      if (!result.duplicate) {
        // New match: stats and the feed must show it without a restart.
        ref.invalidate(matchStatsProvider);
        ref.invalidate(matchHistoryProvider);
      }
      return result;
    } catch (e) {
      debugPrint('Record match failed: $e');
      return null;
    }
  }
}

final progressionControllerProvider =
    NotifierProvider<ProgressionController, PlayerProgression>(
      ProgressionController.new,
    );
