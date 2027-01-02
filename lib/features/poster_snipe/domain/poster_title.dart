import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';
import '../../../core/ui/dual_anime_title.dart';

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
  const PosterTitle(
    this.title, [
    this.aliases = const [],
    this.japanese,
    this.english,
  ]);

  /// Null when the entry has no usable title.
  static PosterTitle? fromJson(Json json) {
    final title = json['title'];
    if (title is! String || title.trim().isEmpty) return null;
    final aliases = json['aliases'];
    String? text(Object? v) =>
        v is String && v.trim().isNotEmpty ? v.trim() : null;
    return PosterTitle(title, [
      for (final name in [
        json['title_english'],
        json['title_japanese'],
        if (aliases is List) ...aliases,
      ])
        if (name is String && name.trim().isNotEmpty) name,
    ], text(json['title_japanese']), text(json['title_english']));
  }

  final String title;
  final List<String> aliases;

  /// Native Japanese title, when the API sent one.
  final String? japanese;
  final String? english;

  /// English name without season/movie clutter, for display.
  String get displayTitle => basePosterDisplay(english ?? title);

  /// Japanese line under [displayTitle]; null when empty or identical.
  String? get subTitle => secondaryAnimeTitle(
    displayTitle,
    japanese ?? (english != null ? title : null),
  );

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
        kept.japanese ?? entry.japanese,
        kept.english ?? entry.english,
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
  return dedupePosterTitles([...leading, ...inner]).take(limit).toList();
}

/// Season / part / movie / OVA markers that make an entry a spin-off of its
/// base anime ("Spy x Family Season 2", "Spy x Family Movie: Code: White").
final RegExp _clutter = RegExp(
  r'\s*[:\-–]?\s*\b(season\s*\d+|\d+(st|nd|rd|th)\s+season|final\s+season|'
  r'part\s+\d+|cour\s+\d+|the\s+movie|movie|ova|ona|specials?)\b.*$',
  caseSensitive: false,
);

/// [title] cut at its first season/movie marker; unchanged if nothing is left.
String basePosterDisplay(String title) {
  final cut = title.replaceFirst(_clutter, '').trim();
  final clean = cut.replaceAll(RegExp(r'[:\-–\s]+$'), '');
  return clean.isEmpty ? title : clean;
}

/// The English display name of a submitted [guess] (guesses are sent under
/// the catalog's default title); the guess itself when it is not listed.
String englishPosterName(List<PosterTitle> catalog, String guess) {
  final wanted = normalizePosterTitle(guess);
  if (wanted.isEmpty) return guess;
  for (final entry in catalog) {
    if (entry.keys.contains(wanted)) return entry.displayTitle;
  }
  return guess;
}

/// One entry per base anime, keeping the first one's place but preferring
/// the shortest (base) title among its seasons, movies and OVAs.
List<PosterTitle> dedupePosterTitles(List<PosterTitle> titles) {
  final byBase = <String, int>{};
  final out = <PosterTitle>[];
  for (final entry in titles) {
    final key = normalizePosterTitle(basePosterDisplay(entry.english ?? entry.title));
    final at = byBase[key];
    if (at == null) {
      byBase[key] = out.length;
      out.add(entry);
    } else if (entry.title.length < out[at].title.length) {
      out[at] = entry;
    }
  }
  return out;
}
