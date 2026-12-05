import 'dart:math';

import '../domain/poster_puzzle.dart';

typedef _Entry = ({
  String title,
  List<String> aliases,
  String image,
  int year,
  String genre,
});

const String _cdn = 'https://cdn.myanimelist.net/images/anime';

/// Order is part of the stored puzzle id: append, never reorder.
const List<_Entry> _pool = [
  (
    title: 'Fullmetal Alchemist: Brotherhood',
    aliases: ['Fullmetal Alchemist', 'Hagane no Renkinjutsushi'],
    image: '$_cdn/1208/94745l.jpg',
    year: 2009,
    genre: 'Adventure',
  ),
  (
    title: 'Attack on Titan',
    aliases: ['Shingeki no Kyojin'],
    image: '$_cdn/10/47347l.jpg',
    year: 2013,
    genre: 'Action',
  ),
  (
    title: 'Death Note',
    aliases: [],
    image: '$_cdn/1079/138100l.jpg',
    year: 2006,
    genre: 'Suspense',
  ),
  (
    title: 'Cowboy Bebop',
    aliases: [],
    image: '$_cdn/4/19644l.jpg',
    year: 1998,
    genre: 'Sci-Fi',
  ),
  (
    title: 'Steins;Gate',
    aliases: [],
    image: '$_cdn/1935/127974l.jpg',
    year: 2011,
    genre: 'Sci-Fi',
  ),
  (
    title: 'One Punch Man',
    aliases: [],
    image: '$_cdn/12/76049l.jpg',
    year: 2015,
    genre: 'Comedy',
  ),
  (
    title: 'Demon Slayer',
    aliases: ['Kimetsu no Yaiba'],
    image: '$_cdn/1286/99889l.jpg',
    year: 2019,
    genre: 'Supernatural',
  ),
  (
    title: 'Spy x Family',
    aliases: [],
    image: '$_cdn/1441/122795l.jpg',
    year: 2022,
    genre: 'Comedy',
  ),
  (
    title: 'Jujutsu Kaisen',
    aliases: [],
    image: '$_cdn/1171/109222l.jpg',
    year: 2020,
    genre: 'Supernatural',
  ),
  (
    title: 'Frieren',
    aliases: ['Sousou no Frieren', "Frieren: Beyond Journey's End"],
    image: '$_cdn/1015/138006l.jpg',
    year: 2023,
    genre: 'Fantasy',
  ),
  (
    title: 'Naruto',
    aliases: [],
    image: '$_cdn/1141/142503l.jpg',
    year: 2002,
    genre: 'Action',
  ),
  (
    title: 'Haikyu!!',
    aliases: ['Haikyuu!!'],
    image: '$_cdn/7/76014l.jpg',
    year: 2014,
    genre: 'Sports',
  ),
  (
    title: 'One Piece',
    aliases: [],
    image: '$_cdn/1244/138851l.jpg',
    year: 1999,
    genre: 'Adventure',
  ),
  (
    title: 'Vinland Saga',
    aliases: [],
    image: '$_cdn/1500/103005l.jpg',
    year: 2019,
    genre: 'Drama',
  ),
  (
    title: 'Chainsaw Man',
    aliases: [],
    image: '$_cdn/1806/126216l.jpg',
    year: 2022,
    genre: 'Action',
  ),
  (
    title: 'Hunter x Hunter',
    aliases: ['Hunter x Hunter (2011)'],
    image: '$_cdn/1337/99013l.jpg',
    year: 2011,
    genre: 'Adventure',
  ),
  (
    title: 'My Hero Academia',
    aliases: ['Boku no Hero Academia'],
    image: '$_cdn/10/78745l.jpg',
    year: 2016,
    genre: 'Action',
  ),
  (
    title: 'Your Name',
    aliases: ['Kimi no Na wa.'],
    image: '$_cdn/5/87048l.jpg',
    year: 2016,
    genre: 'Drama',
  ),
  (
    title: 'Neon Genesis Evangelion',
    aliases: ['Shinseiki Evangelion'],
    image: '$_cdn/1314/108941l.jpg',
    year: 1995,
    genre: 'Sci-Fi',
  ),
  (
    title: 'Spirited Away',
    aliases: ['Sen to Chihiro no Kamikakushi'],
    image: '$_cdn/6/79597l.jpg',
    year: 2001,
    genre: 'Supernatural',
  ),
];

