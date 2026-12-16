import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/progression_repository.dart';
import '../domain/player_progression.dart';

/// App-wide XP / level / rank / coins snapshot. Cached for offline reads.
class ProgressionController extends Notifier<PlayerProgression> {
  static final Random _random = Random();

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
      final fresh = await repo.fetchMe();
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
      state = result.progression;
      await repo.writeCache(result.progression);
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
