import 'package:flutter/foundation.dart';

import '../../mascot/domain/mascot_models.dart';

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

bool _bool(Object? v) => v == true || v == 1 || v == 'true' || v == '1';

String? _strOrNull(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty ? null : s;
}

Map<String, dynamic>? _map(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : null;

/// Accepts a bare object or a Laravel `{"data": {...}}` envelope.
Map<String, dynamic> unwrapBody(Object? body) {
  final map = _map(body) ?? const <String, dynamic>{};
  final data = map['data'];
  return data is Map ? Map<String, dynamic>.from(data) : map;
}

abstract final class RoomStatus {
  static const waiting = 'waiting';
  static const countdown = 'countdown';
  static const inProgress = 'in_progress';
  static const finished = 'finished';

  static bool isLive(String s) => s == countdown || s == inProgress;
}

abstract final class RoomMode {
  static const pvp1v1 = 'pvp_1v1';
  static const party = 'party';
}

abstract final class MultiplayerGame {
  static const posterSnipe1v1 = 'poster_snipe_1v1';
  static const animeBlitzDuel = 'anime_blitz_duel';
  static const animeChain = 'anime_chain';
  static const ticTacToe = 'tic_tac_toe';
  static const animeFibbage = 'anime_fibbage';

  /// ASSUMPTION: no existing reference to the backend slug in this repo.
  static const theFloor = 'the_floor';

  static String label(String type) => switch (type) {
    theFloor => 'The Floor',
    posterSnipe1v1 => 'Poster Snipe 1v1',
    animeBlitzDuel => 'Anime Blitz Duel',
    animeChain => 'Anime Chain',
    ticTacToe => 'Anime Tic-Tac-Toe',
    animeFibbage => 'Anime Fibbage',
    _ => type.replaceAll('_', ' '),
  };
}

@immutable
class GameRoomPlayer {
  const GameRoomPlayer({
    required this.progressionId,
    this.displayName = 'Player',
    this.level = 1,
    this.rankTier = 'E',
    this.eloRating = 0,
    this.mascotLoadout = MascotLoadout.starter,
    this.seatNumber = 0,
    this.isReady = false,
    this.isConnected = true,
    this.score = 0,
    this.isMe = false,
    this.isHost = false,
  });

  factory GameRoomPlayer.fromJson(Map<String, dynamic> j) => GameRoomPlayer(
    progressionId: _int(j['progression_id'] ?? j['id']),
    displayName: _strOrNull(j['display_name']) ?? 'Player',
    level: _int(j['level']).clamp(1, 1 << 20),
    rankTier: _strOrNull(j['rank_tier']) ?? 'E',
    eloRating: _int(j['elo_rating']),
    mascotLoadout: MascotLoadout.fromJson(_map(j['mascot_loadout'])),
    seatNumber: _int(j['seat_number']),
    isReady: _bool(j['is_ready']),
    isConnected: j['is_connected'] == null || _bool(j['is_connected']),
    score: _int(j['score']),
    isMe: _bool(j['is_me']),
    isHost: _bool(j['is_host']),
  );

  final int progressionId;
  final String displayName;
  final int level;
  final String rankTier;
  final int eloRating;
  final MascotLoadout mascotLoadout;
  final int seatNumber;
  final bool isReady;
  final bool isConnected;
  final int score;
  final bool isMe;
  final bool isHost;
}

@immutable
class GameRoom {
  const GameRoom({
    required this.id,
    required this.code,
    this.gameType = MultiplayerGame.posterSnipe1v1,
    this.mode = RoomMode.pvp1v1,
    this.isRanked = false,
    this.status = RoomStatus.waiting,
    this.hostProgressionId = 0,
    this.maxPlayers = 2,
    this.minPlayers = 2,
    this.settings = const {},
    this.startedAt,
    this.wsChannel = '',
    this.myProgressionId = 0,
    this.players = const [],
  });

  factory GameRoom.fromJson(Object? body) {
    final j = unwrapBody(body);
    final code = '${j['code'] ?? ''}'.toUpperCase();
    final host = _int(j['host_progression_id']);
    final me = _int(j['my_progression_id']);
    final raw = j['players'];
    final players = <GameRoomPlayer>[
      if (raw is List)
        for (final p in raw)
          if (p is Map) GameRoomPlayer.fromJson(Map<String, dynamic>.from(p)),
    ]..sort((a, b) => a.seatNumber.compareTo(b.seatNumber));
    return GameRoom(
      id: _int(j['id']),
      code: code,
      gameType: _strOrNull(j['game_type']) ?? MultiplayerGame.posterSnipe1v1,
      mode: _strOrNull(j['mode']) ?? RoomMode.pvp1v1,
      isRanked: _bool(j['is_ranked']),
      status: _strOrNull(j['status']) ?? RoomStatus.waiting,
      hostProgressionId: host,
      maxPlayers: _int(j['max_players']).clamp(1, 16),
      minPlayers: _int(j['min_players']).clamp(1, 16),
      settings: _map(j['settings']) ?? const {},
      startedAt: DateTime.tryParse('${j['started_at'] ?? ''}'),
      wsChannel: _strOrNull(j['ws_channel']) ?? 'private-room.$code',
      myProgressionId: me,
      players: [
        for (final p in players)
          GameRoomPlayer(
            progressionId: p.progressionId,
            displayName: p.displayName,
            level: p.level,
            rankTier: p.rankTier,
            eloRating: p.eloRating,
            mascotLoadout: p.mascotLoadout,
            seatNumber: p.seatNumber,
            isReady: p.isReady,
            isConnected: p.isConnected,
            score: p.score,
            isMe: p.isMe || (me != 0 && p.progressionId == me),
            isHost: p.isHost || (host != 0 && p.progressionId == host),
          ),
      ],
    );
  }

  final int id;
  final String code;
  final String gameType;
  final String mode;
  final bool isRanked;
  final String status;
  final int hostProgressionId;
  final int maxPlayers;
  final int minPlayers;
  final Map<String, dynamic> settings;
  final DateTime? startedAt;
  final String wsChannel;
  final int myProgressionId;
  final List<GameRoomPlayer> players;

  bool get is1v1 => mode == RoomMode.pvp1v1;
  bool get isLive => RoomStatus.isLive(status);

  GameRoomPlayer? get me {
    for (final p in players) {
      if (p.isMe) return p;
    }
    return null;
  }

  GameRoomPlayer? get opponent {
    for (final p in players) {
      if (!p.isMe) return p;
    }
    return null;
  }

  bool get iAmHost => me?.isHost ?? false;

  /// Host may start once enough players joined and every guest is ready.
  bool get canStart =>
      players.length >= minPlayers &&
      players.where((p) => !p.isHost).every((p) => p.isReady);
}

@immutable
class MatchmakingTicket {
  const MatchmakingTicket({
    required this.status,
    this.ticketId,
    this.playerChannel,
    this.expiresAt,
    this.room,
  });

  factory MatchmakingTicket.fromJson(Object? body) {
    final j = unwrapBody(body);
    final room = j['room'];
    return MatchmakingTicket(
      status: _strOrNull(j['status']) ?? 'idle',
      ticketId: _strOrNull(j['ticket_id']),
      playerChannel: _strOrNull(j['player_channel']),
      expiresAt: DateTime.tryParse('${j['expires_at'] ?? ''}'),
      room: room is Map ? GameRoom.fromJson(room) : null,
    );
  }

  final String status;
  final String? ticketId;
  final String? playerChannel;
  final DateTime? expiresAt;
  final GameRoom? room;

  bool get isMatched => status == 'matched' && room != null;
  bool get isSearching => status == 'searching';
}

extension GameRoomMerge on GameRoom {
  /// Rebuilds [other] (a broadcast payload, which cannot know who is viewing)
  /// from this client's point of view.
  GameRoom adoptBroadcast(GameRoom other) {
    final meId = myProgressionId;
    return GameRoom(
      id: other.id == 0 ? id : other.id,
      code: other.code.isEmpty ? code : other.code,
      gameType: other.gameType,
      mode: other.mode,
      isRanked: other.isRanked,
      status: other.status,
      hostProgressionId: other.hostProgressionId,
      maxPlayers: other.maxPlayers,
      minPlayers: other.minPlayers,
      settings: other.settings,
      startedAt: other.startedAt ?? startedAt,
      wsChannel: wsChannel,
      myProgressionId: meId,
      players: [
        for (final p in other.players)
          GameRoomPlayer(
            progressionId: p.progressionId,
            displayName: p.displayName,
            level: p.level,
            rankTier: p.rankTier,
            eloRating: p.eloRating,
            mascotLoadout: p.mascotLoadout,
            seatNumber: p.seatNumber,
            isReady: p.isReady,
            isConnected: p.isConnected,
            score: p.score,
            isMe: meId != 0 && p.progressionId == meId,
            isHost: p.isHost || p.progressionId == other.hostProgressionId,
          ),
      ],
    );
  }

  GameRoom withStatus(String newStatus) => GameRoom(
    id: id,
    code: code,
    gameType: gameType,
    mode: mode,
    isRanked: isRanked,
    status: newStatus,
    hostProgressionId: hostProgressionId,
    maxPlayers: maxPlayers,
    minPlayers: minPlayers,
    settings: settings,
    startedAt: startedAt,
    wsChannel: wsChannel,
    myProgressionId: myProgressionId,
    players: players,
  );
}

/// Pre-join look at a room (`GET /rooms/{code}/preview`).
@immutable
class RoomPreview {
  const RoomPreview({
    required this.code,
    required this.gameType,
    required this.status,
    required this.isRanked,
    required this.playerCount,
    required this.maxPlayers,
    required this.minPlayers,
    required this.hostProgressionId,
    required this.hostName,
    required this.hostMascot,
    required this.canJoin,
    this.cannotJoinReason,
  });

  factory RoomPreview.fromJson(Object? body) {
    final j = unwrapBody(body);
    final host = _map(j['host']) ?? const <String, dynamic>{};
    return RoomPreview(
      code: '${j['code'] ?? ''}'.toUpperCase(),
      gameType: _strOrNull(j['game_type']) ?? MultiplayerGame.posterSnipe1v1,
      status: _strOrNull(j['status']) ?? RoomStatus.waiting,
      isRanked: _bool(j['is_ranked']),
      playerCount: _int(j['player_count']),
      maxPlayers: _int(j['max_players']).clamp(1, 16),
      minPlayers: _int(j['min_players']).clamp(1, 16),
      hostProgressionId: _int(host['progression_id'] ?? host['id']),
      hostName: _strOrNull(host['display_name']) ?? 'Host',
      hostMascot: MascotLoadout.fromJson(
        _map(host['mascot'] ?? host['mascot_loadout']),
      ),
      canJoin: _bool(j['can_join']),
      cannotJoinReason: _strOrNull(j['cannot_join_reason']),
    );
  }

  final String code;
  final String gameType;
  final String status;
  final bool isRanked;
  final int playerCount;
  final int maxPlayers;
  final int minPlayers;
  final int hostProgressionId;
  final String hostName;
  final MascotLoadout hostMascot;
  final bool canJoin;
  final String? cannotJoinReason;

  /// Plain-language reason the room cannot be joined.
  String get blockedMessage {
    final r = (cannotJoinReason ?? '').toLowerCase();
    if (r.contains('full') || playerCount >= maxPlayers) {
      return 'Room is full';
    }
    if (r.contains('start') ||
        r.contains('progress') ||
        r.contains('live') ||
        RoomStatus.isLive(status)) {
      return 'Match already started';
    }
    return 'Room is closed';
  }
}

/// `room.rematch_offered` payload.
@immutable
class RematchOffer {
  const RematchOffer({
    required this.oldRoomCode,
    required this.rematchRoomCode,
    required this.offeredByProgressionId,
    required this.offeredByName,
    required this.gameType,
  });

  factory RematchOffer.fromJson(Object? body) {
    final j = unwrapBody(body);
    final inner = _map(j['rematch']) ?? j;
    return RematchOffer(
      oldRoomCode: '${inner['old_room_code'] ?? ''}'.toUpperCase(),
      rematchRoomCode: '${inner['rematch_room_code'] ?? ''}'.toUpperCase(),
      offeredByProgressionId: _int(inner['offered_by_progression_id']),
      offeredByName: _strOrNull(inner['offered_by_name']) ?? 'Your opponent',
      gameType: _strOrNull(inner['game_type']) ?? '',
    );
  }

  final String oldRoomCode;
  final String rematchRoomCode;
  final int offeredByProgressionId;
  final String offeredByName;
  final String gameType;
}

/// `POST /rooms/{code}/rematch` response.
@immutable
class RematchResponse {
  const RematchResponse({required this.rematchRoom, required this.created});

  factory RematchResponse.fromJson(Object? body) {
    final j = unwrapBody(body);
    return RematchResponse(
      rematchRoom: GameRoom.fromJson(j['rematch_room'] ?? j['room']),
      created: _bool(j['created']),
    );
  }

  final GameRoom rematchRoom;
  final bool created;
}
