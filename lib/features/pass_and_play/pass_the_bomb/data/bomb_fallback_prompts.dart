import '../domain/bomb_pack.dart';
import '../domain/bomb_prompt.dart';

/// Bundled deck for offline play: five prompts per category. The id prefix keeps
/// them apart from server rows.
const List<BombPrompt> bombFallbackPrompts = [
  _P(-1, 'Name a shonen protagonist!', 'shonen', 'easy', [
    'Luffy',
    'Naruto',
    'Ichigo',
  ]),
  _P(-2, 'Name a Straw Hat pirate!', 'shonen', 'easy', [
    'Zoro',
    'Nami',
    'Sanji',
  ]),
  _P(-3, 'Name a jutsu from Naruto!', 'shonen', 'medium', [
    'Rasengan',
    'Chidori',
    'Shadow Clone',
  ]),
  _P(-4, 'Name a Demon Slayer breathing style!', 'shonen', 'medium', [
    'Water',
    'Flame',
    'Thunder',
  ]),
  _P(-5, 'Name a captain from the Bleach Gotei 13!', 'shonen', 'hard', [
    'Byakuya',
    'Hitsugaya',
    'Kenpachi',
  ]),
  _P(-6, 'Name a character with white hair!', 'characters', 'easy', [
    'Gojo',
    'Kakashi',
    'Killua',
  ]),
  _P(-7, 'Name a character who wears glasses!', 'characters', 'easy', [
    'Armin',
    'Shinpachi',
    'Uryu',
  ]),
  _P(-8, 'Name a famous anime villain!', 'characters', 'medium', [
    'Frieza',
    'Madara',
    'Muzan',
  ]),
  _P(-9, 'Name a character who uses a sword!', 'characters', 'medium', [
    'Zoro',
    'Tanjiro',
    'Ichigo',
  ]),
  _P(-10, 'Name a mentor who does not survive!', 'characters', 'hard', [
    'Jiraiya',
    'Rengoku',
    'All Might',
  ]),
  _P(-11, 'Name an anime set in a high school!', 'studios_tropes', 'easy', [
    'Toradora!',
    'Horimiya',
    'K-On!',
  ]),
  _P(-12, 'Name an isekai anime!', 'studios_tropes', 'easy', [
    'Re:Zero',
    'Overlord',
    'Konosuba',
  ]),
  _P(-13, 'Name a Studio Ghibli film!', 'studios_tropes', 'medium', [
    'Spirited Away',
    'Totoro',
    'Ponyo',
  ]),
  _P(-14, 'Name an anime by Kyoto Animation!', 'studios_tropes', 'medium', [
    'Violet Evergarden',
    'K-On!',
    'Clannad',
  ]),
  _P(-15, 'Name an anime by studio MAPPA!', 'studios_tropes', 'hard', [
    'Jujutsu Kaisen',
    'Chainsaw Man',
    'Dorohedoro',
  ]),
  _P(-16, 'Name a mecha anime!', 'hardcore', 'medium', [
    'Gundam',
    'Evangelion',
    'Code Geass',
  ]),
  _P(-17, 'Name a Japanese voice actor!', 'hardcore', 'medium', [
    'Mamoru Miyano',
    'Yuki Kaji',
    'Saori Hayami',
  ]),
  _P(-18, 'Name an anime from before the year 2000!', 'hardcore', 'medium', [
    'Cowboy Bebop',
    'Sailor Moon',
    'Trigun',
  ]),
  _P(-19, 'Name an anime director!', 'hardcore', 'hard', [
    'Hayao Miyazaki',
    'Makoto Shinkai',
    'Satoshi Kon',
  ]),
  _P(-20, 'Name an anime opening AND the band behind it!', 'hardcore', 'hard', [
    'Gurenge by LiSA',
    'Unravel by TK',
    'Idol by YOASOBI',
  ]),
];

/// Positional shorthand that keeps the table above readable. Fuse bounds are
/// set per pack by [bombFallbackDeck].
class _P extends BombPrompt {
  const _P(
    int id,
    String prompt,
    String categoryTag,
    String difficulty,
    List<String> exampleAnswers,
  ) : super(
        id: 'offline$id',
        prompt: prompt,
        categoryTag: categoryTag,
        difficulty: difficulty,
        exampleAnswers: exampleAnswers,
      );
}

/// The same split the server makes, with the pack's fuse bounds.
List<BombPrompt> bombFallbackDeck(String slug) {
  final pack = BombPack.fallback(slug);
  bool wanted(BombPrompt p) => switch (pack.slug) {
    'hardcore' => p.difficulty != 'easy',
    'genre_chaos' =>
      p.categoryTag == 'studios_tropes' || p.difficulty == 'hard',
    _ => p.difficulty != 'hard',
  };
  return [
    for (final p in bombFallbackPrompts)
      if (wanted(p)) p.withFuse(pack.minFuseSeconds, pack.maxFuseSeconds),
  ];
}
