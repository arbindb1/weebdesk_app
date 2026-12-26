import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/multiplayer_models.dart';
import '../domain/anime_chain_models.dart';

/// Anime Chain 1v1 endpoints. State calls return the unwrapped payload, which
/// may carry `server_now` for clock sync.
class AnimeChainPvpRepository {
  const AnimeChainPvpRepository(this._dio);

  final Dio _dio;

  static String _base(String code) =>
      '/api/v1/multiplayer/rooms/$code/anime-chain';

  Future<Map<String, dynamic>> fetchAnimeChainState(String code) async =>
      unwrapBody((await _dio.get<Object?>('${_base(code)}/state')).data);

  Future<List<AnimeChainSuggestion>> suggestAnimeChainTitles(
    String code,
    String query,
  ) async {
    final res = await _dio.get<Object?>(
      '${_base(code)}/suggest',
      queryParameters: {'q': query},
    );
    final body = res.data;
    Object? list = body;
    if (body is Map) list = body['data'] ?? body['suggestions'];
    if (list is Map) list = list['suggestions'] ?? list['data'];
    return [
      if (list is List)
        for (final e in list) ?AnimeChainSuggestion.tryParse(e),
    ];
  }

  Future<Map<String, dynamic>> submitAnimeChainLink(
    String code, {
    int? animeId,
    String? title,
  }) async => unwrapBody(
    (await _dio.post<Object?>(
      '${_base(code)}/submit',
      data: {'anime_id': ?animeId, 'title': ?title},
    )).data,
  );

  Future<Map<String, dynamic>> tickAnimeChain(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/tick')).data);

  Future<Map<String, dynamic>> forfeitAnimeChain(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/forfeit')).data);
}

final animeChainPvpRepositoryProvider = Provider<AnimeChainPvpRepository>(
  (ref) => AnimeChainPvpRepository(ref.watch(dioClientProvider)),
);
