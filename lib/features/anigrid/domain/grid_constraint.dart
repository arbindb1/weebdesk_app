import 'package:flutter/foundation.dart';

/// One row or column rule, e.g. "MAPPA" or "2010s".
@immutable
class GridConstraint {
  const GridConstraint({required this.id, required this.label});

  /// Accepts a bare string or `{id, label}` (`name`/`title` also work).
  factory GridConstraint.fromJson(Object? json) {
    if (json is String && json.trim().isNotEmpty) {
      return GridConstraint(id: json, label: json.trim());
    }
    if (json is Map) {
      final label = '${json['label'] ?? json['name'] ?? json['title'] ?? ''}'
          .trim();
      if (label.isNotEmpty) {
        return GridConstraint(id: '${json['id'] ?? label}', label: label);
      }
    }
    throw const FormatException('Grid constraint needs a label');
  }

  final String id;
  final String label;
}
