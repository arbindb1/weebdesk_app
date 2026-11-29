import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../../community/domain/tier_list_post.dart';
import '../domain/tier_entry.dart';
import '../domain/tier_item.dart';

/// The builder's anime pool, plus publishing and owner edits.
class TierListRepository {
  TierListRepository(this._dio);

  static const String _lists = '/api/v1/tier-lists';

  final Dio _dio;

  /// Anime seen so far. Tier list responses carry only `anime_id`, and there
  /// is no anime lookup endpoint, so titles and art come from here.
  final Map<int, TierItem> _catalog = {};

  TierItem resolve(int animeId) =>
      _catalog[animeId] ?? TierItem(id: animeId, title: 'Anime #$animeId');

  /// A random set from the public (guest) arena bracket endpoint, which lists
  /// anime with ids, titles and images.
  Future<List<TierItem>> fetchPool() async {
    final response = await _dio.get<Json>(
      '/api/v1/arcade/arena/bracket',
      queryParameters: {'size': 16},
    );
    final pool = <int, TierItem>{};
    for (final pair in dataObject(response.data)['pairs'] as List) {
      for (final side in ['left', 'right']) {
        final anime = (pair as Map)[side] as Json;
        final id = jsonInt(anime['id']);
        pool[id] = TierItem(
          id: id,
          title: anime['title'] as String,
          imageUrl: anime['image_url'] as String?,
        );
      }
    }
    _catalog.addAll(pool);
    return pool.values.toList();
  }

  Future<TierListPost> create({
    required String title,
    String? description,
    required List<TierEntry> items,
  }) async {
    final response = await _dio.post<Json>(
      _lists,
      data: _body(title, description, items),
    );
    return TierListPost.fromJson(dataObject(response.data));
  }

  Future<TierListPost> update(
    int id, {
    required String title,
    String? description,
    required List<TierEntry> items,
  }) async {
    final response = await _dio.put<Json>(
      '$_lists/$id',
      data: _body(title, description, items),
    );
    return TierListPost.fromJson(dataObject(response.data));
  }

  Future<void> delete(int id) => _dio.delete<void>('$_lists/$id');

  Json _body(String title, String? description, List<TierEntry> items) => {
    'title': title,
    'description': description,
    'items': [for (final item in items) item.toJson()],
  };
}

final tierListRepositoryProvider = Provider<TierListRepository>((ref) {
  return TierListRepository(ref.watch(dioClientProvider));
});
