import 'dart:math';

import '../domain/connections_puzzle.dart';

/// A bundled group: category and its four titles.
typedef MockGroup = (String category, List<String> titles);

/// Bundled puzzles for offline play. Each is four groups, yellow to purple.
abstract final class ConnectionsMockDeck {
  static const List<List<MockGroup>> puzzles = [
    [
      (
        'Studio Ghibli films',
        [
          'Spirited Away',
          'My Neighbor Totoro',
          'Princess Mononoke',
          "Howl's Moving Castle",
        ],
      ),
      (
        'Sports anime',
        ['Haikyu!!', "Kuroko's Basketball", 'Blue Lock', 'Slam Dunk'],
      ),
      (
        'Made by MAPPA',
        ['Jujutsu Kaisen', 'Chainsaw Man', "Hell's Paradise", 'Dorohedoro'],
      ),
      (
        'A number in the title',
        ['Mob Psycho 100', '86', 'Zom 100', 'One Punch Man'],
      ),
    ],
    [
      (
        'Isekai',
        [
          'Re:Zero',
          'Overlord',
          'That Time I Got Reincarnated as a Slime',
          'KonoSuba',
        ],
      ),
      (
        'Giant robots',
        [
          'Neon Genesis Evangelion',
          'Code Geass',
          'Gurren Lagann',
          'Mobile Suit Gundam',
        ],
      ),
      (
        'Food anime',
        [
          'Food Wars!',
          'Delicious in Dungeon',
          'Sweetness & Lightning',
          'Restaurant to Another World',
        ],
      ),
      (
        'Kyoto Animation',
        ['Violet Evergarden', 'K-On!', 'Clannad', 'A Silent Voice'],
      ),
    ],
    [
      (
        'Weekly Shonen Jump',
        ['One Piece', 'Naruto', 'Bleach', 'My Hero Academia'],
      ),
      (
        'Psychological thrillers',
        ['Death Note', 'Monster', 'Paranoia Agent', 'The Promised Neverland'],
      ),
      (
        'Set in space',
        ['Cowboy Bebop', 'Space Dandy', 'Planetes', 'Space Brothers'],
      ),
      (
        'Time travel',
        [
          'Steins;Gate',
          'Erased',
          'Tokyo Revengers',
          'The Girl Who Leapt Through Time',
        ],
      ),
    ],
    [
      (
        'Magical girls',
        ['Sailor Moon', 'Cardcaptor Sakura', 'Madoka Magica', 'Pretty Cure'],
      ),
      (
        'Rom-coms',
        [
          'Kaguya-sama: Love Is War',
          'Toradora!',
          'Horimiya',
          'My Dress-Up Darling',
        ],
      ),
      (
        'Music anime',
        ['Your Lie in April', 'Bocchi the Rock!', 'Nana', 'Given'],
      ),
      (
        'An animal in the title',
        ['Wolf Children', 'Spice and Wolf', 'The Cat Returns', 'Penguindrum'],
      ),
    ],
  ];

  /// Builds bundled puzzle [index] with tiles shuffled by [seed].
  static ConnectionsPuzzle puzzleAt(int index, {int seed = 0, String? id}) {
    final p = puzzles[index % puzzles.length];
    final groups = <ConnectionsGroup>[];
    final tiles = <ConnectionsTile>[];
    for (final (g, (category, titles)) in p.indexed) {
      final ids = [for (var i = 0; i < titles.length; i++) 'g$g-t$i'];
      groups.add(
        ConnectionsGroup(
          category: category,
          tier: ConnectionsTier.values[g],
          tileIds: List.unmodifiable(ids),
        ),
      );
      for (final (i, title) in titles.indexed) {
        tiles.add(ConnectionsTile(id: ids[i], title: title));
      }
    }
    // Re-deal (deterministically) while any row is a whole group.
    final random = Random(seed);
    bool rowIsGroup() => [
      for (var r = 0; r < kGroupCount; r++)
        tiles.skip(r * kGroupSize).take(kGroupSize).map((t) => t.id).toSet(),
    ].any((row) => groups.any((g) => g.matches(row)));
    do {
      tiles.shuffle(random);
    } while (rowIsGroup());
    return ConnectionsPuzzle(
      id: id ?? '${kLocalConnectionsPrefix}p$index',
      tiles: List.unmodifiable(tiles),
      groups: List.unmodifiable(groups),
    );
  }

  /// Days since 2026-01-01 for a `yyyy-MM-dd` key; date-only, so DST-safe.
  static int _dayIndex(String dateKey) {
    final p = dateKey.split('-').map(int.tryParse).toList();
    if (p.length != 3 || p.contains(null)) return 0;
    return DateTime.utc(
      p[0]!,
      p[1]!,
      p[2]!,
    ).difference(DateTime.utc(2026)).inDays;
  }

  static ConnectionsPuzzle puzzleFor(String dateKey) {
    final day = _dayIndex(dateKey);
    final puzzle = puzzleAt(
      day % puzzles.length,
      seed: day,
      id: '$kLocalConnectionsPrefix$dateKey',
    );
    return ConnectionsPuzzle(
      id: puzzle.id,
      number: day > 0 ? day + 1 : 0,
      tiles: puzzle.tiles,
      groups: puzzle.groups,
    );
  }

  /// Judges a bundled puzzle. The solution rides along; the caller only
  /// reveals it once the round is over.
  static ConnectionsGuessResult judge(
    ConnectionsPuzzle puzzle,
    Set<String> ids,
  ) {
    final groups = puzzle.groups!;
    for (final g in groups) {
      if (g.matches(ids)) {
        return ConnectionsGuessResult(
          correct: true,
          group: g,
          solution: groups,
        );
      }
    }
    return ConnectionsGuessResult(
      correct: false,
      oneAway: groups.any((g) => g.overlap(ids) == kGroupSize - 1),
      solution: groups,
    );
  }
}
