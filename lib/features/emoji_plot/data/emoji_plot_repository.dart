import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/emoji_puzzle.dart';
import 'emoji_plot_mock_deck.dart';

/// Emoji Plot API. `X-Guest-UUID` is attached by [dioClientProvider].
class EmojiPlotRepository {
  EmojiPlotRepository(this._dio);

  static const String path = '/api/v1/arcade/emoji-plot';
  static const String guessPath = '$path/guess';

  /// Existing public anime lookup, reused for autocomplete.
  static const String searchPath = '/api/v1/tier-lists/anime-pool';
  static const int suggestionLimit = 5;

  final Dio _dio;

  /// Throws on failure; the caller decides whether an offline puzzle is fair.
  /// [round] 0 is the daily puzzle; higher numbers are practice.
  Future<EmojiPuzzle> fetchToday({int round = 0}) async {
    final response = await _dio.get<Json>(
      path,
      queryParameters: {if (round > 0) 'round': round},
    );
    return EmojiPuzzle.fromJson(dataObject(response.data));
  }

  /// Offline puzzles are judged on-device.
  Future<EmojiGuessResult> submitGuess({
    required String puzzleId,
    required String guess,
    required int attempt,
    int round = 0,
  }) async {
    if (puzzleId.startsWith(kLocalEmojiPrefix)) {
      final correct = EmojiPlotMockDeck.matches(puzzleId, guess);
      return EmojiGuessResult(
        correct: correct,
        answerTitle: correct || attempt >= kEmojiAttempts
            ? EmojiPlotMockDeck.titleOf(puzzleId)
            : null,
      );
    }
    final response = await _dio.post<Json>(
      guessPath,
      data: {
        'puzzle_id': puzzleId,
        'guess': guess,
        'attempt': attempt,
        if (round > 0) 'round': round,
      },
    );
    return EmojiGuessResult.fromJson(dataObject(response.data));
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
      return EmojiPlotMockDeck.search(query).take(suggestionLimit).toList();
    }
  }
}

final emojiPlotRepositoryProvider = Provider<EmojiPlotRepository>((ref) {
  return EmojiPlotRepository(ref.watch(dioClientProvider));
});
