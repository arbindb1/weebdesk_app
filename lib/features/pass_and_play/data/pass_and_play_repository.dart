import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../../progression/data/match_outbox.dart';
import '../domain/party_reward.dart';
import '../pass_the_bomb/domain/bomb_pack.dart';
import '../pass_the_bomb/domain/bomb_prompt.dart';
import '../weeb_feud/domain/feud_board.dart';

/// The unified Pass & Play API. Fetches throw on failure so each game can pick
/// its own offline fallback.
class PassAndPlayRepository {
  const PassAndPlayRepository(this._dio);

  final Dio _dio;

  static const String decksPath = '/api/v1/pass-and-play/decks';
  static const String bombPath = '/api/v1/pass-and-play/pass-the-bomb/prompts';
  static const String feudPath = '/api/v1/pass-and-play/family-feud/boards';
  static const String completePath = '/api/v1/pass-and-play/complete';

  /// Cap on a whole request, so a weak signal does not hold up the party.
  static const Duration patience = Duration(seconds: 6);

  Future<Json> _get(String path, [Map<String, dynamic>? query]) async {
    final response = await _dio
        .get<Object?>(path, queryParameters: query)
        .timeout(patience);
    return response.data as Json;
  }

  Future<List<BombPack>> fetchBombPacks() async {
    final body = await _get(decksPath);
    final rows = (body['pass_the_bomb'] as Map)['packs'] as List;
    return [for (final row in rows.cast<Json>()) BombPack.fromJson(row)];
  }

  Future<List<BombPrompt>> fetchPassTheBombPrompts({
    String pack = 'classic',
    int count = 20,
  }) async {
    final body = await _get(bombPath, {'pack': pack, 'count': count});
    final rows = body['prompts'] as List;
    return [for (final row in rows.cast<Json>()) BombPrompt.fromJson(row)];
  }

  Future<FeudBoardSet> fetchFamilyFeudBoards({
    int rounds = 3,
    bool includeFastMoney = true,
  }) async => FeudBoardSet.fromJson(
    await _get(feudPath, {
      'rounds': rounds,
      // Laravel's boolean() reads '1' / '0'.
      'include_fast_money': includeFastMoney ? 1 : 0,
    }),
  );

  /// Grants casual XP and coins and logs the history row. Replaying a key
  /// does not award twice. Returns null when offline or rejected; an offline
  /// party is queued and paid on the next progression refresh.
  Future<PartyReward?> completePassAndPlaySession({
    required String gameType,
    required String idempotencyKey,
    required int playersCount,
    required int roundsPlayed,
    required int durationSeconds,
    required Map<String, dynamic> summary,
  }) async {
    final body = <String, dynamic>{
      'game_type': gameType,
      'idempotency_key': idempotencyKey,
      'players_count': playersCount,
      // The server's accepted ranges.
      'rounds_played': roundsPlayed.clamp(1, 30),
      'duration_seconds': durationSeconds.clamp(10, 7200),
      'summary': summary,
    };
    try {
      final response = await _dio.post<Object?>(completePath, data: body);
      return PartyReward.fromJson(response.data as Json);
    } catch (error) {
      debugPrint('Party completion failed: $error');
      if (MatchOutbox.shouldRetry(error)) {
        await const MatchOutbox().add(completePath, body);
      }
      return null;
    }
  }
}

final passAndPlayRepositoryProvider = Provider<PassAndPlayRepository>(
  (ref) => PassAndPlayRepository(ref.watch(dioClientProvider)),
);
