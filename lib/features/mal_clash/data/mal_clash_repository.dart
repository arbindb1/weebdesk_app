import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/clash_round.dart';

/// MAL Clash API. `X-Guest-UUID` is attached by [dioClientProvider].
class MalClashRepository {
  MalClashRepository(this._dio);

  static const String path = '/api/v1/arcade/mal-clash';
  static const String guessPath = '$path/guess';
  static const int batchSize = 10;

  final Dio _dio;

  Future<List<ClashRound>> fetchBatch(ClashStat stat) async {
    final response = await _dio.get<Json>(
      path,
      queryParameters: {'stat': stat.name, 'rounds': batchSize},
    );
    return dataList(response.data).map(ClashRound.fromJson).toList();
  }

  Future<ClashResult> submitGuess(ClashRound round, ClashGuess guess) async {
    final response = await _dio.post<Json>(
      guessPath,
      data: {
        'stat': round.stat.name,
        'left_id': round.left.id,
        'right_id': round.right.id,
        'guess': guess.name,
      },
    );
    return ClashResult.fromJson(dataObject(response.data));
  }
}

final malClashRepositoryProvider = Provider<MalClashRepository>((ref) {
  return MalClashRepository(ref.watch(dioClientProvider));
});
