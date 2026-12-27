import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/json.dart';
import '../domain/charades_card.dart';
import '../domain/charades_deck_option.dart';
import '../domain/charades_reward.dart';
import 'charades_fallback_cards.dart';

/// The cards for one round. [offline] means the bundled deck was used.
@immutable
class CharadesCardLoad {
  const CharadesCardLoad(this.cards, {this.offline = false});

  final List<CharadesCard> cards;
  final bool offline;
}

class CharadesRepository {
  const CharadesRepository(this._dio);

  final Dio _dio;

  static const String decksPath = '/api/v1/pass-and-play/decks';
  static const String deckPath = '/api/v1/pass-and-play/forehead-charades/deck';
  static const String completePath = '/api/v1/pass-and-play/complete';

  /// The server's maximum.
  static const int count = 40;

  /// Cap on the whole request, so a weak signal does not hold up the party.
  static const Duration patience = Duration(seconds: 6);

  /// Throws on failure, so the picker can offer a retry.
  Future<List<CharadesDeckOption>> fetchDecks() async {
    final response = await _dio.get<Object?>(decksPath).timeout(patience);
    final rows = ((response.data as Map)['forehead_charades'] as Map)['decks'];
    return [
      for (final row in (rows as List).cast<Json>())
        CharadesDeckOption.fromJson(row),
    ];
  }

  /// Never throws: any failure or an empty deck falls back to the bundled one.
  Future<CharadesCardLoad> load(String category) async {
    try {
      final response = await _dio
          .get<Object?>(
            deckPath,
            queryParameters: {'category': category, 'count': count},
          )
          .timeout(patience);
      final rows = (response.data as Map)['cards'] as List;
      final cards = [
        for (final row in rows.cast<Json>()) CharadesCard.fromJson(row),
      ];
      if (cards.isNotEmpty) return CharadesCardLoad(cards);
    } catch (error) {
      debugPrint('Charades cards unavailable: $error');
    }
    return const CharadesCardLoad(charadesFallbackCards, offline: true);
  }

  /// Grants casual XP and coins and logs the history row. Replaying a key
  /// does not award twice. Returns null when offline or rejected.
  Future<CharadesReward?> complete({
    required String idempotencyKey,
    required int playersCount,
    required int durationSeconds,
    required Map<String, dynamic> summary,
  }) async {
    try {
      final response = await _dio.post<Object?>(
        completePath,
        data: {
          'game_type': 'forehead_charades',
          'idempotency_key': idempotencyKey,
          'players_count': playersCount,
          // One timed round per call; this is not the number of cards.
          'rounds_played': 1,
          'duration_seconds': durationSeconds,
          'summary': summary,
        },
      );
      return CharadesReward.fromJson(response.data as Json);
    } catch (error) {
      debugPrint('Charades completion failed: $error');
      return null;
    }
  }
}

final charadesRepositoryProvider = Provider<CharadesRepository>(
  (ref) => CharadesRepository(ref.watch(dioClientProvider)),
);
