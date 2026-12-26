import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/multiplayer_models.dart';
import '../domain/the_floor_models.dart';

/// The Floor 1v1 endpoints. Calls return the unwrapped payload, which may
/// carry `server_now` for clock sync.
class TheFloorPvpRepository {
  const TheFloorPvpRepository(this._dio);

  final Dio _dio;

  static String _base(String code) =>
      '/api/v1/multiplayer/rooms/$code/the-floor';

  Future<Map<String, dynamic>> fetchTheFloorState(String code) async =>
      unwrapBody((await _dio.get<Object?>('${_base(code)}/state')).data);

  Future<List<TheFloorSuggestion>> suggestTheFloorTitles(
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
        for (final e in list) ?TheFloorSuggestion.tryParse(e),
    ];
  }

  Future<Map<String, dynamic>> submitTheFloorGuess(
    String code, {
    int? animeId,
    String? title,
  }) async => unwrapBody(
    (await _dio.post<Object?>(
      '${_base(code)}/guess',
      data: {'anime_id': ?animeId, 'title': ?title},
    )).data,
  );

  Future<Map<String, dynamic>> passTheFloorCard(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/pass')).data);

  Future<Map<String, dynamic>> tickTheFloor(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/tick')).data);

  Future<Map<String, dynamic>> forfeitTheFloor(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/forfeit')).data);
}

final theFloorPvpRepositoryProvider = Provider<TheFloorPvpRepository>(
  (ref) => TheFloorPvpRepository(ref.watch(dioClientProvider)),
);
