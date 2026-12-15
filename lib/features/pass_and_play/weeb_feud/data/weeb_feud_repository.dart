import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/json.dart';
import '../../../../core/storage/seen_questions_store.dart';
import '../domain/weeb_feud_question.dart';
import '../domain/weeb_feud_settings.dart';
import 'weeb_feud_fallback_questions.dart';

/// The surveys for one match. [offline] means the bundled deck was used.
@immutable
class WeebFeudLoad {
  const WeebFeudLoad(this.questions, {this.offline = false});

  final List<WeebFeudQuestion> questions;
  final bool offline;
}

class WeebFeudRepository {
  const WeebFeudRepository(this._dio, [this._seen = const SeenQuestionsStore()]);

  final Dio _dio;
  final SeenQuestionsStore _seen;

  static const String path = '/api/v1/pass-and-play/weeb-feud/questions';

  /// Cap on the whole request, so a weak signal does not hold up the party.
  static const Duration patience = Duration(seconds: 6);

  /// Never throws: any failure or an empty deck falls back to the bundled one.
  Future<WeebFeudLoad> load(
    FeudCategory category,
    FeudDifficulty difficulty,
    int count,
  ) async {
    try {
      final questions = await _seen.fetchUnseen<WeebFeudQuestion>(
        SeenQuestionsStore.weebFeud,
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
            for (final row in dataList(response.data))
              WeebFeudQuestion.fromJson(row),
          ].where((q) => q.answers.isNotEmpty).take(count).toList();
        },
      );
      if (questions.isNotEmpty) return WeebFeudLoad(questions);
    } catch (error) {
      debugPrint('Weeb Feud questions unavailable: $error');
    }
    return WeebFeudLoad(
      weebFeudFallbackDeck(category, difficulty, count, Random()),
      offline: true,
    );
  }
}

final weebFeudRepositoryProvider = Provider<WeebFeudRepository>(
  (ref) => WeebFeudRepository(
    ref.watch(dioClientProvider),
    ref.watch(seenQuestionsStoreProvider),
  ),
);
