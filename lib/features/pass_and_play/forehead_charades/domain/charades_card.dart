import 'package:flutter/foundation.dart';

import '../../../../core/network/json.dart';

/// One thing to act out: an anime or a character.
@immutable
class CharadesCard {
  const CharadesCard({
    required this.id,
    required this.type,
    required this.label,
    this.subtitle,
    this.imageUrl,
    this.japanese,
  });

  factory CharadesCard.fromJson(Json json) => CharadesCard(
    id: jsonInt(json['id']),
    type: '${json['type'] ?? ''}',
    label: json['label'] as String,
    subtitle: json['subtitle'] as String?,
    imageUrl: (json['image_url'] ?? json['imageUrl']) as String?,
    japanese: (json['label_japanese'] ?? json['title_japanese']) as String?,
  );

  final int id;
  final String type;
  final String label;
  final String? subtitle;
  final String? imageUrl;

  /// Native Japanese title, when the API sends one.
  final String? japanese;
}
