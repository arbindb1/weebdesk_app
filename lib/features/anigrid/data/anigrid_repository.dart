import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/anigrid_puzzle.dart';
import '../domain/grid_anime.dart';
import 'anigrid_mock_deck.dart';

/// AniGrid API. `X-Guest-UUID` is attached by [dioClientProvider].
class AniGridRepository {
  AniGridRepository(this._dio);

  static const String path = '/api/v1/arcade/anigrid';
  static const String guessPath = '$path/guess';

  /// Existing public anime lookup, reused for the picker.
  static const String searchPath = '/api/v1/tier-lists/anime-pool';
  static const int searchLimit = 8;

  final Dio _dio;

  /// Throws on failure; the caller falls back to an offline grid.
  Future<AniGridPuzzle> fetchToday() async {
    final response = await _dio.get<Json>(path);
    return AniGridPuzzle.fromJson(dataObject(response.data));
  }

  /// Offline grids are judged on-device.
  Future<GridGuessResult> submitGuess({
    required AniGridPuzzle puzzle,
    required int row,
    required int col,
    required GridAnime anime,
  }) async {
    if (puzzle.isOffline) {
      return AniGridMockDeck.judge(puzzle, row, col, anime.id);
    }
    final response = await _dio.post<Json>(
      guessPath,
      data: {
        'puzzle_id': puzzle.id,
        'cell': [row, col],
        'anime_id': anime.apiId,
      },
    );
    return GridGuessResult.fromJson(dataObject(response.data));
  }

  /// Offline grids search the bundled anime; server grids fall back to them.
  Future<List<GridAnime>> search(String query, {required bool offline}) async {
    List<GridAnime> local() =>
        AniGridMockDeck.search(query).take(searchLimit).toList();
    if (offline) return local();
    try {
      final response = await _dio.get<Json>(
        searchPath,
        queryParameters: {'q': query, 'limit': searchLimit},
      );
      return dataList(
        response.data,
      ).map(GridAnime.tryParse).nonNulls.take(searchLimit).toList();
    } catch (_) {
      return local();
    }
  }
}

final aniGridRepositoryProvider = Provider<AniGridRepository>((ref) {
  return AniGridRepository(ref.watch(dioClientProvider));
});
