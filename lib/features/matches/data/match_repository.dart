import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/hive_boxes.dart';
import '../domain/match_models.dart';

class MatchRepository {
  const MatchRepository(this._dio);

  final Dio _dio;

  static const String historyPath = '/api/v1/matches/history';
  static const String statsPath = '/api/v1/matches/stats';
  static const String eloPath = '/api/v1/leaderboard/elo';
  static const String _statsKey = 'match_stats_cache';
  static const String _eloKey = 'global_elo_cache';

  Future<PaginatedMatchHistory> fetchHistory({
    int page = 1,
    int perPage = 20,
    String? gameType,
    String? mode,
    bool? rankedOnly,
  }) async {
    final response = await _dio.get<Object?>(
      historyPath,
      queryParameters: {
        'page': page,
        'per_page': perPage,
        'game_type': ?gameType,
        'mode': ?mode,
        if (rankedOnly != null) 'ranked_only': rankedOnly ? 1 : 0,
      },
    );
    return PaginatedMatchHistory.fromJson(response.data);
  }

  Future<MatchStatsSnapshot> fetchStats() async {
    final response = await _dio.get<Object?>(statsPath);
    return MatchStatsSnapshot.fromJson(response.data);
  }

  Future<GlobalEloLeaderboard> fetchGlobalEloLeaderboard() async {
    final response = await _dio.get<Object?>(eloPath);
    return GlobalEloLeaderboard.fromJson(response.data);
  }

  MatchStatsSnapshot? readStatsCache() =>
      _read(_statsKey, MatchStatsSnapshot.fromJson);

  Future<void> writeStatsCache(MatchStatsSnapshot s) =>
      _write(_statsKey, s.toJson());

  GlobalEloLeaderboard? readEloCache() =>
      _read(_eloKey, GlobalEloLeaderboard.fromJson);

  Future<void> writeEloCache(GlobalEloLeaderboard b) =>
      _write(_eloKey, b.toJson());

  T? _read<T>(String key, T Function(Object?) parse) {
    try {
      final raw = Hive.box<String>(HiveBoxes.identity).get(key);
      return raw == null ? null : parse(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(String key, Map<String, dynamic> json) async {
    try {
      await Hive.box<String>(HiveBoxes.identity).put(key, jsonEncode(json));
    } catch (_) {
      // A cache miss must never break the screen.
    }
  }
}

final matchRepositoryProvider = Provider<MatchRepository>(
  (ref) => MatchRepository(ref.watch(dioClientProvider)),
);
