import '../domain/auction_models.dart';
import 'squad_scenarios.dart';

/// Offline pool for the Rival Bot: clue plus character card.
typedef BotLot = ({String clue, AuctionCharacter character});

/// Photo for a character by name, borrowed from the squad scenario art. Also
/// fills in server cards, whose `image_url` may be null.
String? auctionPhotoFor(String name) => _photos[name];

final Map<String, String> _photos = {
  for (final scenario in kSquadScenarios)
    for (final c in scenario.characters) c.name: ?c.imageUrl,
};

/// [stats] order: attack, speed, iq, hax, durability.
BotLot _lot(int id, String name, int power, List<int> stats, String clue) => (
  clue: clue,
  character: AuctionCharacter(
    id: id,
    name: name,
    powerLevel: power,
    imageUrl: auctionPhotoFor(name),
    stats: {
      'attack': stats[0],
      'speed': stats[1],
      'iq': stats[2],
      'hax': stats[3],
      'durability': stats[4],
    },
  ),
);

final List<BotLot> kBotRoster = [
  _lot(
    1,
    'Satoru Gojo',
    98,
    [95, 95, 88, 100, 92],
    'Hides his eyes to nerf himself, obsessed with sweets, hated by his own '
        'bosses',
  ),
  _lot(
    2,
    'Levi Ackerman',
    82,
    [88, 95, 80, 40, 72],
    'Cleaning freak with a short fuse, holds his teacup in the strangest way',
  ),
  _lot(
    3,
    'Roronoa Zoro',
    88,
    [94, 82, 55, 60, 93],
    'Terrible sense of direction, naps anywhere, never drops his bottle',
  ),
  _lot(
    4,
    'Ryomen Sukuna',
    97,
    [96, 90, 85, 98, 90],
    'Freeloads inside a teenager, too many eyes for one face, a famously picky '
        'eater',
  ),
  _lot(
    5,
    'Monkey D. Luffy',
    92,
    [90, 85, 45, 85, 95],
    'Bottomless stomach, sinks like a rock, picks his friends on vibes alone',
  ),
  _lot(
    6,
    'Naruto Uzumaki',
    95,
    [92, 90, 60, 90, 95],
    'Village prankster turned boss, same noodle order every night, talks '
        'enemies into friendship',
  ),
  _lot(
    7,
    'Eren Yeager',
    85,
    [88, 60, 70, 85, 88],
    'Angry kid who kept moving forward until the whole map regretted it',
  ),
  _lot(
    8,
    'Mikasa Ackerman',
    80,
    [85, 90, 70, 40, 75],
    'Wears a childhood gift even in summer, overprotective of one hothead',
  ),
  _lot(
    9,
    'Armin Arlert',
    55,
    [30, 35, 95, 70, 60],
    'Bookworm who dreams about salt water and talks his way past certain doom',
  ),
  _lot(10, 'Sasha Blouse', 40, [
    45,
    65,
    35,
    10,
    45,
  ], 'Would risk a court martial for a stolen potato'),
  _lot(11, 'Rock Lee', 70, [
    80,
    92,
    45,
    15,
    70,
  ], 'No talent for magic tricks, all leg day, very loud eyebrows'),
  _lot(
    12,
    'Shikamaru Nara',
    65,
    [40, 50, 98, 70, 45],
    'Would rather watch clouds, still the smartest person in every meeting',
  ),
  _lot(
    13,
    'Gaara',
    84,
    [82, 65, 80, 90, 94],
    'Insomniac with a forehead tattoo who carries his beach everywhere',
  ),
  _lot(
    14,
    'Kento Nanami',
    76,
    [82, 70, 85, 60, 75],
    'Salaryman who hates overtime and dresses for a board meeting',
  ),
  _lot(
    15,
    'Nami',
    45,
    [30, 55, 90, 50, 35],
    'Charges interest on friendship and always knows when it will rain',
  ),
];
