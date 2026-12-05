import '../domain/kbc_trio.dart';

const String _cdn = 'https://cdn.myanimelist.net/images/characters';

/// (name, anime, MAL image path, keep%, bench%); cut is the remainder.
typedef _Seed = (String, String, String, int, int);

/// Offline fallback. Keep and bench each total 100 per trio, as real votes
/// would.
const List<(String, List<_Seed>)> _seeds = [
  (
    'White-Haired Senseis',
    [
      ('Satoru Gojo', 'Jujutsu Kaisen', '15/422168', 58, 27),
      ('Kakashi Hatake', 'Naruto', '7/284129', 31, 49),
      ('Jiraiya', 'Naruto', '15/68618', 11, 24),
    ],
  ),
  (
    'The Big Three',
    [
      ('Monkey D. Luffy', 'One Piece', '9/310307', 52, 29),
      ('Naruto Uzumaki', 'Naruto', '2/284121', 33, 40),
      ('Ichigo Kurosaki', 'Bleach', '3/512788', 15, 31),
    ],
  ),
  (
    'Galaxy-Brain Schemers',
    [
      ('Light Yagami', 'Death Note', '6/63870', 17, 28),
      ('Lelouch Lamperouge', 'Code Geass', '8/406163', 47, 35),
      ('L Lawliet', 'Death Note', '10/249647', 36, 37),
    ],
  ),
  (
    'Prideful Rivals',
    [
      ('Sasuke Uchiha', 'Naruto', '9/131317', 28, 33),
      ('Vegeta', 'Dragon Ball Z', '14/86185', 54, 30),
      ('Katsuki Bakugo', 'My Hero Academia', '12/299406', 18, 37),
    ],
  ),
  (
    'Captains to Die For',
    [
      ('Levi', 'Attack on Titan', '2/241413', 64, 24),
      ('Erwin Smith', 'Attack on Titan', '14/559023', 25, 47),
      ('Yami Sukehiro', 'Black Clover', '10/599705', 11, 29),
    ],
  ),
  (
    'Gone Too Soon',
    [
      ('Itachi Uchiha', 'Naruto', '9/284122', 38, 34),
      ('Portgas D. Ace', 'One Piece', '2/72220', 21, 31),
      ('Kyojuro Rengoku', 'Demon Slayer', '10/423443', 41, 35),
    ],
  ),
  (
    'Dangerously Down Bad',
    [
      ('Makima', 'Chainsaw Man', '4/489561', 24, 21),
      ('Yor Forger', 'Spy x Family', '11/457934', 45, 38),
      ('Mikasa Ackerman', 'Attack on Titan', '9/215563', 31, 41),
    ],
  ),
  (
    'Roswaal Mansion Heartbreak',
    [
      ('Rem', 'Re:Zero', '9/311327', 62, 26),
      ('Emilia', 'Re:Zero', '16/551926', 27, 42),
      ('Ram', 'Re:Zero', '15/306390', 11, 32),
    ],
  ),
  (
    'Ageless Queens',
    [
      ('Frieren', "Frieren: Beyond Journey's End", '7/525105', 51, 30),
      ('Violet Evergarden', 'Violet Evergarden', '9/345616', 30, 40),
      ('C.C.', 'Code Geass', '13/33815', 19, 30),
    ],
  ),
  (
    'Sword Saints',
    [
      ('Roronoa Zoro', 'One Piece', '3/100534', 55, 28),
      ('Kenshin Himura', 'Rurouni Kenshin', '8/73810', 24, 35),
      ('Giyu Tomioka', 'Demon Slayer', '3/423445', 21, 37),
    ],
  ),
  (
    'Hunter Exam Besties',
    [
      ('Killua Zoldyck', 'Hunter x Hunter', '2/327920', 63, 25),
      ('Gon Freecss', 'Hunter x Hunter', '11/174517', 16, 33),
      ('Kurapika', 'Hunter x Hunter', '3/549312', 21, 42),
    ],
  ),
  (
    'Tired Cool Adults',
    [
      ('Spike Spiegel', 'Cowboy Bebop', '11/516853', 34, 37),
      ('Gintoki Sakata', 'Gintama', '15/241479', 37, 29),
      ('Roy Mustang', 'Fullmetal Alchemist', '11/510227', 29, 34),
    ],
  ),
];

final List<KbcTrio> kbcMockTrios = [
  for (final (index, (title, seeds)) in _seeds.indexed)
    KbcTrio(
      id: 'sample-$index',
      themeTitle: title,
      isSample: true,
      characters: [
        for (final (slot, (name, anime, image, _, _)) in seeds.indexed)
          KbcCharacter(
            id: 'sample-$index-$slot',
            name: name,
            anime: anime,
            imageUrl: '$_cdn/$image.jpg',
          ),
      ],
      stats: {
        for (final (slot, (_, _, _, keep, bench)) in seeds.indexed)
          'sample-$index-$slot': RoleSplit(
            keep: keep,
            bench: bench,
            cut: 100 - keep - bench,
          ),
      },
    ),
];
