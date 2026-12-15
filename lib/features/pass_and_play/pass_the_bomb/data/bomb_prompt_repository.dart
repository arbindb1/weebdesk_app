import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/json.dart';
import '../../../../core/storage/seen_questions_store.dart';
import '../domain/bomb_prompt.dart';
import '../domain/bomb_settings.dart';
import 'bomb_fallback_prompts.dart';

/// The prompts for one game. [offline] means the bundled deck was used.
@immutable
class BombPromptLoad {
  const BombPromptLoad(this.prompts, {this.offline = false});

  final List<BombPrompt> prompts;
  final bool offline;
}

class BombPromptRepository {
  const BombPromptRepository(this._dio, [this._seen = const SeenQuestionsStore()]);

  final Dio _dio;
  final SeenQuestionsStore _seen;

  static const String path = '/api/v1/pass-and-play/bomb/prompts';
  static const int count = 40;

  /// Cap on the whole request, so a weak signal does not hold up the party.
  static const Duration patience = Duration(seconds: 6);

  /// Never throws: any failure or an empty deck falls back to the bundled one.
  Future<BombPromptLoad> load(
    BombCategory category,
    BombDifficulty difficulty,
  ) async {
    try {
      final prompts = await _seen.fetchUnseen<BombPrompt>(
        SeenQuestionsStore.bomb,
        (exclude) async {
          final response = await _dio
              .get<Object?>(
                path,
                queryParameters: {
                  'category': category.value,
                  'difficulty': difficulty.value,
                  'count': count,
                  'exclude_ids': ?exclude,
                },
              )
              .timeout(patience);
          // Envelope is {data: [...], meta: {...}}; the game only needs `data`.
          return [
            for (final row in dataList(response.data)) BombPrompt.fromJson(row),
          ];
        },
      );
      if (prompts.isNotEmpty) return BombPromptLoad(prompts);
    } catch (error) {
      debugPrint('Bomb prompts unavailable: $error');
    }
    return BombPromptLoad(
      bombFallbackDeck(category, difficulty),
      offline: true,
    );
  }
}

final bombPromptRepositoryProvider = Provider<BombPromptRepository>(
  (ref) => BombPromptRepository(
    ref.watch(dioClientProvider),
    ref.watch(seenQuestionsStoreProvider),
  ),
);
