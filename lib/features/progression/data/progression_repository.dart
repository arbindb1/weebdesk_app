import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/hive_boxes.dart';
import '../domain/player_progression.dart';

class ProgressionRepository {
  const ProgressionRepository(this._dio);

  final Dio _dio;

  static const String mePath = '/api/v1/progression/me';
  static const String recordPath = '/api/v1/progression/record-match';
  static const String _cacheKey = 'progression_cache';

  Future<PlayerProgression> fetchMe() async {
    final response = await _dio.get<Object?>(mePath);
    return PlayerProgression.fromJson(response.data);
  }

  Future<RecordMatchResult> recordMatch({
    required String source,
    required bool won,
    int score = 0,
    int roundsPlayed = 1,
    required String idempotencyKey,
    Map<String, dynamic>? metadata,
  }) async {
    final response = await _dio.post<Object?>(
      recordPath,
      data: {
        'source': source,
        'won': won,
        'score': score,
        'rounds_played': roundsPlayed,
        'idempotency_key': idempotencyKey,
        'metadata': ?metadata,
      },
    );
    return RecordMatchResult.fromJson(response.data);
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
