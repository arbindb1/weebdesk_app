import '../../../core/network/json.dart';

enum ImposterPhase { lobby, clues, voting, result }

ImposterPhase _phaseOf(Object? v) => switch ('$v') {
  'clues' => ImposterPhase.clues,
  'voting' => ImposterPhase.voting,
  'result' => ImposterPhase.result,
  _ => ImposterPhase.lobby,
};

/// The secret character everyone but the Imposter sees.
class ImposterCharacter {
  const ImposterCharacter({required this.name, this.imageUrl, this.series});

  factory ImposterCharacter.fromJson(Json j) => ImposterCharacter(
    name: '${j['name'] ?? '???'}',
    imageUrl: j['image_url'] as String?,
    series: j['series'] as String?,
  );

  final String name;
  final String? imageUrl;
  final String? series;
}

class ImposterPlayer {
  const ImposterPlayer({
    required this.id,
    required this.name,
    this.hasVoted = false,
  });

  factory ImposterPlayer.fromJson(Json j) => ImposterPlayer(
    id: jsonInt(j['id']),
    name: '${j['name'] ?? 'Player'}',
    hasVoted: j['has_voted'] == true,
  );

  final int id;
  final String name;
  final bool hasVoted;
}

class ImposterClue {
  const ImposterClue({
    required this.playerId,
    required this.cycle,
    required this.word,
    this.playerName,
  });

  factory ImposterClue.fromJson(Json j) => ImposterClue(
    playerId: jsonInt(j['player_id']),
    cycle: jsonInt(j['cycle']),
    word: '${j['word'] ?? ''}',
    playerName: j['player_name'] as String?,
  );

  final int playerId;
  final int cycle;
  final String word;

  /// Still known after the player has left the room.
  final String? playerName;
}

/// What only this device may see.
class ImposterSecret {
  const ImposterSecret({required this.isImposter, this.character, this.hint});

  factory ImposterSecret.fromJson(Json j) => ImposterSecret(
    isImposter: j['role'] == 'imposter',
    character: j['character'] is Map
        ? ImposterCharacter.fromJson((j['character'] as Map).cast<String, dynamic>())
        : null,
    hint: j['hint'] as String?,
  );

  final bool isImposter;
  final ImposterCharacter? character;
  final String? hint;
}

class ImposterResult {
  const ImposterResult({
    required this.imposterId,
    required this.character,
    required this.crewWon,
    required this.tally,
    this.imposterName,
  });

  factory ImposterResult.fromJson(Json j) => ImposterResult(
    imposterId: jsonInt(j['imposter_id']),
    character: ImposterCharacter.fromJson(
      ((j['character'] ?? const {}) as Map).cast<String, dynamic>(),
    ),
    crewWon: j['winner'] == 'crew',
    imposterName: j['imposter_name'] as String?,
    tally: {
      for (final e in ((j['votes'] ?? const {}) as Map).entries)
        int.parse('${e.key}'): jsonInt(e.value),
    },
  );

  final int imposterId;
  final ImposterCharacter character;
  final bool crewWon;

  /// Set even when the imposter has left the room.
  final String? imposterName;
  final Map<int, int> tally;
}

/// One poll of an online room.
///
/// Expected `data` shape of every `/api/v1/arcade/imposter/rooms*` response:
/// `{code, status, host_id, me_id, clue_rounds, imposter_hint, round,
/// turn_player_id, turn_ends_at, players:[{id,name,has_voted}],
/// clues:[{player_id,cycle,word}], me:{role,character?,hint?},
/// result?:{imposter_id,winner,character,votes:{id:n}}}`.
class ImposterRoom {
  const ImposterRoom({
    required this.code,
    required this.phase,
    required this.hostId,
    required this.meId,
    required this.clueRounds,
    required this.hasHint,
    required this.round,
    required this.players,
    required this.clues,
    this.turnPlayerId,
    this.turnEndsAt,
    this.secret,
    this.result,
  });

  factory ImposterRoom.fromJson(Json j) => ImposterRoom(
    code: '${j['code'] ?? ''}'.toUpperCase(),
    phase: _phaseOf(j['status']),
    hostId: jsonInt(j['host_id']),
    meId: jsonInt(j['me_id']),
    clueRounds: jsonInt(j['clue_rounds']).clamp(1, 2),
    hasHint: j['imposter_hint'] == true,
    round: jsonInt(j['round']),
    players: [
      for (final p in (j['players'] as List? ?? const []))
        ImposterPlayer.fromJson((p as Map).cast<String, dynamic>()),
    ],
    clues: [
      for (final c in (j['clues'] as List? ?? const []))
        ImposterClue.fromJson((c as Map).cast<String, dynamic>()),
    ],
    turnPlayerId: j['turn_player_id'] == null
        ? null
        : jsonInt(j['turn_player_id']),
    turnEndsAt: j['turn_ends_at'] == null ? null : jsonDate(j['turn_ends_at']),
    secret: j['me'] is Map
        ? ImposterSecret.fromJson((j['me'] as Map).cast<String, dynamic>())
        : null,
    result: j['result'] is Map
        ? ImposterResult.fromJson((j['result'] as Map).cast<String, dynamic>())
        : null,
  );

  final String code;
  final ImposterPhase phase;
  final int hostId;
  final int meId;
  final int clueRounds;
  final bool hasHint;
  final int round;
  final List<ImposterPlayer> players;
  final List<ImposterClue> clues;
  final int? turnPlayerId;
  final DateTime? turnEndsAt;
  final ImposterSecret? secret;
  final ImposterResult? result;

  bool get isHost => hostId == meId;
  bool get myTurn => phase == ImposterPhase.clues && turnPlayerId == meId;
  int get votesIn => players.where((p) => p.hasVoted).length;
  bool get iVoted => players.any((p) => p.id == meId && p.hasVoted);

  String nameOf(int id) => players
      .firstWhere(
        (p) => p.id == id,
        orElse: () => const ImposterPlayer(id: 0, name: '???'),
      )
      .name;

  /// Words already spoken this round, lowercase.
  Set<String> get usedWords => {for (final c in clues) c.word.toLowerCase()};

  /// Players on the Imposter's side won iff the crew did not.
  bool get iWon {
    final r = result;
    if (r == null) return false;
    final imposterMe = r.imposterId == meId;
    return imposterMe ? !r.crewWon : r.crewWon;
  }
}

/// Rule shared by the live input guard and the Pass the Phone game.
String? clueGuard(String raw, Set<String> used) {
  final w = raw.trim();
  if (w.isEmpty) return null;
  if (RegExp(r'\s').hasMatch(w)) return 'One word only';
  if (used.contains(w.toLowerCase())) return 'Already used';
  return null;
}
