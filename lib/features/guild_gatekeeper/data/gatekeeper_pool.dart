import 'dart:math';

/// The four scannable rows on an ID card.
enum IdField { name, series, role, intel }

/// One tampered value for one [IdField].
class Forgery {
  const Forgery(this.field, this.value);

  final IdField field;
  final String value;
}

class GatekeeperCharacter {
  const GatekeeperCharacter({
    required this.name,
    required this.shortName,
    required this.anime,
    required this.role,
    required this.signatureFact,
    required this.forgeries,
    this.imageUrl = '',
  });

  final String name;
  final String shortName;
  final String anime;
  final String role;
  final String signatureFact;

  /// MAL CDN portrait, drawn with `Alignment.topCenter`. Empty -> the card
  /// draws its monogram fallback.
  final String imageUrl;

  /// 1-2 funny fakes; a forged ID uses exactly one.
  final List<Forgery> forgeries;

  String authentic(IdField f) => switch (f) {
    IdField.name => name,
    IdField.series => anime,
    IdField.role => role,
    IdField.intel => signatureFact,
  };
}

/// A character at the desk, authentic or with one tampered field.
class Visitor {
  const Visitor(this.character, [this.forgery]);

  final GatekeeperCharacter character;
  final Forgery? forgery;

  bool get isForged => forgery != null;

  String value(IdField f) =>
      forgery?.field == f ? forgery!.value : character.authentic(f);

  /// Coral callout shown after a wrong call.
  String get callout {
    final c = character;
    final f = forgery;
    if (f == null) return 'LEGIT! ${c.shortName}\'s ID was real';
    return switch (f.field) {
      IdField.name => 'FAKE! Real name is ${c.name}',
      IdField.series => 'FAKE! ${c.shortName} is NOT from ${f.value}',
      IdField.role => 'FAKE! ${c.shortName} is NOT a ${f.value}',
      IdField.intel => 'FAKE! "${f.value}" is wrong for ${c.shortName}',
    };
  }
}

/// Deals ~50% authentic, ~50% forged, never the same character twice running.
class VisitorDealer {
  VisitorDealer([Random? random]) : _random = random ?? Random();

  final Random _random;
  GatekeeperCharacter? _last;

  Visitor next() {
    GatekeeperCharacter c;
    do {
      c = kGatekeeperPool[_random.nextInt(kGatekeeperPool.length)];
    } while (identical(c, _last));
    _last = c;
    if (_random.nextBool()) return Visitor(c);
    return Visitor(c, c.forgeries[_random.nextInt(c.forgeries.length)]);
  }
}

