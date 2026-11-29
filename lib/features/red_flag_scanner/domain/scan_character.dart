import 'package:flutter/foundation.dart';

@immutable
class ScanCharacter {
  const ScanCharacter({
    required this.id,
    required this.name,
    this.imageUrl,
    this.anime,
  });

  factory ScanCharacter.fromJson(Map<String, dynamic> json) => ScanCharacter(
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
