import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/daily_drop_puzzle.dart';

/// Daily Drop API. `X-Guest-UUID` is attached by [dioClientProvider].
class DailyDropRepository {
  DailyDropRepository(this._dio);

  static const String path = '/api/v1/arcade/daily-drop';
  static const String guessPath = '$path/guess';

  final Dio _dio;

  Future<DailyDropPuzzle> fetchToday() async {
    final response = await _dio.get<Json>(path);
    return DailyDropPuzzle.fromJson(dataObject(response.data));
  }

  /// An empty [guess] is a skip.
  Future<GuessResult> submitGuess({
    required String puzzleId,
    required String guess,
    required int attempt,
  }) async {
    final response = await _dio.post<Json>(
      guessPath,
      data: {
        'puzzle_id': puzzleId,
        'guess': guess,
        'attempt': attempt,
        'skipped': guess.isEmpty,
      },
    );
    return GuessResult.fromJson(dataObject(response.data));
  }
}

final dailyDropRepositoryProvider = Provider<DailyDropRepository>((ref) {
  return DailyDropRepository(ref.watch(dioClientProvider));
});
