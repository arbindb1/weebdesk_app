import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../matches/application/match_providers.dart';
import '../../progression/application/progression_controller.dart';
import '../data/pass_and_play_repository.dart';
import '../domain/party_reward.dart';

/// One play-through, from the server's point of view.
class PartySession {
  PartySession()
    : id =
          '${DateTime.now().microsecondsSinceEpoch}_'
          '${Random().nextInt(1 << 32).toRadixString(36)}',
      startedAt = DateTime.now();

  final String id;
  final DateTime startedAt;

  int get seconds => DateTime.now().difference(startedAt).inSeconds;
}

/// Completes a session and refreshes progression and match history. Takes the
/// container because the screen may be closed before the reply.
Future<PartyReward?> completePartySession(
  ProviderContainer container, {
  required String gameType,
  required String idempotencyKey,
  required int playersCount,
  required int roundsPlayed,
  required int durationSeconds,
  required Map<String, dynamic> summary,
}) async {
  final reward = await container
      .read(passAndPlayRepositoryProvider)
      .completePassAndPlaySession(
        gameType: gameType,
        idempotencyKey: idempotencyKey,
        playersCount: playersCount,
        roundsPlayed: roundsPlayed,
        durationSeconds: durationSeconds,
        summary: summary,
      );
  if (reward != null) {
    container
      ..invalidate(progressionControllerProvider)
      ..invalidate(matchStatsProvider)
      ..invalidate(matchHistoryProvider);
  }
  return reward;
}
