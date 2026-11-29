import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/blind_rank_item.dart';
import '../domain/blind_rank_round.dart';
import 'blind_rank_mock_deck.dart';

@immutable
class BlindRankDeck {
  const BlindRankDeck({required this.items, this.isOffline = false});

  final List<BlindRankItem> items;

  /// True when served from [BlindRankMockDeck].
  final bool isOffline;
}

/// Blind Rank API with a local fallback, so the mode always plays.
/// `X-Guest-UUID` is attached by [dioClientProvider].
class BlindRankRepository {
  BlindRankRepository(this._dio, this._mock);

  static const String path = '/api/v1/arcade/blind-rank';

  final Dio _dio;
  final BlindRankMockDeck _mock;

  Future<BlindRankDeck> fetchDeck(BlindRankKind kind) async {
    try {
      final response = await _dio.get<Json>(
        path,
        queryParameters: {
          'type': kind.apiValue,
          'count': BlindRankRound.slotCount,
        },
      );
      final items = dataList(
        response.data,
      ).map(BlindRankItem.fromJson).toList();
      final unique = {for (final i in items) i.id}.length == items.length;
      if (unique && items.length >= BlindRankRound.slotCount) {
        return BlindRankDeck(items: items);
      }
    } catch (_) {
      // Network, HTTP, or shape error: fall through to the local deck.
    }
    return BlindRankDeck(items: _mock.draw(kind), isOffline: true);
  }
}

final blindRankMockDeckProvider = Provider<BlindRankMockDeck>(
  (ref) => BlindRankMockDeck(),
);

final blindRankRepositoryProvider = Provider<BlindRankRepository>((ref) {
  return BlindRankRepository(
    ref.watch(dioClientProvider),
    ref.watch(blindRankMockDeckProvider),
  );
});
