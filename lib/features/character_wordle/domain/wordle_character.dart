import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

enum WordleRole {
  protagonist('Protagonist'),
  deuteragonist('Deuteragonist'),
  supporting('Supporting'),
  antagonist('Antagonist');

  const WordleRole(this.label);

  final String label;

  /// Protagonist and deuteragonist are both leads, so they count as close.
  bool get isLead => this == protagonist || this == deuteragonist;

  static WordleRole parse(Object? raw) {
    final v = '${raw ?? ''}'.trim().toLowerCase();
    return switch (v) {
      'protagonist' || 'main' || 'lead' => protagonist,
      'deuteragonist' || 'co-lead' => deuteragonist,
      'antagonist' || 'villain' => antagonist,
      _ => supporting,
    };
  }
}

/// Favorites tier, D (1) to S (5). Higher means more loved.
abstract final class FavoritesTier {
  static const int min = 1;
  static const int max = 5;
  static const List<String> _letters = ['D', 'C', 'B', 'A', 'S'];

  static String label(int tier) => _letters[tier.clamp(min, max) - 1];

  /// From a raw MAL favorites count.
  static int fromCount(int favorites) => favorites >= 100000
      ? 5
      : favorites >= 50000
      ? 4
      : favorites >= 20000
      ? 3
      : favorites >= 5000
      ? 2
      : 1;

  /// Accepts a tier number, a letter, or falls back to a favorites count.
  static int parse(Object? tier, Object? favorites) {
    if (tier is num) return tier.toInt().clamp(min, max);
    if (tier is String) {
      final i = _letters.indexOf(tier.trim().toUpperCase());
      if (i >= 0) return i + 1;
      final n = int.tryParse(tier);
      if (n != null) return n.clamp(min, max);
    }
    return fromCount(favorites is num ? favorites.toInt() : 0);
  }
}

/// A character with the four attributes the game compares.
@immutable
class WordleCharacter {
  const WordleCharacter({
    required this.id,
    required this.name,
    required this.series,
    required this.year,
    required this.role,
    required this.favoritesTier,
    this.franchise,
    this.apiId,
    this.imageUrl,
  });

  factory WordleCharacter.fromJson(Json json) => WordleCharacter(
    id: '${json['id']}',
    apiId: json['id'] is num ? (json['id'] as num).toInt() : null,
    name: '${json['name'] ?? ''}',
    series: '${json['series'] ?? json['anime'] ?? ''}',
    franchise: json['franchise'] as String?,
    year: jsonInt(json['year']),
    role: WordleRole.parse(json['role']),
    favoritesTier: FavoritesTier.parse(
      json['favorites_tier'],
      json['favorites'],
    ),
    imageUrl: json['image_url'] as String?,
  );

  final String id;

  /// Server id; null for bundled characters.
  final int? apiId;
  final String name;
  final String series;

  /// Shared by sequels and spin-offs (e.g. Naruto / Naruto Shippuden).
  final String? franchise;
  final int year;
  final WordleRole role;
  final int favoritesTier;
  final String? imageUrl;

  String get franchiseKey => franchise ?? series;

  WordleSuggestion get suggestion => WordleSuggestion(
    id: id,
    apiId: apiId,
    name: name,
    series: series,
    imageUrl: imageUrl,
  );
}

/// One search hit. Carries no attributes; the guess reveals them.
@immutable
class WordleSuggestion {
  const WordleSuggestion({
    required this.id,
    required this.name,
    this.apiId,
    this.series,
    this.imageUrl,
  });

  final String id;
  final int? apiId;
  final String name;
  final String? series;
  final String? imageUrl;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return name.toLowerCase().contains(q) ||
        (series?.toLowerCase().contains(q) ?? false);
  }
}
