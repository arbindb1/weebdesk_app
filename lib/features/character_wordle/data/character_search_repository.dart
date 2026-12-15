import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';

@immutable
class SearchCharacter {
  const SearchCharacter({
    required this.id,
    required this.name,
    this.imageUrl,
    this.anime,
  });

  factory SearchCharacter.fromJson(Map<String, dynamic> json) =>
      SearchCharacter(
        id: json['id'] as int,
        name: json['name'] as String,
        imageUrl: json['image_url'] as String?,
        anime: json['anime'] as String?,
      );

  final int id;
  final String name;
  final String? imageUrl;
  final String? anime;

  /// Case-insensitive match on name or anime title.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return name.toLowerCase().contains(q) ||
        (anime?.toLowerCase().contains(q) ?? false);
  }
}

/// Character search API. `X-Guest-UUID` is attached by [dioClientProvider].
class CharacterSearchRepository {
  CharacterSearchRepository(this._dio);

  static const String charactersPath = '/api/v1/arcade/red-flag/characters';

  final Dio _dio;

  /// The server currently ignores `search` and returns a random handful, so
  /// callers must also filter what they get back.
  Future<List<SearchCharacter>> fetchCharacters({String search = ''}) async {
    final response = await _dio.get<Json>(
      charactersPath,
      queryParameters: {if (search.isNotEmpty) 'search': search},
    );
    return dataList(response.data).map(SearchCharacter.fromJson).toList();
  }
}

final characterSearchRepositoryProvider = Provider<CharacterSearchRepository>((
  ref,
) {
  return CharacterSearchRepository(ref.watch(dioClientProvider));
});
