import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../../../core/storage/hive_boxes.dart';
import '../domain/daily_quests.dart';
import '../domain/player_progression.dart';
import 'match_outbox.dart';

class ProgressionRepository {
  const ProgressionRepository(this._dio);

  final Dio _dio;

  static const String mePath = '/api/v1/progression/me';
  static const String recordPath = '/api/v1/progression/record-match';
  static const String licenseTierPath = '/api/v1/progression/license-tier';
  static const String _cacheKey = 'progression_cache';

  Future<PlayerProgression> fetchMe() async {
    final response = await _dio.get<Object?>(mePath);
    return PlayerProgression.fromJson(response.data);
  }

  /// The server rejects (403) a tier above the player's level.
  Future<void> equipLicenseTier(String tier) =>
      _dio.put<Object?>(licenseTierPath, data: {'tier': tier});

  /// [match] is the request body: source, won, score, rounds_played,
  /// idempotency_key and optional metadata.
  Future<RecordMatchResult> recordMatch(Map<String, dynamic> match) async {
    final response = await _dio.post<Object?>(recordPath, data: match);
    return RecordMatchResult.fromJson(response.data);
  }

  /// Delivers a match that was finished offline.
  Future<void> sendQueued(QueuedMatch match) =>
      _dio.post<Object?>(match.path, data: match.body);

  /// Pays a finished daily quest. 409 when it expired or is not finished.
  Future<({int coins, int awarded, DailyQuests quests})> claimQuest(
    String key,
  ) async {
    final response = await _dio.post<Object?>(
      '/api/v1/progression/quests/$key/claim',
    );
    final data = dataObject(response.data);
    return (
      coins: jsonInt(data['coins']),
      awarded: jsonInt(data['coins_awarded']),
      quests: DailyQuests.fromJson(data['daily_quests'] as Json),
    );
  }

  /// Last server snapshot, so the profile is real while offline.
  PlayerProgression? readCache() {
    try {
      final raw = Hive.box<String>(HiveBoxes.identity).get(_cacheKey);
      if (raw == null) return null;
      return PlayerProgression.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> writeCache(PlayerProgression p) async {
    try {
      await Hive.box<String>(
        HiveBoxes.identity,
      ).put(_cacheKey, jsonEncode(p.toJson()));
    } catch (_) {
      // A cache miss must never break play.
    }
  }
}

final progressionRepositoryProvider = Provider<ProgressionRepository>(
  (ref) => ProgressionRepository(ref.watch(dioClientProvider)),
);
