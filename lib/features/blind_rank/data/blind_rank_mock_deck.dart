import 'dart:math';

import '../domain/blind_rank_item.dart';
import '../domain/blind_rank_round.dart';

/// Offline deck used when the API is unreachable or returns too few items.
/// Every entry carries a real MAL CDN image; a missing image falls back to
/// the title initial in the thumbnail, so a round never blocks on art.
class BlindRankMockDeck {
  BlindRankMockDeck({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<BlindRankItem> draw(BlindRankKind kind) {
    final pool = [...(kind == BlindRankKind.anime ? anime : characters)]
      ..shuffle(_random);
    return pool.take(BlindRankRound.slotCount).toList();
  }

  static const String _cdn = 'https://cdn.myanimelist.net/images';

  static const List<BlindRankItem> anime = [
    BlindRankItem(
      id: 'm-a1',
      title: 'FMA: Brotherhood',
      imageUrl: '$_cdn/anime/1208/94745.jpg',
    ),
    BlindRankItem(
      id: 'm-a2',
      title: 'Frieren',
      imageUrl: '$_cdn/anime/1015/138006.jpg',
    ),
    BlindRankItem(
      id: 'm-a3',
      title: 'Steins;Gate',
      imageUrl: '$_cdn/anime/1935/127974.jpg',
    ),
    BlindRankItem(
      id: 'm-a4',
      title: 'Attack on Titan',
      imageUrl: '$_cdn/anime/10/47347.jpg',
    ),
    BlindRankItem(
      id: 'm-a5',
      title: 'Cowboy Bebop',
      imageUrl: '$_cdn/anime/4/19644.jpg',
    ),
    BlindRankItem(
      id: 'm-a6',
      title: 'Hunter x Hunter',
      imageUrl: '$_cdn/anime/1337/99013.jpg',
    ),
    BlindRankItem(
      id: 'm-a7',
      title: 'Mob Psycho 100',
      imageUrl: '$_cdn/anime/8/80356.jpg',
    ),
    BlindRankItem(
      id: 'm-a8',
      title: 'Evangelion',
      imageUrl: '$_cdn/anime/1314/108941.jpg',
    ),
    BlindRankItem(
      id: 'm-a9',
      title: 'Spy x Family',
      imageUrl: '$_cdn/anime/1441/122795.jpg',
    ),
    BlindRankItem(
      id: 'm-a10',
      title: 'Jujutsu Kaisen',
      imageUrl: '$_cdn/anime/1171/109222.jpg',
    ),
    BlindRankItem(
      id: 'm-a11',
      title: 'Vinland Saga',
      imageUrl: '$_cdn/anime/1500/103005.jpg',
    ),
    BlindRankItem(
      id: 'm-a12',
      title: 'Death Note',
      imageUrl: '$_cdn/anime/9/9453.jpg',
    ),
    BlindRankItem(
      id: 'm-a13',
      title: 'Haikyu!!',
      imageUrl: '$_cdn/anime/7/76014.jpg',
    ),
    BlindRankItem(
      id: 'm-a14',
      title: 'One Piece',
      imageUrl: '$_cdn/anime/6/73245.jpg',
    ),
    BlindRankItem(
      id: 'm-a15',
      title: 'Naruto',
      imageUrl: '$_cdn/anime/13/17405.jpg',
    ),
    BlindRankItem(
      id: 'm-a16',
      title: 'One Punch Man',
      imageUrl: '$_cdn/anime/12/76049.jpg',
    ),
    BlindRankItem(
      id: 'm-a17',
      title: 'Code Geass',
      imageUrl: '$_cdn/anime/5/50331.jpg',
    ),
    BlindRankItem(
      id: 'm-a18',
      title: 'Gintama',
      imageUrl: '$_cdn/anime/3/72078.jpg',
    ),
    BlindRankItem(
      id: 'm-a19',
      title: 'Clannad: After Story',
      imageUrl: '$_cdn/anime/13/24647.jpg',
    ),
    BlindRankItem(
      id: 'm-a20',
      title: 'Your Lie in April',
      imageUrl: '$_cdn/anime/3/67177.jpg',
    ),
    BlindRankItem(
      id: 'm-a21',
      title: 'Violet Evergarden',
      imageUrl: '$_cdn/anime/1795/95088.jpg',
    ),
    BlindRankItem(
      id: 'm-a22',
      title: 'Chainsaw Man',
      imageUrl: '$_cdn/anime/1806/126216.jpg',
    ),
    BlindRankItem(
      id: 'm-a23',
      title: 'Tokyo Ghoul',
      imageUrl: '$_cdn/anime/5/64449.jpg',
    ),
    BlindRankItem(
      id: 'm-a24',
      title: 'Bleach',
      imageUrl: '$_cdn/anime/3/40451.jpg',
    ),
    BlindRankItem(
      id: 'm-a25',
      title: 'Kaguya-sama',
      imageUrl: '$_cdn/anime/1295/106551.jpg',
    ),
    BlindRankItem(
      id: 'm-a26',
      title: 'Oshi no Ko',
      imageUrl: '$_cdn/anime/1812/134736.jpg',
    ),
  ];

  static const List<BlindRankItem> characters = [
    BlindRankItem(
      id: 'm-c1',
      title: 'Levi',
      subtitle: 'Attack on Titan',
      imageUrl: '$_cdn/characters/2/241413.jpg',
    ),
    BlindRankItem(
      id: 'm-c2',
      title: 'Eren Yeager',
      subtitle: 'Attack on Titan',
      imageUrl: '$_cdn/characters/10/216895.jpg',
    ),
    BlindRankItem(
      id: 'm-c3',
      title: 'Mikasa Ackerman',
      subtitle: 'Attack on Titan',
      imageUrl: '$_cdn/characters/9/215563.jpg',
    ),
    BlindRankItem(
      id: 'm-c4',
      title: 'Gojo Satoru',
      subtitle: 'Jujutsu Kaisen',
      imageUrl: '$_cdn/characters/15/422168.jpg',
    ),
    BlindRankItem(
      id: 'm-c5',
      title: 'Killua Zoldyck',
      subtitle: 'Hunter x Hunter',
      imageUrl: '$_cdn/characters/2/327920.jpg',
    ),
    BlindRankItem(
      id: 'm-c6',
      title: 'Gon Freecss',
      subtitle: 'Hunter x Hunter',
      imageUrl: '$_cdn/characters/11/174517.jpg',
    ),
    BlindRankItem(
      id: 'm-c7',
      title: 'Monkey D. Luffy',
      subtitle: 'One Piece',
      imageUrl: '$_cdn/characters/9/310307.jpg',
    ),
    BlindRankItem(
      id: 'm-c8',
      title: 'Roronoa Zoro',
      subtitle: 'One Piece',
      imageUrl: '$_cdn/characters/3/100534.jpg',
    ),
    BlindRankItem(
      id: 'm-c9',
      title: 'Sanji',
      subtitle: 'One Piece',
      imageUrl: '$_cdn/characters/5/136769.jpg',
    ),
    BlindRankItem(
      id: 'm-c10',
      title: 'Edward Elric',
      subtitle: 'Fullmetal Alchemist',
      imageUrl: '$_cdn/characters/9/72533.jpg',
    ),
    BlindRankItem(
      id: 'm-c11',
      title: 'Naruto Uzumaki',
      subtitle: 'Naruto',
      imageUrl: '$_cdn/characters/2/284121.jpg',
    ),
    BlindRankItem(
      id: 'm-c12',
      title: 'Sasuke Uchiha',
      subtitle: 'Naruto',
      imageUrl: '$_cdn/characters/9/131317.jpg',
    ),
    BlindRankItem(
      id: 'm-c13',
      title: 'Kakashi Hatake',
      subtitle: 'Naruto',
      imageUrl: '$_cdn/characters/7/284129.jpg',
    ),
    BlindRankItem(
      id: 'm-c14',
      title: 'Itachi Uchiha',
      subtitle: 'Naruto',
      imageUrl: '$_cdn/characters/9/284122.jpg',
    ),
    BlindRankItem(
      id: 'm-c15',
      title: 'Saitama',
      subtitle: 'One Punch Man',
      imageUrl: '$_cdn/characters/11/294388.jpg',
    ),
    BlindRankItem(
      id: 'm-c16',
      title: 'Tanjiro Kamado',
      subtitle: 'Demon Slayer',
      imageUrl: '$_cdn/characters/6/386735.jpg',
    ),
    BlindRankItem(
      id: 'm-c17',
      title: 'Nezuko Kamado',
      subtitle: 'Demon Slayer',
      imageUrl: '$_cdn/characters/2/378254.jpg',
    ),
    BlindRankItem(
      id: 'm-c18',
      title: 'Light Yagami',
      subtitle: 'Death Note',
      imageUrl: '$_cdn/characters/6/63870.jpg',
    ),
    BlindRankItem(
      id: 'm-c19',
      title: 'Spike Spiegel',
      subtitle: 'Cowboy Bebop',
      imageUrl: '$_cdn/characters/11/516853.jpg',
    ),
    BlindRankItem(
      id: 'm-c20',
      title: 'Lelouch',
      subtitle: 'Code Geass',
      imageUrl: '$_cdn/characters/8/406163.jpg',
    ),
    BlindRankItem(
      id: 'm-c21',
      title: 'Anya Forger',
      subtitle: 'Spy x Family',
      imageUrl: '$_cdn/characters/4/457933.jpg',
    ),
    BlindRankItem(
      id: 'm-c22',
      title: 'Yor Forger',
      subtitle: 'Spy x Family',
      imageUrl: '$_cdn/characters/11/457934.jpg',
    ),
    BlindRankItem(
      id: 'm-c23',
      title: 'Okabe Rintarou',
      subtitle: 'Steins;Gate',
      imageUrl: '$_cdn/characters/6/122643.jpg',
    ),
    BlindRankItem(
      id: 'm-c24',
      title: 'Son Goku',
      subtitle: 'Dragon Ball',
      imageUrl: '$_cdn/characters/15/72546.jpg',
    ),
    BlindRankItem(
      id: 'm-c25',
      title: 'Vegeta',
      subtitle: 'Dragon Ball',
      imageUrl: '$_cdn/characters/14/86185.jpg',
    ),
    BlindRankItem(
      id: 'm-c26',
      title: 'Rem',
      subtitle: 'Re:Zero',
      imageUrl: '$_cdn/characters/9/311327.jpg',
    ),
    BlindRankItem(
      id: 'm-c27',
      title: 'Ichigo Kurosaki',
      subtitle: 'Bleach',
      imageUrl: '$_cdn/characters/3/512788.jpg',
    ),
    BlindRankItem(
      id: 'm-c28',
      title: 'Izuku Midoriya',
      subtitle: 'My Hero Academia',
      imageUrl: '$_cdn/characters/7/299404.jpg',
    ),
    BlindRankItem(
      id: 'm-c29',
      title: 'Makima',
      subtitle: 'Chainsaw Man',
      imageUrl: '$_cdn/characters/4/489561.jpg',
    ),
    BlindRankItem(
      id: 'm-c30',
      title: 'Denji',
      subtitle: 'Chainsaw Man',
      imageUrl: '$_cdn/characters/3/492407.jpg',
    ),
    BlindRankItem(
      id: 'm-c31',
      title: 'Power',
      subtitle: 'Chainsaw Man',
      imageUrl: '$_cdn/characters/7/494969.jpg',
    ),
    BlindRankItem(
      id: 'm-c32',
      title: 'Frieren',
      subtitle: 'Frieren',
      imageUrl: '$_cdn/characters/7/525105.jpg',
    ),
    BlindRankItem(
      id: 'm-c33',
      title: 'Thorfinn',
      subtitle: 'Vinland Saga',
      imageUrl: '$_cdn/characters/9/309871.jpg',
    ),
    BlindRankItem(
      id: 'm-c34',
      title: 'Mob',
      subtitle: 'Mob Psycho 100',
      imageUrl: '$_cdn/characters/6/343344.jpg',
    ),
    BlindRankItem(
      id: 'm-c35',
      title: 'Kaguya Shinomiya',
      subtitle: 'Kaguya-sama',
      imageUrl: '$_cdn/characters/2/504723.jpg',
    ),
    BlindRankItem(
      id: 'm-c36',
      title: 'Senku Ishigami',
      subtitle: 'Dr. Stone',
      imageUrl: '$_cdn/characters/4/478454.jpg',
    ),
    BlindRankItem(
      id: 'm-c37',
      title: 'Gintoki Sakata',
      subtitle: 'Gintama',
      imageUrl: '$_cdn/characters/15/241479.jpg',
    ),
  ];
}
