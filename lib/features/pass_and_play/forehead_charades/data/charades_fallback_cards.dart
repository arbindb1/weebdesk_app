import '../domain/charades_card.dart';

/// Bundled deck for offline play. Negative ids keep them apart from server
/// rows.
const List<CharadesCard> charadesFallbackCards = [
  _Anime(-1, 'Attack on Titan', 'Humanity behind the walls'),
  _Anime(-2, 'Naruto', 'Ninja who wants to be Hokage'),
  _Anime(-3, 'One Piece', 'Pirates hunting a legendary treasure'),
  _Anime(-4, 'Demon Slayer', 'A brother, a sister and a bamboo muzzle'),
  _Anime(-5, 'Death Note', 'Write a name, end a life'),
  _Anime(-6, 'Dragon Ball Z', 'Power levels and screaming'),
  _Anime(-7, 'Spirited Away', 'Studio Ghibli film'),
  _Anime(-8, 'My Neighbor Totoro', 'Studio Ghibli film'),
  _Anime(-9, 'Your Name', 'Body-swap movie'),
  _Anime(-10, 'Pokémon', 'Gotta catch them all'),
  _Character(-11, 'Levi Ackerman', 'Attack on Titan'),
  _Character(-12, 'Satoru Gojo', 'Jujutsu Kaisen'),
  _Character(-13, 'Monkey D. Luffy', 'One Piece'),
  _Character(-14, 'Goku', 'Dragon Ball'),
  _Character(-15, 'Pikachu', 'Pokémon'),
  _Character(-16, 'Sailor Moon', 'Sailor Moon'),
  _Character(-17, 'Saitama', 'One-Punch Man'),
  _Character(-18, 'Nezuko Kamado', 'Demon Slayer'),
  _Character(-19, 'L', 'Death Note'),
  _Character(-20, 'Edward Elric', 'Fullmetal Alchemist'),
];

/// Positional shorthand that keeps the table above readable.
class _Anime extends CharadesCard {
  const _Anime(int id, String label, String subtitle)
    : super(id: id, type: 'anime', label: label, subtitle: subtitle);
}

class _Character extends CharadesCard {
  const _Character(int id, String label, String subtitle)
    : super(id: id, type: 'character', label: label, subtitle: subtitle);
}
