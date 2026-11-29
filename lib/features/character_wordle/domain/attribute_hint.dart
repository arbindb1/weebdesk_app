import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';
import 'wordle_character.dart';

enum WordleAttribute {
  series('Series', 'SERIES'),
  year('Year', 'YEAR'),
  role('Role', 'ROLE'),
  favoritesTier('Favorites Tier', 'FAV TIER');

  const WordleAttribute(this.label, this.shortLabel);

  final String label;
  final String shortLabel;

  /// Attributes that show ↑/↓ when not exact.
  bool get isDirectional => this == year || this == favoritesTier;

  static WordleAttribute? tryParse(Object? raw) {
    final v = '${raw ?? ''}'.replaceAll(RegExp('[_ -]'), '').toLowerCase();
    return switch (v) {
      'series' || 'anime' => series,
      'year' => year,
      'role' => role,
      'favoritestier' || 'favorites' || 'tier' => favoritesTier,
      _ => null,
    };
  }
}

/// Green exact, yellow close, gray miss.
enum HintMatch {
  exact,
  close,
  miss;

  static HintMatch parse(Object? raw) => switch ('$raw'.toLowerCase()) {
    'exact' || 'correct' || 'green' => exact,
    'close' || 'partial' || 'yellow' => close,
    _ => miss,
  };

  String get emoji => switch (this) {
    exact => '🟩',
    close => '🟨',
    miss => '⬜',
  };
}

/// Where the mystery value sits relative to the guess.
enum HintDirection {
  up,
  down;

  static HintDirection? tryParse(Object? raw) =>
      switch ('${raw ?? ''}'.toLowerCase()) {
        'up' || 'higher' || '↑' => up,
        'down' || 'lower' || '↓' => down,
        _ => null,
      };
}

/// One revealed tile.
@immutable
class AttributeHint {
  const AttributeHint({
    required this.attribute,
    required this.match,
    required this.value,
    this.direction,
  });

  factory AttributeHint.fromJson(Json json, {WordleAttribute? attribute}) {
    final attr = attribute ?? WordleAttribute.tryParse(json['attribute']);
    if (attr == null) throw FormatException('Unknown hint: $json');
    final match = HintMatch.parse(json['match'] ?? json['result']);
    return AttributeHint(
      attribute: attr,
      match: match,
      value: _value(attr, json['value']),
      direction: match == HintMatch.exact || !attr.isDirectional
          ? null
          : HintDirection.tryParse(json['direction']),
    );
  }

  final WordleAttribute attribute;
  final HintMatch match;

  /// What the guessed character has, as shown on the tile.
  final String value;
  final HintDirection? direction;

  String get semanticLabel {
    final m = switch (match) {
      HintMatch.exact => 'exact',
      HintMatch.close => 'close',
      HintMatch.miss => 'miss',
    };
    final d = switch (direction) {
      HintDirection.up => ', mystery is higher',
      HintDirection.down => ', mystery is lower',
      null => '',
    };
    return '${attribute.label} $value, $m$d';
  }

  static String _value(WordleAttribute attr, Object? raw) {
    if (attr == WordleAttribute.favoritesTier && raw != null) {
      return 'Tier ${FavoritesTier.label(FavoritesTier.parse(raw, null))}';
    }
    if (attr == WordleAttribute.role) return WordleRole.parse(raw).label;
    return '${raw ?? '?'}';
  }
}

/// Compares a guess against the mystery character (offline puzzles, and the
/// reference for what the server sends).
abstract final class WordleJudge {
  /// Years within this many of the answer are close.
  static const int closeYears = 3;

  static List<AttributeHint> compare(
    WordleCharacter guess,
    WordleCharacter answer,
  ) => [
    AttributeHint(
      attribute: WordleAttribute.series,
      value: guess.series,
      match: guess.series == answer.series
          ? HintMatch.exact
          : guess.franchiseKey == answer.franchiseKey
          ? HintMatch.close
          : HintMatch.miss,
    ),
    AttributeHint(
      attribute: WordleAttribute.year,
      value: '${guess.year}',
      match: guess.year == answer.year
          ? HintMatch.exact
          : (guess.year - answer.year).abs() <= closeYears
          ? HintMatch.close
          : HintMatch.miss,
      direction: _direction(guess.year, answer.year),
    ),
    AttributeHint(
      attribute: WordleAttribute.role,
      value: guess.role.label,
      match: guess.role == answer.role
          ? HintMatch.exact
          : guess.role.isLead && answer.role.isLead
          ? HintMatch.close
          : HintMatch.miss,
    ),
    AttributeHint(
      attribute: WordleAttribute.favoritesTier,
      value: 'Tier ${FavoritesTier.label(guess.favoritesTier)}',
      match: guess.favoritesTier == answer.favoritesTier
          ? HintMatch.exact
          : (guess.favoritesTier - answer.favoritesTier).abs() == 1
          ? HintMatch.close
          : HintMatch.miss,
      direction: _direction(guess.favoritesTier, answer.favoritesTier),
    ),
  ];

  static HintDirection? _direction(int guess, int answer) => answer == guess
      ? null
      : (answer > guess ? HintDirection.up : HintDirection.down);
}
