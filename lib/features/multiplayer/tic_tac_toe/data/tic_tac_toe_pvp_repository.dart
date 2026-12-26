import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/multiplayer_models.dart';
import '../domain/tic_tac_toe_models.dart';

/// Anime Tic-Tac-Toe 1v1 endpoints. State calls return the unwrapped payload,
/// which may carry `server_now` for clock sync.
class TicTacToePvpRepository {
  const TicTacToePvpRepository(this._dio);

  final Dio _dio;

  static String _base(String code) =>
      '/api/v1/multiplayer/rooms/$code/tic-tac-toe';

  Future<Map<String, dynamic>> fetchTicTacToeState(String code) async =>
      unwrapBody((await _dio.get<Object?>('${_base(code)}/state')).data);

  Future<List<TicTacToeSuggestion>> suggestTicTacToeTitles(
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
        for (final e in list) ?TicTacToeSuggestion.tryParse(e),
    ];
  }

  /// Returns `{accepted, state}`.
  Future<Map<String, dynamic>> submitTicTacToeMove(
    String code, {
    required int cellIndex,
    int? animeId,
    String? title,
  }) async => unwrapBody(
    (await _dio.post<Object?>(
      '${_base(code)}/move',
      data: {'cell_index': cellIndex, 'anime_id': ?animeId, 'title': ?title},
    )).data,
  );

  Future<Map<String, dynamic>> tickTicTacToe(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/tick')).data);

  Future<Map<String, dynamic>> forfeitTicTacToe(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/forfeit')).data);
}

final ticTacToePvpRepositoryProvider = Provider<TicTacToePvpRepository>(
  (ref) => TicTacToePvpRepository(ref.watch(dioClientProvider)),
);
