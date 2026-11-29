import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../../red_flag_scanner/data/red_flag_repository.dart';
import '../domain/wordle_character.dart';
import '../domain/wordle_puzzle.dart';
import 'character_wordle_mock_deck.dart';

/// Character Wordle API. `X-Guest-UUID` is attached by [dioClientProvider].
class CharacterWordleRepository {
  CharacterWordleRepository(this._dio, this._characters);

  static const String path = '/api/v1/arcade/character-wordle';
  static const String guessPath = '$path/guess';
  static const int searchLimit = 8;

  final Dio _dio;

  /// Reused for search (`GET /api/v1/arcade/red-flag/characters`).
  final RedFlagRepository _characters;

  /// Throws on failure; the caller falls back to an offline puzzle.
  Future<WordlePuzzle> fetchToday() async {
    final response = await _dio.get<Json>(path);
    return WordlePuzzle.fromJson(dataObject(response.data));
  }

  /// Offline puzzles are judged on-device.
  Future<WordleGuessResult> submitGuess({
    required WordlePuzzle puzzle,
    required WordleSuggestion guess,
  }) async {
    if (puzzle.isOffline) {
      return CharacterWordleMockDeck.judge(puzzle, guess.id);
    }
    final id = guess.apiId;
    if (id == null) {
      throw StateError('Bundled character on a server puzzle: ${guess.id}');
    }
    final response = await _dio.post<Json>(
      guessPath,
      data: {'puzzle_id': puzzle.id, 'character_id': id},
    );
    return WordleGuessResult.fromJson(dataObject(response.data), guess);
  }

  /// Offline puzzles search the bundled cast; server puzzles fall back to it.
  /// The server may ignore `search`, so hits are filtered here too.
  Future<List<WordleSuggestion>> search(
    String query, {
    required bool offline,
  }) async {
    List<WordleSuggestion> local() =>
        CharacterWordleMockDeck.search(query).take(searchLimit).toList();
    if (offline) return local();
    try {
      final hits = await _characters.fetchCharacters(search: query);
      return hits
          .where((c) => c.matches(query))
          .map(
            (c) => WordleSuggestion(
              id: '${c.id}',
              apiId: c.id,
              name: c.name,
              series: c.anime,
              imageUrl: c.imageUrl,
            ),
          )
          .take(searchLimit)
          .toList();
    } catch (_) {
      return local();
    }
  }
}

final characterWordleRepositoryProvider = Provider<CharacterWordleRepository>((
  ref,
) {
  return CharacterWordleRepository(
    ref.watch(dioClientProvider),
    ref.watch(redFlagRepositoryProvider),
  );
});
