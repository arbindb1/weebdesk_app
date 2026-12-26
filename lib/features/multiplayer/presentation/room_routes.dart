import '../domain/multiplayer_models.dart';

String multiplayerRoomPath(String code) => '/arcade/multiplayer/room/$code';
String multiplayerMatchPath(String code) => '/arcade/multiplayer/match/$code';
String multiplayerQueuePath(String game) =>
    '/arcade/multiplayer/queue?game=$game';

/// Where a player belongs for [room]: the lobby while waiting, otherwise the
/// live arena (`MatchArenaScreen` picks the screen for every game type).
String routeForRoom(GameRoom room) => room.status == RoomStatus.waiting
    ? multiplayerRoomPath(room.code)
    : multiplayerMatchPath(room.code);
