import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/multiplayer_models.dart';

/// Anime Blitz Duel 1v1 endpoints. Each returns the unwrapped state payload,
/// which may carry `server_now` for clock sync.
class AnimeBlitzPvpRepository {
  const AnimeBlitzPvpRepository(this._dio);

  final Dio _dio;

  static String _base(String code) =>
      '/api/v1/multiplayer/rooms/$code/anime-blitz';

  Future<Map<String, dynamic>> fetchAnimeBlitzState(String code) async =>
      unwrapBody((await _dio.get<Object?>('${_base(code)}/state')).data);

  Future<Map<String, dynamic>> submitAnimeBlitzAnswer(
    String code, {
    required int roundIndex,
    required dynamic optionId,
  }) async => unwrapBody(
    (await _dio.post<Object?>(
      '${_base(code)}/answer',
      data: {'round_index': roundIndex, 'option_id': optionId},
    )).data,
  );

  Future<Map<String, dynamic>> tickAnimeBlitz(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/tick')).data);

  Future<Map<String, dynamic>> forfeitAnimeBlitz(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/forfeit')).data);
}

final animeBlitzPvpRepositoryProvider = Provider<AnimeBlitzPvpRepository>(
  (ref) => AnimeBlitzPvpRepository(ref.watch(dioClientProvider)),
);
