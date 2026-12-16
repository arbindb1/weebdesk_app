import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../../../core/storage/hive_boxes.dart';
import '../domain/league_models.dart';

class LeagueRepository {
  const LeagueRepository(this._dio);

  final Dio _dio;

  static const String currentPath = '/api/v1/leagues/current';
  static const String claimPath = '/api/v1/leagues/claim-reward';
  static const String historyPath = '/api/v1/leagues/history';
  static const String _cacheKey = 'league_cache';

  Future<LeagueSnapshot> fetchCurrentLeague() async {
    final response = await _dio.get<Object?>(currentPath);
    return LeagueSnapshot.fromJson(dataObject(response.data));
  }

  Future<LeagueClaim> claimReward() async {
    final response = await _dio.post<Object?>(claimPath);
    return LeagueClaim.fromJson(dataObject(response.data));
  }

  Future<List<LeagueHistoryItem>> fetchHistory() async {
    final response = await _dio.get<Object?>(historyPath);
    return [
      for (final row in dataList(response.data))
        LeagueHistoryItem.fromJson(row),
    ];
  }

  /// Last server snapshot, so the screen renders at once and works offline.
  LeagueSnapshot? readCache() {
    try {
      final raw = Hive.box<String>(HiveBoxes.identity).get(_cacheKey);
      if (raw == null) return null;
      return LeagueSnapshot.fromJson(jsonDecode(raw) as Json);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeCache(LeagueSnapshot snapshot) async {
    try {
      await Hive.box<String>(
        HiveBoxes.identity,
      ).put(_cacheKey, jsonEncode(snapshot.toJson()));
    } catch (_) {
      // A cache miss must never break the screen.
    }
  }
}

final leagueRepositoryProvider = Provider<LeagueRepository>(
  (ref) => LeagueRepository(ref.watch(dioClientProvider)),
);