/// On-device puzzles: the offline daily and every endless round.
abstract final class PosterSnipeMockDeck {
  static const int choiceCount = 4;

  static final List<String> titles = List.unmodifiable([
    for (final e in _pool) e.title,
  ]);

  /// Same date, same puzzle.
  static PosterPuzzle puzzleFor(String dateKey) {
    final seed = int.tryParse(dateKey.replaceAll('-', '')) ?? 0;
    return _puzzle(seed % _pool.length);
  }

  /// The bundled puzzle behind [puzzleId], or null for server ids.
  static PosterPuzzle? byId(String puzzleId) {
    final index = _indexOf(puzzleId);
    return index == null ? null : _puzzle(index);
  }

  /// A random poster whose id is not in [exclude].
  static PosterPuzzle random(Random random, {Set<String> exclude = const {}}) {
    final open = [
      for (var i = 0; i < _pool.length; i++)
        if (!exclude.contains('$kLocalPosterPrefix$i')) i,
    ];
    return _puzzle(open[random.nextInt(open.length)], random);
  }

  /// [puzzle] again, judged on-device with freshly shuffled choices.
  static PosterPuzzle replay(
    PosterPuzzle puzzle,
    String answerTitle,
    Random random,
  ) {
    final index = _indexOf(puzzle.id);
    if (index != null) return _puzzle(index, random);
    return PosterPuzzle(
      id: puzzle.id,
      number: puzzle.number,
      imageUrl: puzzle.imageUrl,
      title: answerTitle,
      choices: _choices(answerTitle, random),
    );
  }

  static String titleOf(String puzzleId) => byId(puzzleId)?.title ?? '';

  /// True when [guess] names [title] or one of its other known names.
  static bool matches(String title, String guess) {
    final wanted = _normalize(guess);
    if (wanted.isEmpty) return false;
    if (wanted == _normalize(title)) return true;
    return _pool.any(
      (e) => e.title == title && e.aliases.any((a) => _normalize(a) == wanted),
    );
  }

  static List<String> search(String query) {
    final q = _normalize(query);
    if (q.isEmpty) return const [];
    return titles.where((t) => _normalize(t).contains(q)).toList();
  }

  static int? _indexOf(String puzzleId) {
    if (!puzzleId.startsWith(kLocalPosterPrefix)) return null;
    final index = int.tryParse(puzzleId.substring(kLocalPosterPrefix.length));
    if (index == null || index < 0 || index >= _pool.length) return null;
    return index;
  }

  /// Without [random] the choice order is fixed per poster, so a resumed
  /// round looks the same.
  static PosterPuzzle _puzzle(int index, [Random? random]) {
    final e = _pool[index];
    return PosterPuzzle(
      id: '$kLocalPosterPrefix$index',
      imageUrl: e.image,
      title: e.title,
      year: e.year,
      genre: e.genre,
      choices: _choices(e.title, random ?? Random(index)),
    );
  }

  /// [answer] plus distractors that are not another name for it.
  static List<String> _choices(String answer, Random random) {
    final target = _normalize(answer);
    bool isAnswer(_Entry e) => [
      e.title,
      ...e.aliases,
    ].map(_normalize).any((n) => n.contains(target) || target.contains(n));
    final others = [
      for (final e in _pool)
        if (!isAnswer(e)) e.title,
    ]..shuffle(random);
    return List.unmodifiable(
      [answer, ...others.take(choiceCount - 1)]..shuffle(random),
    );
  }

  static String _normalize(String s) =>
      s.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
}
