/// Preset yes/no questions. Keys match the API's `trait_keys`.
enum GwTrait {
  hasSword('has_sword', 'Uses a sword?'),
  whiteHair('white_hair', 'White hair?'),
  darkHair('dark_hair', 'Dark hair?'),
  isVillain('is_villain', 'Villain?'),
  usesMagic('uses_energy_or_magic', 'Uses magic or energy?'),
  maskOrGlasses('wears_mask_or_glasses', 'Mask or glasses?'),
  isLeader('is_leader', 'Is a leader?'),
  diedInCanon('died_in_canon', 'Died in canon?'),
  isFemale('is_female', 'Female?'),
  teenHero('teen_hero', 'Teen hero?'),
  scarOrMark('has_scar_or_mark', 'Scar or mark?'),
  superStrength('super_strength', 'Super strength?');

  const GwTrait(this.key, this.question);

  final String key;
  final String question;

  static GwTrait? fromKey(String? key) {
    for (final t in values) {
      if (t.key == key) return t;
    }
    return null;
  }
}

class GwCharacter {
  const GwCharacter({
    required this.id,
    required this.name,
    required this.anime,
    required this.imageUrl,
    this.traits = const {},
  });

  final int id;
  final String name;
  final String anime;
  final String imageUrl;

  /// Trait keys this character has. Empty when unknown (online boards).
  final Set<String> traits;

  GwCharacter withTraits(Set<String> t) => GwCharacter(
    id: id,
    name: name,
    anime: anime,
    imageUrl: imageUrl,
    traits: t,
  );
}

class GwHistoryEntry {
  const GwHistoryEntry({
    required this.actor,
    required this.type,
    this.traitKey,
    this.answer,
    this.characterId,
    this.correct,
  });

  final String actor;
  final String type;
  final String? traitKey;
  final bool? answer;
  final int? characterId;
  final bool? correct;

  bool get isAsk => type == 'ask';
}

/// Room snapshot for one viewer, as returned by the API.
class GwRoom {
  const GwRoom({
    required this.code,
    required this.status,
    required this.you,
    required this.p1Name,
    required this.p2Name,
    required this.p1Picked,
    required this.p2Picked,
    required this.board,
    required this.yourSecretId,
    required this.isYourTurn,
    required this.history,
    required this.winner,
    required this.secretP1,
    required this.secretP2,
  });

  final String code;
  final String status;
  final String? you;
  final String? p1Name;
  final String? p2Name;
  final bool p1Picked;
  final bool p2Picked;
  final List<GwCharacter> board;
  final int? yourSecretId;
  final bool isYourTurn;
  final List<GwHistoryEntry> history;
  final String? winner;
  final int? secretP1;
  final int? secretP2;

  bool get finished => status == 'finished' || winner != null;
  bool get hasRival => p1Name != null && p2Name != null;
  String? get rivalSide => you == 'p1' ? 'p2' : (you == 'p2' ? 'p1' : null);
  String? get rivalName => you == 'p1' ? p2Name : p1Name;
  int? get rivalSecretId => you == 'p1' ? secretP2 : secretP1;
}

enum GwPhase { lobby, waitingJoin, pick, waitingRival, playing, finished }
