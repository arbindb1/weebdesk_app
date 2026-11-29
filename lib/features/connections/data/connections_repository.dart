import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/connections_puzzle.dart';
import 'connections_mock_deck.dart';

/// AniConnections API. `X-Guest-UUID` is attached by [dioClientProvider].
class ConnectionsRepository {
  ConnectionsRepository(this._dio);

  static const String path = '/api/v1/arcade/connections';
  static const String guessPath = '$path/guess';

  final Dio _dio;

  /// Throws on failure; the caller falls back to an offline puzzle.
  Future<ConnectionsPuzzle> fetchToday() async {
    final response = await _dio.get<Json>(path);
    return ConnectionsPuzzle.fromJson(dataObject(response.data));
  }

  /// Offline puzzles are judged on-device.
  Future<ConnectionsGuessResult> submitGuess({
    required ConnectionsPuzzle puzzle,
    required Set<String> tileIds,
  }) async {
    if (puzzle.isOffline) return ConnectionsMockDeck.judge(puzzle, tileIds);
    final response = await _dio.post<Json>(
      guessPath,
      data: {
        'puzzle_id': puzzle.id,
        'tile_ids': [for (final id in tileIds) puzzle.tile(id).apiId],
      },
    );
    return ConnectionsGuessResult.fromJson(dataObject(response.data));
  }
}

final connectionsRepositoryProvider = Provider<ConnectionsRepository>((ref) {
  return ConnectionsRepository(ref.watch(dioClientProvider));
});
