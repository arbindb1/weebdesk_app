import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// Broadcast seasons in calendar order (winter starts in January).
enum AnimeSeason {
  winter('Winter'),
  spring('Spring'),
  summer('Summer'),
  fall('Fall');

  const AnimeSeason(this.label);

  final String label;
}

/// One anime that can be dropped on the timeline.
@immutable
class ChronoAnime {
  const ChronoAnime({
    required this.id,
    required this.title,
    required this.year,
    required this.season,
    this.imageUrl,
  });

  /// Null when the payload cannot be placed (no id, title, year, or season).
  static ChronoAnime? tryParse(Json json) {
    final id = json['id'];
    final title = '${json['title'] ?? ''}'.trim();
    final year = int.tryParse('${json['year'] ?? ''}');
    final name = '${json['season'] ?? ''}'.toLowerCase();
    final season = AnimeSeason.values.where((s) => s.name == name).firstOrNull;
    if (id == null || title.isEmpty || year == null || season == null) {
      return null;
    }
    final image = json['image_url'];
    return ChronoAnime(
      id: '$id',
      title: title,
      year: year,
      season: season,
      imageUrl: image is String && image.isNotEmpty ? image : null,
    );
  }

  final String id;
  final String title;
  final int year;
  final AnimeSeason season;
  final String? imageUrl;

  /// e.g. "Spring 2009".
  String get released => '${season.label} $year';

  /// Negative when this aired earlier; zero for the same season.
  int compareRelease(ChronoAnime other) => year != other.year
      ? year.compareTo(other.year)
      : season.index.compareTo(other.season.index);
}
