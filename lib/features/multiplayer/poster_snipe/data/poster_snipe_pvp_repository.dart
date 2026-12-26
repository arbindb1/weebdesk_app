import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/multiplayer_models.dart';

/// Poster Snipe 1v1 endpoints. Each returns the unwrapped state payload, which
/// may carry `server_now` for clock sync.
class PosterSnipePvpRepository {
  const PosterSnipePvpRepository(this._dio);

  final Dio _dio;

  static String _base(String code) =>
      '/api/v1/multiplayer/rooms/$code/poster-snipe';

  Future<Map<String, dynamic>> fetchPosterSnipeState(String code) async =>
      unwrapBody((await _dio.get<Object?>('${_base(code)}/state')).data);

  Future<Map<String, dynamic>> submitPosterSnipeAnswer(
    String code, {
    required int roundIndex,
    required dynamic optionId,
  }) async => unwrapBody(
    (await _dio.post<Object?>(
      '${_base(code)}/answer',
      data: {'round_index': roundIndex, 'option_id': optionId},
    )).data,
  );

  Future<Map<String, dynamic>> tickPosterSnipe(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/tick')).data);

  Future<Map<String, dynamic>> forfeitPosterSnipe(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/forfeit')).data);
}

final posterSnipePvpRepositoryProvider = Provider<PosterSnipePvpRepository>(
  (ref) => PosterSnipePvpRepository(ref.watch(dioClientProvider)),
);
