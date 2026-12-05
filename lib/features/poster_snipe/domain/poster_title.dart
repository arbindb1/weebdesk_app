import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// Typed characters needed before titles are suggested.
const int kPosterSearchMinChars = 2;

/// Most suggestion chips shown at once.
const int kPosterChipLimit = 5;

/// Case and punctuation do not matter when comparing titles.
String normalizePosterTitle(String s) =>
    s.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

/// A searchable anime: the name submitted as a guess, plus its other names.
@immutable
class PosterTitle {
  const PosterTitle(this.title, [this.aliases = const []]);

  /// Null when the entry has no usable title.
  static PosterTitle? fromJson(Json json) {
    final title = json['title'];
    if (title is! String || title.trim().isEmpty) return null;
    final aliases = json['aliases'];
    return PosterTitle(title, [
      for (final name in [
        json['title_english'],
        json['title_japanese'],
        if (aliases is List) ...aliases,
      ])
        if (name is String && name.trim().isNotEmpty) name,
    ]);
  }

  final String title;
  final List<String> aliases;

  Iterable<String> get names => [title, ...aliases];

  /// [names] ready to compare. Names without latin characters drop out.
  Set<String> get keys => {
    for (final name in names)
      if (normalizePosterTitle(name).isNotEmpty) normalizePosterTitle(name),
  };
}

/// [primary] followed by what only [extra] knows. Entries sharing a name are
/// one anime: the [primary] title wins and gains the other names.
List<PosterTitle> mergePosterTitles(
  List<PosterTitle> primary,
  List<PosterTitle> extra,
) {
  final merged = [...primary];
  for (final entry in extra) {
    final keys = entry.keys;
    final at = merged.indexWhere((m) => m.keys.any(keys.contains));
    if (at < 0) {
      merged.add(entry);
    } else {
      final kept = merged[at];
      merged[at] = PosterTitle(
        kept.title,
        {...kept.aliases, ...entry.names}.difference({kept.title}).toList(),
      );
    }
  }
  return List.unmodifiable(merged);
}

/// Entries whose title or alias contains [query], names starting with it first.
/// Anime already named in [guessed] are left out.
List<PosterTitle> matchPosterTitles(
  List<PosterTitle> catalog,
  String query, {
  Iterable<String> guessed = const [],
  int limit = kPosterChipLimit,
}) {
  final wanted = normalizePosterTitle(query);
  if (query.trim().length < kPosterSearchMinChars || wanted.isEmpty) {
    return const [];
  }
  final used = {for (final g in guessed) normalizePosterTitle(g)};
  final leading = <PosterTitle>[];
  final inner = <PosterTitle>[];
  for (final entry in catalog) {
    final keys = entry.keys;
    if (keys.any(used.contains)) continue;
    if (keys.any((k) => k.startsWith(wanted))) {
      leading.add(entry);
    } else if (keys.any((k) => k.contains(wanted))) {
      inner.add(entry);
    }
  }
  return [...leading, ...inner].take(limit).toList();
}
