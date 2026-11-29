import 'package:flutter/foundation.dart';

/// An anime that can be placed in a cell.
@immutable
class GridAnime {
  const GridAnime({required this.id, required this.title, this.imageUrl});

  /// Null when the payload has no id or title.
  static GridAnime? tryParse(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final title = '${json['title'] ?? ''}'.trim();
    if (id == null || title.isEmpty) return null;
    final image = json['image_url'];
    return GridAnime(
      id: '$id',
      title: title,
      imageUrl: image is String && image.isNotEmpty ? image : null,
    );
  }

  final String id;
  final String title;

  /// Null for bundled offline anime; a title card is drawn instead.
  final String? imageUrl;

  /// Numeric ids go to the API as numbers.
  Object get apiId => int.tryParse(id) ?? id;

  GridAnime withImage(String? url) =>
      url == null ? this : GridAnime(id: id, title: title, imageUrl: url);
}
