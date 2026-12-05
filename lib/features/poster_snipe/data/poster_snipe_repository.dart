import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/poster_puzzle.dart';
import '../domain/poster_title.dart';
import 'poster_snipe_mock_deck.dart';

/// Poster Snipe API. `X-Guest-UUID` is attached by [dioClientProvider].
class PosterSnipeRepository {
  PosterSnipeRepository(this._dio);

  static const String path = '/api/v1/arcade/poster-snipe';
  static const String guessPath = '$path/guess';

  /// Existing public anime lookup, reused for the title catalog and search.
  static const String searchPath = '/api/v1/tier-lists/anime-pool';
  static const int catalogLimit = 100;

  final Dio _dio;

  /// Throws on failure; the caller decides whether an offline puzzle is fair.
  Future<PosterPuzzle> fetchToday() async {
    final response = await _dio.get<Json>(path);
    final puzzle = PosterPuzzle.fromJson(dataObject(response.data));
    return puzzle.withHints(
      overlayPosterHints(
        puzzle.hints,
        PosterSnipeMockDeck.hintsForImage(puzzle.imageUrl),
      ),
    );
  }

  /// Puzzles with a known title are judged on-device.
  Future<PosterGuessResult> submitGuess({
    required PosterPuzzle puzzle,
    required String guess,
    required int attempt,
  }) async {
    final title = puzzle.title;
    if (title != null) {
      final correct = PosterSnipeMockDeck.matches(title, guess);
      return PosterGuessResult(
        correct: correct,
        answerTitle: correct || attempt >= kPosterAttempts ? title : null,
      );
    }
    final response = await _dio.post<Json>(
      guessPath,
      data: {
        'puzzle_id': puzzle.id,
        'guess': guess,
        'attempt': attempt,
        'skipped': guess == kPosterSkip,
      },
    );
    return PosterGuessResult.fromJson(dataObject(response.data));
  }

  /// The searchable titles: the server's, plus every bundled one. Bundled
  /// only when the server cannot be reached.
  Future<List<PosterTitle>> fetchCatalog() async => mergePosterTitles(
    await _titles({'limit': catalogLimit}),
    PosterSnipeMockDeck.catalog,
  );

  /// Server titles for [query], covering what the catalog page left out.
  /// Empty when unreachable.
  Future<List<PosterTitle>> search(String query) =>
      _titles({'q': query, 'limit': kPosterChipLimit});

  Future<List<PosterTitle>> _titles(Map<String, Object> query) async {
    try {
      final response = await _dio.get<Json>(searchPath, queryParameters: query);
      return [
        for (final anime in dataList(response.data))
          ?PosterTitle.fromJson(anime),
      ];
    } catch (_) {
      return const [];
    }
  }
}

final posterSnipeRepositoryProvider = Provider<PosterSnipeRepository>((ref) {
  return PosterSnipeRepository(ref.watch(dioClientProvider));
});

/// Loaded once per visit to the screen.
final posterCatalogProvider = FutureProvider.autoDispose<List<PosterTitle>>(
  (ref) => ref.watch(posterSnipeRepositoryProvider).fetchCatalog(),
);
