import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

enum BlindRankKind {
  anime(label: 'Anime', apiValue: 'anime'),
  characters(label: 'Characters', apiValue: 'character');

  const BlindRankKind({required this.label, required this.apiValue});

  final String label;

  /// `type` query value for `GET /api/v1/arcade/blind-rank`.
  final String apiValue;
}

/// One anime or character dealt in a Blind Rank round.
@immutable
class BlindRankItem {
  const BlindRankItem({
    required this.id,
    required this.title,
    this.subtitle,
    this.imageUrl,
  });

  /// Accepts anime (`title`) and character (`name` + `anime_title`) payloads.
  factory BlindRankItem.fromJson(Json json) => BlindRankItem(
    id: '${json['id']}',
    title: '${json['title'] ?? json['name'] ?? ''}',
    subtitle: (json['subtitle'] ?? json['anime_title']) as String?,
    imageUrl: json['image_url'] as String?,
  );

  final String id;
  final String title;

  /// Series name for characters, or a short tag for anime.
  final String? subtitle;
  final String? imageUrl;
}
