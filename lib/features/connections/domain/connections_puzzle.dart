import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

const int kGroupSize = 4;
const int kGroupCount = 4;
const int kConnectionsMistakes = 4;

/// Ids of bundled puzzles start with this; they are judged on-device.
const String kLocalConnectionsPrefix = 'local-';

/// Difficulty, easiest to hardest.
enum ConnectionsTier {
  yellow('Yellow', 'Y'),
  green('Green', 'G'),
  blue('Blue', 'B'),
  purple('Purple', 'P');

  const ConnectionsTier(this.label, this.letter);

  final String label;

  /// Shape-free cue on the share card so color is never the only signal.
  final String letter;

  static ConnectionsTier parse(Object? raw) {
    if (raw is num) {
      return values[raw.toInt().clamp(0, values.length - 1)];
    }
    final v = '${raw ?? ''}'.trim().toLowerCase();
    return values.firstWhere(
      (t) => t.name == v,
      orElse: () => switch (int.tryParse(v)) {
        final n? => values[n.clamp(0, values.length - 1)],
        null => ConnectionsTier.yellow,
      },
    );
  }
}

@immutable
class ConnectionsTile {
  const ConnectionsTile({required this.id, required this.title, Object? apiId})
    : apiId = apiId ?? id;

  /// Accepts `{id, title}` or a bare title string.
  factory ConnectionsTile.fromJson(Object? raw, int index) {
    if (raw is String) return ConnectionsTile(id: raw, title: raw);
    if (raw is! Map) throw FormatException('Bad tile: $raw');
    final id = raw['id'] ?? index;
    final title = raw['title'] ?? raw['name'];
    if (title is! String || title.isEmpty) {
      throw FormatException('Tile without title: $raw');
    }
    return ConnectionsTile(id: '$id', title: title, apiId: id);
  }

  final String id;
  final String title;

  /// Sent back to the server as-is (int or string).
  final Object apiId;
}

@immutable
class ConnectionsGroup {
  const ConnectionsGroup({
    required this.category,
    required this.tier,
    required this.tileIds,
  });

  factory ConnectionsGroup.fromJson(Json json) {
    final raw = json['tile_ids'] ?? json['tiles'];
    final ids = raw is List
        ? [for (final t in raw) t is Map ? '${t['id']}' : '$t']
        : const <String>[];
    if (ids.length != kGroupSize) {
      throw FormatException('Group needs $kGroupSize tiles: $json');
    }
    return ConnectionsGroup(
      category: '${json['category'] ?? json['label'] ?? ''}',
      tier: ConnectionsTier.parse(json['tier'] ?? json['difficulty']),
      tileIds: List.unmodifiable(ids),
    );
  }

  final String category;
  final ConnectionsTier tier;
  final List<String> tileIds;

  bool matches(Set<String> ids) =>
      ids.length == kGroupSize && tileIds.every(ids.contains);

  /// How many of [ids] belong here.
  int overlap(Iterable<String> ids) => ids.where(tileIds.contains).length;
}

/// Today's 16 tiles. Groups are only known for bundled puzzles.
@immutable
class ConnectionsPuzzle {
  const ConnectionsPuzzle({
    required this.id,
    required this.tiles,
    this.number = 0,
    this.maxMistakes = kConnectionsMistakes,
    this.groups,
  });

  factory ConnectionsPuzzle.fromJson(Json json) {
    final id = json['id'] ?? json['puzzle_id'];
    final raw = json['tiles'];
    if (id == null || raw is! List) {
      throw const FormatException('Puzzle needs id and tiles');
    }
    final tiles = [
      for (final (i, t) in raw.indexed) ConnectionsTile.fromJson(t, i),
    ];
    if (tiles.length != kGroupSize * kGroupCount ||
        tiles.map((t) => t.id).toSet().length != tiles.length) {
      throw const FormatException('Puzzle needs 16 distinct tiles');
    }
    final max = jsonInt(json['max_mistakes']);
    return ConnectionsPuzzle(
      id: '$id',
      number: jsonInt(json['number']),
      tiles: List.unmodifiable(tiles),
      maxMistakes: max > 0 ? max : kConnectionsMistakes,
    );
  }

  final String id;

  /// Public puzzle number; 0 when unknown.
  final int number;
  final List<ConnectionsTile> tiles;
  final int maxMistakes;

  /// Set only for bundled puzzles.
  final List<ConnectionsGroup>? groups;

  bool get isOffline => id.startsWith(kLocalConnectionsPrefix);

  ConnectionsTile tile(String id) => tiles.firstWhere((t) => t.id == id);
}

/// Server or on-device verdict for one guess of four.
@immutable
class ConnectionsGuessResult {
  const ConnectionsGuessResult({
    required this.correct,
    this.oneAway = false,
    this.group,
    this.solution,
  });

  /// `{correct, one_away, group?, solution?}`
  factory ConnectionsGuessResult.fromJson(Json json) {
    final group = json['group'];
    final solution = json['solution'];
    final correct = json['correct'] == true;
    if (correct && group is! Map) {
      throw const FormatException('Correct guess without its group');
    }
    return ConnectionsGuessResult(
      correct: correct,
      oneAway: !correct && json['one_away'] == true,
      group: group is Map ? ConnectionsGroup.fromJson(group.cast()) : null,
      solution: solution is List
          ? List.unmodifiable([
              for (final g in solution.whereType<Map>())
                ConnectionsGroup.fromJson(g.cast()),
            ])
          : null,
    );
  }

  final bool correct;

  /// Three of the four belong to one group.
  final bool oneAway;

  /// The solved group, when [correct].
  final ConnectionsGroup? group;

  /// Every group; sent once the round is over.
  final List<ConnectionsGroup>? solution;
}
