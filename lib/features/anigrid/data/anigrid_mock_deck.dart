import '../domain/anigrid_puzzle.dart';
import '../domain/grid_anime.dart';
import '../domain/grid_constraint.dart';

/// A bundled anime with the tags constraints match against. [popularity]
/// drives offline rarity: popular picks are common, so they score less.
class _MockAnime {
  const _MockAnime(this.slug, this.title, this.popularity, this.tags);

  final String slug;
  final String title;
  final int popularity;
  final Set<String> tags;

  GridAnime get anime => GridAnime(id: '$kLocalGridPrefix$slug', title: title);
}

/// Offline grids, judged on-device. Every grid has a full solution with nine
/// different anime (see the domain test).
abstract final class AniGridMockDeck {
  static const List<List<List<GridConstraint>>> grids = [
    [
      [
        GridConstraint(id: 'studio:mappa', label: 'MAPPA'),
        GridConstraint(id: 'studio:madhouse', label: 'Madhouse'),
        GridConstraint(id: 'studio:bones', label: 'Bones'),
      ],
      [
        GridConstraint(id: 'genre:action', label: 'Action'),
        GridConstraint(id: 'genre:comedy', label: 'Comedy'),
        GridConstraint(id: 'era:2010s', label: '2010s'),
      ],
    ],
    [
      [
        GridConstraint(id: 'source:manga', label: 'Manga'),
        GridConstraint(id: 'source:ln', label: 'Light Novel'),
        GridConstraint(id: 'source:original', label: 'Original'),
      ],
      [
        GridConstraint(id: 'era:2000s', label: '2000s'),
        GridConstraint(id: 'era:2010s', label: '2010s'),
        GridConstraint(id: 'era:2020s', label: '2020s'),
      ],
    ],
    [
      [
        GridConstraint(id: 'genre:romance', label: 'Romance'),
        GridConstraint(id: 'genre:scifi', label: 'Sci-Fi'),
        GridConstraint(id: 'genre:fantasy', label: 'Fantasy'),
      ],
      [
        GridConstraint(id: 'era:2010s', label: '2010s'),
        GridConstraint(id: 'era:2020s', label: '2020s'),
        GridConstraint(id: 'source:manga', label: 'Manga'),
      ],
    ],
  ];

