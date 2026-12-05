import 'dart:math';

import '../domain/poster_puzzle.dart';

typedef _Entry = ({
  String title,
  List<String> aliases,
  String image,
  int year,
  String genre,
  String vibe,
  String studio,
  String plot,
  String giveaway,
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
    vibe: 'Everything you gain must be paid for in equal measure.',
    studio: 'Bones · 64 episodes',
    plot: 'Two brothers search for a stone that can restore their bodies.',
    giveaway: 'F. A: B. — an armored boy and his metal-armed brother.',
  ),
  (
    title: 'Attack on Titan',
    aliases: ['Shingeki no Kyojin'],
    image: '$_cdn/10/47347l.jpg',
    year: 2013,
    genre: 'Action',
    vibe: 'The cage felt safe until something looked over the top.',
    studio: 'Wit Studio · 25 episodes (Season 1)',
    plot: 'Humanity hides behind walls from man-eating giants.',
    giveaway: 'A. o. T. — Eren swears to wipe out every last Titan.',
  ),
  (
    title: 'Death Note',
    aliases: [],
    image: '$_cdn/1079/138100l.jpg',
    year: 2006,
    genre: 'Suspense',
    vibe: 'A bored god drops something, and a bright student picks it up.',
    studio: 'Madhouse · 37 episodes',
    plot: 'Writing a name in a notebook kills. A detective closes in.',
    giveaway: 'D. N. — Light Yagami, L, and an apple-loving Shinigami.',
  ),
  (
    title: 'Cowboy Bebop',
    aliases: [],
    image: '$_cdn/4/19644l.jpg',
    year: 1998,
    genre: 'Sci-Fi',
    vibe: 'Jazz, cigarettes, and a past that refuses to stay buried.',
    studio: 'Sunrise · 26 episodes',
    plot: 'Broke bounty hunters drift the solar system on an old ship.',
    giveaway: 'C. B. — Spike Spiegel. See you, space...',
  ),
  (
    title: 'Steins;Gate',
    aliases: [],
    image: '$_cdn/1935/127974l.jpg',
    year: 2011,
    genre: 'Sci-Fi',
    vibe: 'A message arrives before it was ever sent.',
    studio: 'White Fox · 24 episodes',
    plot: 'A self-styled mad scientist turns a microwave into a time machine.',
    giveaway: 'S;G — Okabe Rintaro. El Psy Kongroo.',
  ),
  (
    title: 'One Punch Man',
    aliases: [],
    image: '$_cdn/12/76049l.jpg',
    year: 2015,
    genre: 'Comedy',
    vibe: 'Being unbeatable turns out to be terribly boring.',
    studio: 'Madhouse · 12 episodes (Season 1)',
    plot: 'A hero for fun ends every fight instantly and craves a challenge.',
    giveaway: 'O. P. M. — Saitama, the bald hero in a yellow suit.',
  ),
  (
    title: 'Demon Slayer',
    aliases: ['Kimetsu no Yaiba'],
    image: '$_cdn/1286/99889l.jpg',
    year: 2019,
    genre: 'Supernatural',
    vibe: 'A box on his back holds the last of his family.',
    studio: 'ufotable · 26 episodes (Season 1)',
    plot: 'A boy joins a sword corps to turn his sister human again.',
    giveaway: 'D. S. — Tanjiro, Nezuko, and Water Breathing.',
  ),
  (
    title: 'Spy x Family',
    aliases: [],
    image: '$_cdn/1441/122795l.jpg',
    year: 2022,
    genre: 'Comedy',
    vibe: 'Everyone at the dinner table is keeping a secret.',
    studio: 'Wit Studio & CloverWorks · 12 episodes (Part 1)',
    plot: 'A spy builds a fake family with an assassin and a telepath.',
    giveaway: 'S. x F. — Loid, Yor, and peanut-loving Anya.',
  ),
  (
    title: 'Jujutsu Kaisen',
    aliases: [],
    image: '$_cdn/1171/109222l.jpg',
    year: 2020,
    genre: 'Supernatural',
    vibe: 'One bad snack, and now someone else lives inside him.',
    studio: 'MAPPA · 24 episodes (Season 1)',
    plot: 'A student swallows a cursed finger and joins a school of sorcerers.',
    giveaway: 'J. K. — Yuji Itadori, Gojo, and Sukuna.',
  ),
  (
    title: 'Frieren',
    aliases: ['Sousou no Frieren', "Frieren: Beyond Journey's End"],
    image: '$_cdn/1015/138006l.jpg',
    year: 2023,
    genre: 'Fantasy',
    vibe: 'The adventure is over. The grief arrives decades later.',
    studio: 'Madhouse · 28 episodes (Season 1)',
    plot: 'An elf mage retraces an old journey to understand human lives.',
    giveaway: 'F. — a white-haired elf who outlived Himmel the hero.',
  ),
  (
    title: 'Naruto',
    aliases: [],
    image: '$_cdn/1141/142503l.jpg',
    year: 2002,
    genre: 'Action',
    vibe: 'The loudest kid in town is the one nobody wants to see.',
    studio: 'Pierrot · 220 episodes',
    plot: 'A shunned young ninja with a sealed fox dreams of leading.',
    giveaway: 'N. — orange jumpsuit, ramen, future Hokage.',
  ),
  (
    title: 'Haikyu!!',
    aliases: ['Haikyuu!!'],
    image: '$_cdn/7/76014l.jpg',
    year: 2014,
    genre: 'Sports',
    vibe: 'Too short to fly, so he jumps anyway.',
    studio: 'Production I.G · 25 episodes (Season 1)',
    plot: 'A small spiker and a genius setter revive a fallen school team.',
    giveaway: 'H!! — Hinata, Kageyama, and Karasuno volleyball.',
  ),
  (
    title: 'One Piece',
    aliases: [],
    image: '$_cdn/1244/138851l.jpg',
    year: 1999,
    genre: 'Adventure',
    vibe: 'A promise, a straw hat, and a very long way to sail.',
    studio: 'Toei Animation · 1000+ episodes',
    plot: 'A rubber-bodied pirate gathers a crew to find a legendary treasure.',
    giveaway: 'O. P. — Monkey D. Luffy, future King of the Pirates.',
  ),
  (
    title: 'Vinland Saga',
    aliases: [],
    image: '$_cdn/1500/103005l.jpg',
    year: 2019,
    genre: 'Drama',
    vibe: 'Revenge keeps him alive and leaves him nothing else.',
    studio: 'Wit Studio · 24 episodes (Season 1)',
    plot: "A boy serves his father's killer while waiting for a fair duel.",
    giveaway: 'V. S. — Thorfinn, Askeladd, and Viking daggers.',
  ),
  (
    title: 'Chainsaw Man',
    aliases: [],
    image: '$_cdn/1806/126216l.jpg',
    year: 2022,
    genre: 'Action',
    vibe: 'His dream is modest: bread with jam, and maybe a hug.',
    studio: 'MAPPA · 12 episodes',
    plot: 'A debt-ridden devil hunter merges with his pet devil.',
    giveaway: 'C. M. — Denji, Pochita, and a ripcord in the chest.',
  ),
  (
    title: 'Hunter x Hunter',
    aliases: ['Hunter x Hunter (2011)'],
    image: '$_cdn/1337/99013l.jpg',
    year: 2011,
    genre: 'Adventure',
    vibe: 'He went looking for the father who chose the job over him.',
    studio: 'Madhouse · 148 episodes',
    plot: 'A boy takes a deadly license exam and befriends a young assassin.',
    giveaway: 'H. x H. — Gon, Killua, and Nen.',
  ),
  (
    title: 'My Hero Academia',
    aliases: ['Boku no Hero Academia'],
    image: '$_cdn/10/78745l.jpg',
    year: 2016,
    genre: 'Action',
    vibe: 'Born ordinary in a world where almost nobody is.',
    studio: 'Bones · 13 episodes (Season 1)',
    plot: 'A powerless boy inherits the strength of the greatest hero.',
    giveaway: 'M. H. A. — Deku, All Might, and U.A. High.',
  ),
  (
    title: 'Your Name',
    aliases: ['Kimi no Na wa.'],
    image: '$_cdn/5/87048l.jpg',
    year: 2016,
    genre: 'Drama',
    vibe: 'You wake up inside a life that is not yours.',
    studio: 'CoMix Wave Films · Movie',
    plot:
        'A city boy and a country girl keep swapping bodies as a comet nears.',
    giveaway: 'Y. N. — Taki, Mitsuha, and a red braided cord.',
  ),
  (
    title: 'Neon Genesis Evangelion',
    aliases: ['Shinseiki Evangelion'],
    image: '$_cdn/1314/108941l.jpg',
    year: 1995,
    genre: 'Sci-Fi',
    vibe: "He mustn't run away, though every part of him wants to.",
    studio: 'Gainax & Tatsunoko · 26 episodes',
    plot: 'A teen pilots a giant bio-machine against beings called Angels.',
    giveaway: 'N. G. E. — Shinji, Rei, Asuka, and Unit-01.',
  ),
  (
    title: 'Spirited Away',
    aliases: ['Sen to Chihiro no Kamikakushi'],
    image: '$_cdn/6/79597l.jpg',
    year: 2001,
    genre: 'Supernatural',
    vibe: 'Forget your name and you may never find your way home.',
    studio: 'Studio Ghibli · Movie',
    plot: 'A girl works in a bathhouse for spirits to save her parents.',
    giveaway: 'S. A. — Chihiro, Haku, and No-Face.',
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
      hints: overlayPosterHints(puzzle.hints, hintsForImage(puzzle.imageUrl)),
    );
  }

  /// Bundled hints for a poster the pool also carries, or none. Lets a server
  /// puzzle without `unlocked_hints` still offer them.
  static List<String> hintsForImage(String? imageUrl) {
    for (final e in _pool) {
      if (e.image == imageUrl) return _hints(e);
    }
    return const [];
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
      hints: _hints(e),
    );
  }

  /// One per tier of [kPosterHintTiers].
  static List<String> _hints(_Entry e) => List.unmodifiable([
    e.vibe,
    '${e.year} · ${e.genre}',
    e.studio,
    e.plot,
    e.giveaway,
  ]);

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
