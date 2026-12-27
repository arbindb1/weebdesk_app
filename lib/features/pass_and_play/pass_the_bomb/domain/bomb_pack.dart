import 'package:flutter/foundation.dart';

import '../../../../core/network/json.dart';

/// A prompt pack and how long its fuses run.
@immutable
class BombPack {
  const BombPack({
    required this.slug,
    required this.name,
    this.description = '',
    this.minFuseSeconds = 12,
    this.maxFuseSeconds = 28,
  });

  factory BombPack.fromJson(Json json) => BombPack(
    slug: json['slug'] as String,
    name: json['name'] as String,
    description: '${json['description'] ?? ''}',
    minFuseSeconds: jsonInt(json['min_fuse_seconds']),
    maxFuseSeconds: jsonInt(json['max_fuse_seconds']),
  );

  /// Mirrors the server's packs, for offline play.
  static const List<BombPack> defaults = [
    BombPack(
      slug: 'classic',
      name: 'Classic',
      description: 'Friendly prompts, longer fuse.',
    ),
    BombPack(
      slug: 'hardcore',
      name: 'Hardcore',
      description: 'Tougher prompts, shorter fuse.',
      minFuseSeconds: 8,
      maxFuseSeconds: 18,
    ),
    BombPack(
      slug: 'genre_chaos',
      name: 'Genre Chaos',
      description: 'Genres, studios and deep cuts.',
      minFuseSeconds: 10,
      maxFuseSeconds: 22,
    ),
  ];

  static BombPack fallback(String slug) =>
      defaults.firstWhere((p) => p.slug == slug, orElse: () => defaults.first);

  final String slug;
  final String name;
  final String description;
  final int minFuseSeconds;
  final int maxFuseSeconds;
}
