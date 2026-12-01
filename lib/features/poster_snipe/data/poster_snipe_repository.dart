import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/poster_puzzle.dart';
import 'poster_snipe_mock_deck.dart';

/// Poster Snipe API. `X-Guest-UUID` is attached by [dioClientProvider].
class PosterSnipeRepository {
  PosterSnipeRepository(this._dio);

  static const String path = '/api/v1/arcade/poster-snipe';
  static const String guessPath = '$path/guess';

  /// Existing public anime lookup, reused for autocomplete.
  static const String searchPath = '/api/v1/tier-lists/anime-pool';
  static const int suggestionLimit = 5;

  final Dio _dio;

  /// Throws on failure; the caller decides whether an offline puzzle is fair.
  /// [round] 0 is the daily puzzle; higher numbers are practice.
  Future<PosterPuzzle> fetchToday({int round = 0}) async {
    final response = await _dio.get<Json>(
      path,
      queryParameters: {if (round > 0) 'round': round},
    );
    return PosterPuzzle.fromJson(dataObject(response.data));
  }

  /// Offline puzzles are judged on-device.
  Future<PosterGuessResult> submitGuess({
    required PosterPuzzle puzzle,
    required String guess,
    required int attempt,
    int round = 0,
  }) async {
    if (puzzle.isOffline) {
      final correct = PosterSnipeMockDeck.matches(puzzle.id, guess);
      return PosterGuessResult(
        correct: correct,
        answerTitle: correct || attempt >= kPosterAttempts
            ? PosterSnipeMockDeck.titleOf(puzzle.id)
            : null,
      );
    }
    final response = await _dio.post<Json>(
      guessPath,
      data: {
        'puzzle_id': puzzle.id,
        'guess': guess,
        'attempt': attempt,
        'skipped': guess == kPosterSkip,
        if (round > 0) 'round': round,
      },
    );
    return PosterGuessResult.fromJson(dataObject(response.data));
  }

  /// Title suggestions; falls back to the bundled titles.
  Future<List<String>> search(String query) async {
    try {
      final response = await _dio.get<Json>(
        searchPath,
        queryParameters: {'q': query, 'limit': suggestionLimit},
      );
      return [
        for (final anime in dataList(response.data))
          if (anime['title'] is String) anime['title'] as String,
      ].take(suggestionLimit).toList();
    } catch (_) {
      return PosterSnipeMockDeck.search(query).take(suggestionLimit).toList();
    }
  }
}

final posterSnipeRepositoryProvider = Provider<PosterSnipeRepository>((ref) {
  return PosterSnipeRepository(ref.watch(dioClientProvider));
});