  static const List<_MockAnime> _all = [
    _MockAnime('jjk', 'Jujutsu Kaisen', 95, {
      'studio:mappa',
      'genre:action',
      'era:2020s',
      'source:manga',
    }),
    _MockAnime('csm', 'Chainsaw Man', 85, {
      'studio:mappa',
      'genre:action',
      'era:2020s',
      'source:manga',
    }),
    _MockAnime('dorohedoro', 'Dorohedoro', 25, {
      'studio:mappa',
      'genre:action',
      'genre:comedy',
      'era:2020s',
      'source:manga',
    }),
    _MockAnime('zls', 'Zombie Land Saga', 20, {
      'studio:mappa',
      'genre:comedy',
      'era:2010s',
      'source:original',
    }),
    _MockAnime('kakegurui', 'Kakegurui', 35, {
      'studio:mappa',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('opm', 'One Punch Man', 90, {
      'studio:madhouse',
      'genre:action',
      'genre:comedy',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('hxh', 'Hunter x Hunter (2011)', 80, {
      'studio:madhouse',
      'genre:action',
      'genre:fantasy',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('ngnl', 'No Game No Life', 45, {
      'studio:madhouse',
      'genre:comedy',
      'genre:fantasy',
      'era:2010s',
      'source:ln',
    }),
    _MockAnime('overlord', 'Overlord', 50, {
      'studio:madhouse',
      'genre:action',
      'genre:fantasy',
      'era:2010s',
      'source:ln',
    }),
    _MockAnime('deathnote', 'Death Note', 95, {
      'studio:madhouse',
      'era:2000s',
      'source:manga',
    }),
    _MockAnime('frieren', "Frieren: Beyond Journey's End", 75, {
      'studio:madhouse',
      'genre:fantasy',
      'era:2020s',
      'source:manga',
    }),
    _MockAnime('mob', 'Mob Psycho 100', 70, {
      'studio:bones',
      'genre:action',
      'genre:comedy',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('mha', 'My Hero Academia', 90, {
      'studio:bones',
      'genre:action',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('fmab', 'Fullmetal Alchemist: Brotherhood', 95, {
      'studio:bones',
      'genre:action',
      'genre:fantasy',
      'era:2000s',
      'source:manga',
    }),
    _MockAnime('bebop', 'Cowboy Bebop', 70, {
      'genre:action',
      'genre:scifi',
      'era:1990s',
      'source:original',
    }),
    _MockAnime('geass', 'Code Geass', 80, {
      'genre:action',
      'genre:scifi',
      'era:2000s',
      'source:original',
    }),
    _MockAnime('gintama', 'Gintama', 55, {
      'genre:action',
      'genre:comedy',
      'genre:scifi',
      'era:2000s',
      'source:manga',
    }),
    _MockAnime('kny', 'Demon Slayer', 95, {
      'genre:action',
      'genre:fantasy',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('steinsgate', 'Steins;Gate', 85, {
      'genre:scifi',
      'era:2010s',
      'source:visual-novel',
    }),
    _MockAnime('rezero', 'Re:Zero', 70, {
      'genre:fantasy',
      'era:2010s',
      'source:ln',
    }),
    _MockAnime('konosuba', 'KonoSuba', 65, {
      'genre:comedy',
      'genre:fantasy',
      'era:2010s',
      'source:ln',
    }),
    _MockAnime('mushoku', 'Mushoku Tensei', 55, {
      'genre:fantasy',
      'era:2020s',
      'source:ln',
    }),
    _MockAnime('abyss', 'Made in Abyss', 50, {
      'genre:fantasy',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('toradora', 'Toradora!', 70, {
      'genre:romance',
      'genre:comedy',
      'era:2000s',
      'source:ln',
    }),
    _MockAnime('kaguya', 'Kaguya-sama: Love Is War', 75, {
      'genre:romance',
      'genre:comedy',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('ylia', 'Your Lie in April', 70, {
      'genre:romance',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('horimiya', 'Horimiya', 50, {
      'genre:romance',
      'era:2020s',
      'source:manga',
    }),
    _MockAnime('sao', 'Sword Art Online', 80, {
      'genre:action',
      'genre:fantasy',
      'genre:scifi',
      'era:2010s',
      'source:ln',
    }),
    _MockAnime('lycoris', 'Lycoris Recoil', 35, {
      'genre:action',
      'era:2020s',
      'source:original',
    }),
    _MockAnime('psychopass', 'Psycho-Pass', 55, {
      'genre:action',
      'genre:scifi',
      'era:2010s',
      'source:original',
    }),
    _MockAnime('haikyu', 'Haikyu!!', 75, {
      'genre:sports',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('drstone', 'Dr. Stone', 55, {
      'genre:scifi',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('edgerunners', 'Cyberpunk: Edgerunners', 60, {
      'genre:action',
      'genre:scifi',
      'era:2020s',
      'source:game',
    }),
    _MockAnime('spyfamily', 'Spy x Family', 80, {
      'genre:action',
      'genre:comedy',
      'era:2020s',
      'source:manga',
    }),
    _MockAnime('aot', 'Attack on Titan', 95, {
      'genre:action',
      'era:2010s',
      'source:manga',
    }),
    _MockAnime('bocchi', 'Bocchi the Rock!', 55, {
      'genre:comedy',
      'era:2020s',
      'source:manga',
    }),
    // Second answers for cells that would otherwise be a forced 100%.
    _MockAnime('ouran', 'Ouran High School Host Club', 40, {
      'studio:bones',
      'genre:comedy',
      'genre:romance',
      'era:2000s',
      'source:manga',
    }),
    _MockAnime('haruhi', 'The Melancholy of Haruhi Suzumiya', 45, {
      'genre:comedy',
      'genre:scifi',
      'era:2000s',
      'source:ln',
    }),
    _MockAnime('spicewolf', 'Spice and Wolf (2024)', 30, {
      'genre:fantasy',
      'genre:romance',
      'era:2020s',
      'source:ln',
    }),
    _MockAnime('gurrenlagann', 'Gurren Lagann', 60, {
      'genre:action',
      'genre:scifi',
      'era:2000s',
      'source:original',
    }),
    _MockAnime('oddtaxi', 'Odd Taxi', 25, {'era:2020s', 'source:original'}),
    _MockAnime('pluto', 'Pluto', 30, {
      'genre:scifi',
      'era:2020s',
      'source:manga',
    }),
  ];

  /// Same date, same grid.
  static AniGridPuzzle puzzleFor(String dateKey) {
    final seed = int.tryParse(dateKey.replaceAll('-', '')) ?? 0;
    return puzzleAt(seed % grids.length);
  }

  static AniGridPuzzle puzzleAt(int index) => AniGridPuzzle(
    id: '$kLocalGridPrefix$index',
    rows: grids[index][0],
    columns: grids[index][1],
  );

  static List<_MockAnime> _matches(AniGridPuzzle puzzle, int row, int col) {
    final r = puzzle.rows[row].id;
    final c = puzzle.columns[col].id;
    return [
      for (final a in _all)
        if (a.tags.contains(r) && a.tags.contains(c)) a,
    ];
  }

  /// Every valid anime for a cell.
  static List<GridAnime> answersFor(AniGridPuzzle puzzle, int row, int col) => [
    for (final a in _matches(puzzle, row, col)) a.anime,
  ];

  /// Rarity is the anime's share of the cell's total popularity.
  static GridGuessResult judge(
    AniGridPuzzle puzzle,
    int row,
    int col,
    String animeId,
  ) {
    final matches = _matches(puzzle, row, col);
    final hit = matches.where((a) => a.anime.id == animeId).firstOrNull;
    if (hit == null) return const GridGuessResult(correct: false);
    final total = matches.fold<int>(0, (sum, a) => sum + a.popularity);
    final share = 100 * hit.popularity / total;
    return GridGuessResult(
      correct: true,
      rarityPercent: (share * 10).round() / 10,
    );
  }

  static List<GridAnime> search(String query) {
    final q = _normalize(query);
    if (q.isEmpty) return const [];
    return [
      for (final a in _all)
        if (_normalize(a.title).contains(q)) a.anime,
    ];
  }

  static String _normalize(String s) =>
      s.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
}
