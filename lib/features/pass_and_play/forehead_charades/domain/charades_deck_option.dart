import 'package:flutter/foundation.dart';

import '../../../../core/network/json.dart';

/// One pickable category, as listed by the server.
@immutable
class CharadesDeckOption {
  const CharadesDeckOption({
    required this.slug,
    required this.name,
    this.description = '',
    this.cardCount = 0,
  });

  factory CharadesDeckOption.fromJson(Json json) => CharadesDeckOption(
    slug: json['slug'] as String,
    name: json['name'] as String,
    description: '${json['description'] ?? ''}',
    cardCount: jsonInt(json['card_count']),
  );

  /// The default, and the only choice while the list cannot be fetched.
  static const CharadesDeckOption mixed = CharadesDeckOption(
    slug: 'mixed_all',
    name: 'Mixed Bag',
    description: 'A bit of everything.',
  );

  final String slug;
  final String name;
  final String description;
  final int cardCount;
}
