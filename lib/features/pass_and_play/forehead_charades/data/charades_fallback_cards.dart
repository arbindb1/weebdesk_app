import '../domain/charades_card.dart';

/// Bundled deck for offline play. Negative ids keep them apart from server
/// rows.
const List<CharadesCard> charadesFallbackCards = [
  _Anime('offline-1', 'Attack on Titan', 'Humanity behind the walls'),
  _Anime('offline-2', 'Naruto', 'Ninja who wants to be Hokage'),
  _Anime('offline-3', 'One Piece', 'Pirates hunting a legendary treasure'),
  _Anime(
    'offline-4',
    'Demon Slayer',
    'A brother, a sister and a bamboo muzzle',
  ),
  _Anime('offline-5', 'Death Note', 'Write a name, end a life'),
  _Anime('offline-6', 'Dragon Ball Z', 'Power levels and screaming'),
  _Anime('offline-7', 'Spirited Away', 'Studio Ghibli film'),
  _Anime('offline-8', 'My Neighbor Totoro', 'Studio Ghibli film'),
  _Anime('offline-9', 'Your Name', 'Body-swap movie'),
  _Anime('offline-10', 'Pokémon', 'Gotta catch them all'),
  _Character('offline-11', 'Levi Ackerman', 'Attack on Titan'),
  _Character('offline-12', 'Satoru Gojo', 'Jujutsu Kaisen'),
  _Character('offline-13', 'Monkey D. Luffy', 'One Piece'),
  _Character('offline-14', 'Goku', 'Dragon Ball'),
  _Character('offline-15', 'Pikachu', 'Pokémon'),
  _Character('offline-16', 'Sailor Moon', 'Sailor Moon'),
  _Character('offline-17', 'Saitama', 'One-Punch Man'),
  _Character('offline-18', 'Nezuko Kamado', 'Demon Slayer'),
  _Character('offline-19', 'L', 'Death Note'),
  _Character('offline-20', 'Edward Elric', 'Fullmetal Alchemist'),
];

/// Positional shorthand that keeps the table above readable.
class _Anime extends CharadesCard {
  const _Anime(String id, String label, String subtitle)
    : super(id: id, label: label, subtitle: subtitle, categoryTag: 'anime');
}

class _Character extends CharadesCard {
  const _Character(String id, String label, String subtitle)
    : super(id: id, label: label, subtitle: subtitle, categoryTag: 'character');
}
