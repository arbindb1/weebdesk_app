import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// One anime in the bracket.
@immutable
class ArenaContender {
  const ArenaContender({required this.id, required this.title, this.imageUrl});

  factory ArenaContender.fromJson(Json json) => ArenaContender(
    id: jsonInt(json['id']),
    title: json['title'] as String,
    imageUrl: json['image_url'] as String?,
  );

  final int id;
  final String title;
  final String? imageUrl;
}
