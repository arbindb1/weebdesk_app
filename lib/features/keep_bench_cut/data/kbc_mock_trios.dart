import '../domain/kbc_trio.dart';

/// Offline fallback. Each tuple is (name, anime, keep%, bench%); cut is the
/// remainder. Keep and bench each total 100 per trio, as real votes would.
const List<List<(String, String, int, int)>> _seeds = [
  [
    ('Monkey D. Luffy', 'One Piece', 46, 31),
    ('Naruto Uzumaki', 'Naruto', 33, 38),
    ('Ichigo Kurosaki', 'Bleach', 21, 31),
  ],
  [
    ('Gojo Satoru', 'Jujutsu Kaisen', 62, 24),
    ('Kakashi Hatake', 'Naruto', 27, 49),
    ('All Might', 'My Hero Academia', 11, 27),
  ],
  [
    ('Levi Ackerman', 'Attack on Titan', 55, 29),
    ('Roronoa Zoro', 'One Piece', 34, 45),
    ('Killua Zoldyck', 'Hunter x Hunter', 11, 26),
  ],
  [
    ('Mikasa Ackerman', 'Attack on Titan', 31, 40),
    ('Makima', 'Chainsaw Man', 25, 22),
    ('Yor Forger', 'Spy x Family', 44, 38),
  ],
  [
    ('Light Yagami', 'Death Note', 22, 30),
    ('Lelouch Lamperouge', 'Code Geass', 51, 33),
    ('Eren Yeager', 'Attack on Titan', 27, 37),
  ],
  [
    ('Goku', 'Dragon Ball Z', 48, 28),
    ('Saitama', 'One Punch Man', 39, 40),
    ('Asta', 'Black Clover', 13, 32),
  ],
  [
    ('Vegeta', 'Dragon Ball Z', 45, 33),
    ('Sasuke Uchiha', 'Naruto', 24, 34),
    ('Katsuki Bakugo', 'My Hero Academia', 31, 33),
  ],
  [
    ('Tanjiro Kamado', 'Demon Slayer', 43, 36),
    ('Yuji Itadori', 'Jujutsu Kaisen', 40, 37),
    ('Izuku Midoriya', 'My Hero Academia', 17, 27),
  ],
  [
    ('Frieren', "Frieren: Beyond Journey's End", 54, 30),
    ('Violet Evergarden', 'Violet Evergarden', 28, 41),
    ('Rem', 'Re:Zero', 18, 29),
  ],
  [
    ('Edward Elric', 'Fullmetal Alchemist', 58, 27),
    ('Spike Spiegel', 'Cowboy Bebop', 26, 42),
    ('Gintoki Sakata', 'Gintama', 16, 31),
  ],
];

final List<KbcTrio> kbcMockTrios = [
  for (final (index, seed) in _seeds.indexed)
    KbcTrio(
      id: 'sample-$index',
      isSample: true,
      characters: [
        for (final (slot, (name, anime, _, _)) in seed.indexed)
          KbcCharacter(id: 'sample-$index-$slot', name: name, anime: anime),
      ],
      stats: {
        for (final (slot, (_, _, keep, bench)) in seed.indexed)
          'sample-$index-$slot': RoleSplit(
            keep: keep,
            bench: bench,
            cut: 100 - keep - bench,
          ),
      },
    ),
];
