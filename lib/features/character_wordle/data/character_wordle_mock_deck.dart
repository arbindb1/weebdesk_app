import '../domain/attribute_hint.dart';
import '../domain/wordle_character.dart';
import '../domain/wordle_puzzle.dart';

/// Bundled characters for offline play. Favorites tiers are approximate.
abstract final class CharacterWordleMockDeck {
  static WordleCharacter _c(
    String id,
    String name,
    String series,
    int year,
    WordleRole role,
    int tier, {
    String? franchise,
  }) => WordleCharacter(
    id: id,
    name: name,
    series: series,
    franchise: franchise,
    year: year,
    role: role,
    favoritesTier: tier,
  );

  static const _p = WordleRole.protagonist;
  static const _d = WordleRole.deuteragonist;
  static const _s = WordleRole.supporting;
  static const _a = WordleRole.antagonist;

  static const _aot = 'Attack on Titan';
  static const _dn = 'Death Note';
  static const _fma = 'Fullmetal Alchemist: Brotherhood';
  static const _jjk = 'Jujutsu Kaisen';
  static const _op = 'One Piece';
  static const _ds = 'Demon Slayer';
  static const _sg = 'Steins;Gate';
  static const _hxh = 'Hunter x Hunter';
  static const _csm = 'Chainsaw Man';

  static final List<WordleCharacter> characters = List.unmodifiable([
    _c('lelouch', 'Lelouch Lamperouge', 'Code Geass', 2006, _p, 5),
    _c('levi', 'Levi Ackerman', _aot, 2013, _s, 5),
    _c('eren', 'Eren Yeager', _aot, 2013, _p, 4),
    _c('mikasa', 'Mikasa Ackerman', _aot, 2013, _d, 3),
    _c('l', 'L Lawliet', _dn, 2006, _d, 5),
    _c('light', 'Light Yagami', _dn, 2006, _p, 5),
    _c('edward', 'Edward Elric', _fma, 2009, _p, 4),
    _c('mustang', 'Roy Mustang', _fma, 2009, _s, 3),
    _c('gojo', 'Satoru Gojo', _jjk, 2020, _s, 5),
    _c('itadori', 'Yuji Itadori', _jjk, 2020, _p, 3),
    _c('sukuna', 'Ryomen Sukuna', _jjk, 2020, _a, 3),
    _c('naruto', 'Naruto Uzumaki', 'Naruto', 2002, _p, 4),
    _c('kakashi', 'Kakashi Hatake', 'Naruto', 2002, _s, 4),
    _c(
      'itachi',
      'Itachi Uchiha',
      'Naruto Shippuden',
      2007,
      _a,
      5,
      franchise: 'Naruto',
    ),
    _c('luffy', 'Monkey D. Luffy', _op, 1999, _p, 5),
    _c('zoro', 'Roronoa Zoro', _op, 1999, _d, 4),
    _c('tanjiro', 'Tanjiro Kamado', _ds, 2019, _p, 3),
    _c('nezuko', 'Nezuko Kamado', _ds, 2019, _d, 3),
    _c('spike', 'Spike Spiegel', 'Cowboy Bebop', 1998, _p, 4),
    _c('okabe', 'Rintarou Okabe', _sg, 2011, _p, 4),
    _c('kurisu', 'Kurisu Makise', _sg, 2011, _d, 5),
    _c('killua', 'Killua Zoldyck', _hxh, 2011, _d, 5),
    _c('hisoka', 'Hisoka Morow', _hxh, 2011, _a, 4),
    _c('saitama', 'Saitama', 'One Punch Man', 2015, _p, 4),
    _c('anya', 'Anya Forger', 'Spy x Family', 2022, _d, 3),
    _c('frieren', 'Frieren', "Frieren: Beyond Journey's End", 2023, _p, 3),
    _c('power', 'Power', _csm, 2022, _d, 3),
    _c('makima', 'Makima', _csm, 2022, _a, 3),
    _c('shinji', 'Shinji Ikari', 'Neon Genesis Evangelion', 1995, _p, 2),
    _c('rem', 'Rem', 'Re:Zero', 2016, _s, 4),
  ]);

  static WordleCharacter? byId(String id) {
    for (final c in characters) {
      if (c.id == id) return c;
    }
    return null;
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

  static WordlePuzzle puzzleFor(String dateKey) {
    final day = _dayIndex(dateKey);
    final answer = characters[day % characters.length];
    return WordlePuzzle(
      id: '$kLocalWordlePrefix$dateKey',
      number: day > 0 ? day + 1 : 0,
      answer: answer,
    );
  }

  static List<WordleSuggestion> search(String query) => [
    for (final c in characters)
      if (c.suggestion.matches(query)) c.suggestion,
  ];

  /// Judges a bundled puzzle. Throws if [id] is not a bundled character.
  static WordleGuessResult judge(WordlePuzzle puzzle, String id) {
    final answer = puzzle.answer!;
    final guess = byId(id);
    if (guess == null) throw ArgumentError.value(id, 'id', 'Not bundled');
    return WordleGuessResult(
      guess: guess.suggestion,
      hints: WordleJudge.compare(guess, answer),
      correct: guess.id == answer.id,
      answer: answer,
    );
  }
}
