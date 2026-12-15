import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/json.dart';
import '../../../../core/storage/seen_questions_store.dart';
import '../domain/charades_card.dart';
import '../domain/charades_settings.dart';
import 'charades_fallback_cards.dart';

/// The cards for one round. [offline] means the bundled deck was used.
@immutable
class CharadesCardLoad {
  const CharadesCardLoad(this.cards, {this.offline = false});

  final List<CharadesCard> cards;
  final bool offline;
}

class CharadesRepository {
  const CharadesRepository(this._dio, [this._seen = const SeenQuestionsStore()]);

  final Dio _dio;
  final SeenQuestionsStore _seen;

  static const String path = '/api/v1/pass-and-play/charades/cards';
  static const int count = 40;

  /// Cap on the whole request, so a weak signal does not hold up the party.
  static const Duration patience = Duration(seconds: 6);

  /// Never throws: any failure or an empty deck falls back to the bundled one.
  Future<CharadesCardLoad> load(
    CharadesCategory category,
    CharadesDifficulty difficulty,
  ) async {
    try {
      final cards = await _seen.fetchUnseen<CharadesCard>(
        SeenQuestionsStore.charades,
        (exclude) async {
          final response = await _dio
              .get<Object?>(
                path,
                queryParameters: {
                  'deck': category.value,
                  'difficulty': difficulty.value,
                  'count': count,
                  'exclude_ids': ?exclude,
                },
              )
              .timeout(patience);
          // Envelope is {data: [...], meta: {...}}; the game only needs `data`.
          return [
            for (final row in dataList(response.data))
              CharadesCard.fromJson(row),
          ];
        },
      );
      if (cards.isNotEmpty) return CharadesCardLoad(cards);
    } catch (error) {
      debugPrint('Charades cards unavailable: $error');
    }
    return const CharadesCardLoad(charadesFallbackCards, offline: true);
  }
}

final charadesRepositoryProvider = Provider<CharadesRepository>(
  (ref) => CharadesRepository(
    ref.watch(dioClientProvider),
    ref.watch(seenQuestionsStoreProvider),
  ),
);
