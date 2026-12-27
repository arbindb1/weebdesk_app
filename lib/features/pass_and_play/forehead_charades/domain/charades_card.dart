import 'package:flutter/foundation.dart';

import '../../../../core/network/json.dart';

/// One thing to act out: a show, character, move, trope or studio.
@immutable
class CharadesCard {
  const CharadesCard({
    required this.id,
    required this.label,
    this.subtitle,
    this.hint,
    this.categoryTag,
    this.imageUrl,
  });

  factory CharadesCard.fromJson(Json json) => CharadesCard(
    id: '${json['id']}',
    label: json['label'] as String,
    subtitle: json['subtitle'] as String?,
    hint: json['hint'] as String?,
    categoryTag: json['category_tag'] as String?,
    imageUrl: json['image_url'] as String?,
  );

  /// Prefixed server id, e.g. `a-12` or `s-rasengan`.
  final String id;
  final String label;
  final String? subtitle;

  /// Extra clue for the friends acting it out.
  final String? hint;
  final String? categoryTag;
  final String? imageUrl;
}
