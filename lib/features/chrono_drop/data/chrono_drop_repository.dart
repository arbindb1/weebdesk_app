import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/chrono_anime.dart';
import 'chrono_drop_mock_deck.dart';

@immutable
class ChronoBatch {
  const ChronoBatch({required this.items, this.isOffline = false});

  final List<ChronoAnime> items;

  /// True when served from [ChronoDropMockDeck].
  final bool isOffline;
}

/// ChronoDrop API with a local fallback, so the mode always plays.
/// `X-Guest-UUID` is attached by [dioClientProvider].
class ChronoDropRepository {
  ChronoDropRepository(this._dio, this._mock);

  static const String path = '/api/v1/arcade/chrono-drop';

  final Dio _dio;
  final ChronoDropMockDeck _mock;

  Future<ChronoBatch> fetchBatch() async {
    try {
      final response = await _dio.get<Json>(path);
      final items = dataList(
        response.data,
      ).map(ChronoAnime.tryParse).nonNulls.toList();
      // A run needs an anchor and at least one card to drop.
      if ({for (final i in items) i.id}.length >= 2) {
        return ChronoBatch(items: items);
      }
    } catch (_) {
      // Network, HTTP, or shape error: fall through to the local deck.
    }
    return ChronoBatch(items: _mock.draw(), isOffline: true);
  }
}

final chronoDropMockDeckProvider = Provider<ChronoDropMockDeck>(
  (ref) => ChronoDropMockDeck(),
);

final chronoDropRepositoryProvider = Provider<ChronoDropRepository>((ref) {
  return ChronoDropRepository(
    ref.watch(dioClientProvider),
    ref.watch(chronoDropMockDeckProvider),
  );
});