// Portrait URLs are intentionally empty until verified against the MAL CDN
// (`https://cdn.myanimelist.net/images/characters/...`); the card falls back
// to a monogram, so the game is fully playable offline either way.
const List<GatekeeperCharacter> kGatekeeperPool = [
  GatekeeperCharacter(
    name: 'Monkey D. Luffy',
    shortName: 'Luffy',
    anime: 'One Piece',
    role: 'Straw Hat Captain',
    signatureFact: 'Ate the Gomu Gomu no Mi',
    forgeries: [
      Forgery(IdField.role, 'Marine Admiral'),
      Forgery(IdField.intel, 'Ate the Mera Mera no Mi'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Roronoa Zoro',
    shortName: 'Zoro',
    anime: 'One Piece',
    role: 'Swordsman',
    signatureFact: 'Fights with three swords',
    forgeries: [
      Forgery(IdField.role, 'Ship Navigator'),
      Forgery(IdField.intel, 'Never gets lost'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Naruto Uzumaki',
    shortName: 'Naruto',
    anime: 'Naruto',
    role: 'Seventh Hokage',
    signatureFact: 'Houses the Nine-Tails',
    forgeries: [
      Forgery(IdField.intel, 'Houses the Eight-Tails'),
      Forgery(IdField.series, 'Bleach'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Sasuke Uchiha',
    shortName: 'Sasuke',
    anime: 'Naruto',
    role: 'Rogue Shinobi',
    signatureFact: 'Wields the Sharingan',
    forgeries: [
      Forgery(IdField.role, 'Ramen Shop Owner'),
      Forgery(IdField.intel, 'Wields the Byakugan'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Levi Ackerman',
    shortName: 'Levi',
    anime: 'Attack on Titan',
    role: 'Survey Corps Captain',
    signatureFact: 'Height: 5\'3"',
    forgeries: [
      Forgery(IdField.intel, 'Height: 6\'2"'),
      Forgery(IdField.role, 'Military Police Cook'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Eren Yeager',
    shortName: 'Eren',
    anime: 'Attack on Titan',
    role: 'Attack Titan Shifter',
    signatureFact: 'Vows to wipe out the Titans',
    forgeries: [
      Forgery(IdField.role, 'Survey Corps Medic'),
      Forgery(IdField.series, 'Naruto'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Satoru Gojo',
    shortName: 'Gojo',
    anime: 'Jujutsu Kaisen',
    role: 'Special Grade Sorcerer',
    signatureFact: 'Wields Limitless & Six Eyes',
    forgeries: [
      Forgery(IdField.role, 'Grade 3 Sorcerer'),
      Forgery(IdField.intel, 'Wields Ten Shadows'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Yuji Itadori',
    shortName: 'Yuji',
    anime: 'Jujutsu Kaisen',
    role: 'Vessel of Sukuna',
    signatureFact: 'Swallowed Sukuna\'s finger',
    forgeries: [
      Forgery(IdField.role, 'Cursed Spirit King'),
      Forgery(IdField.intel, 'Swallowed Mahito\'s finger'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Frieren',
    shortName: 'Frieren',
    anime: 'Frieren: Beyond Journey\'s End',
    role: 'Elf Mage',
    signatureFact: 'Elf Mage · Age 1000+',
    forgeries: [
      Forgery(IdField.intel, 'Human Mage · Age 19'),
      Forgery(IdField.role, 'Dwarf Warrior'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Tanjiro Kamado',
    shortName: 'Tanjiro',
    anime: 'Demon Slayer',
    role: 'Demon Slayer',
    signatureFact: 'Uses Water Breathing',
    forgeries: [
      Forgery(IdField.role, 'Demon Lord'),
      Forgery(IdField.intel, 'Uses Thunder Breathing'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Nezuko Kamado',
    shortName: 'Nezuko',
    anime: 'Demon Slayer',
    role: 'Demon Sister',
    signatureFact: 'Wears a bamboo muzzle',
    forgeries: [
      Forgery(IdField.role, 'Flame Hashira'),
      Forgery(IdField.intel, 'Hates sleeping in boxes'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Son Goku',
    shortName: 'Goku',
    anime: 'Dragon Ball Z',
    role: 'Saiyan Warrior',
    signatureFact: 'Born Kakarot on Planet Vegeta',
    forgeries: [
      Forgery(IdField.role, 'Frieza\'s Personal Chef'),
      Forgery(IdField.intel, 'Born Kakarot on Namek'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Vegeta',
    shortName: 'Vegeta',
    anime: 'Dragon Ball Z',
    role: 'Saiyan Prince',
    signatureFact: 'Eternal rival of Goku',
    forgeries: [
      Forgery(IdField.role, 'Planet Vegeta Janitor'),
      Forgery(IdField.intel, 'Best friends with Frieza'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Light Yagami',
    shortName: 'Light',
    anime: 'Death Note',
    role: 'Genius Student',
    signatureFact: 'Owns the Death Note',
    forgeries: [
      Forgery(IdField.role, 'Police Mascot'),
      Forgery(IdField.intel, 'Never writes any names'),
    ],
  ),
  GatekeeperCharacter(
    name: 'L Lawliet',
    shortName: 'L',
    anime: 'Death Note',
    role: 'World\'s Greatest Detective',
    signatureFact: 'Loves sweets, sits crouched',
    forgeries: [
      Forgery(IdField.role, 'Kira\'s Apprentice'),
      Forgery(IdField.intel, 'Hates sugar, sits upright'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Edward Elric',
    shortName: 'Edward',
    anime: 'Fullmetal Alchemist',
    role: 'State Alchemist',
    signatureFact: 'Automail arm and leg',
    forgeries: [
      Forgery(IdField.role, 'Homunculus'),
      Forgery(IdField.intel, 'Height: 6\'4"'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Spike Spiegel',
    shortName: 'Spike',
    anime: 'Cowboy Bebop',
    role: 'Bounty Hunter',
    signatureFact: 'Ex-Red Dragon Syndicate',
    forgeries: [
      Forgery(IdField.role, 'Space Barista'),
      Forgery(IdField.intel, 'Ex-Marine Admiral'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Lelouch Lamperouge',
    shortName: 'Lelouch',
    anime: 'Code Geass',
    role: 'Exiled Prince / Zero',
    signatureFact: 'Wields the Geass of obedience',
    forgeries: [
      Forgery(IdField.role, 'Cafeteria Manager'),
      Forgery(IdField.intel, 'Wields the Sharingan'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Anya Forger',
    shortName: 'Anya',
    anime: 'Spy x Family',
    role: 'Telepath Kid',
    signatureFact: 'Loves peanuts',
    forgeries: [
      Forgery(IdField.role, 'Professional Assassin'),
      Forgery(IdField.intel, 'Allergic to peanuts'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Denji',
    shortName: 'Denji',
    anime: 'Chainsaw Man',
    role: 'Devil Hunter',
    signatureFact: 'Merged with Pochita',
    forgeries: [
      Forgery(IdField.role, 'Sushi Chef'),
      Forgery(IdField.intel, 'Merged with a toaster'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Power',
    shortName: 'Power',
    anime: 'Chainsaw Man',
    role: 'Blood Fiend',
    signatureFact: 'Owns a cat named Meowy',
    forgeries: [
      Forgery(IdField.role, 'Angel Devil'),
      Forgery(IdField.intel, 'Owns a dog named Woofy'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Saitama',
    shortName: 'Saitama',
    anime: 'One Punch Man',
    role: 'Hero for Fun',
    signatureFact: 'Defeats foes in one punch',
    forgeries: [
      Forgery(IdField.role, 'Villain Warlord'),
      Forgery(IdField.intel, 'Needs ten punches'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Killua Zoldyck',
    shortName: 'Killua',
    anime: 'Hunter x Hunter',
    role: 'Assassin Heir',
    signatureFact: 'Born into the Zoldyck family',
    forgeries: [
      Forgery(IdField.role, 'Hunter Exam Judge'),
      Forgery(IdField.intel, 'Born into the Kurta clan'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Gon Freecss',
    shortName: 'Gon',
    anime: 'Hunter x Hunter',
    role: 'Rookie Hunter',
    signatureFact: 'Searching for his father Ging',
    forgeries: [
      Forgery(IdField.role, 'Zoldyck Butler'),
      Forgery(IdField.intel, 'Searching for his mother'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Izuku Midoriya',
    shortName: 'Deku',
    anime: 'My Hero Academia',
    role: 'U.A. Hero Student',
    signatureFact: 'Inherited One For All',
    forgeries: [
      Forgery(IdField.role, 'League of Villains Boss'),
      Forgery(IdField.intel, 'Inherited Half-Cold Half-Hot'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Rem',
    shortName: 'Rem',
    anime: 'Re:Zero',
    role: 'Oni Maid',
    signatureFact: 'Serves in Roswaal\'s mansion',
    forgeries: [
      Forgery(IdField.role, 'Royal Knight'),
      Forgery(IdField.intel, 'Serves in the Hokage tower'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Mikasa Ackerman',
    shortName: 'Mikasa',
    anime: 'Attack on Titan',
    role: 'Scout Regiment Soldier',
    signatureFact: 'Wears a red scarf',
    forgeries: [
      Forgery(IdField.intel, 'Wears a blue scarf'),
      Forgery(IdField.role, 'Military Police Cadet'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Ichigo Kurosaki',
    shortName: 'Ichigo',
    anime: 'Bleach',
    role: 'Substitute Soul Reaper',
    signatureFact: 'Wields Zangetsu',
    forgeries: [
      Forgery(IdField.role, '5th Division Captain'),
      Forgery(IdField.intel, 'Wields Senbonzakura'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Kakashi Hatake',
    shortName: 'Kakashi',
    anime: 'Naruto',
    role: 'Team 7 Leader',
    signatureFact: 'Masked Copy Ninja',
    forgeries: [
      Forgery(IdField.role, 'Academy Janitor'),
      Forgery(IdField.intel, 'Unmasked Paint Ninja'),
    ],
  ),
  GatekeeperCharacter(
    name: 'Megumin',
    shortName: 'Megumin',
    anime: 'KonoSuba',
    role: 'Arch Wizard',
    signatureFact: 'Casts only Explosion magic',
    forgeries: [
      Forgery(IdField.role, 'Holy Priestess'),
      Forgery(IdField.intel, 'Casts only Healing magic'),
    ],
  ),
];
