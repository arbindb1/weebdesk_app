import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../domain/multiplayer_models.dart';

class MultiplayerRepository {
  const MultiplayerRepository(this._dio);

  final Dio _dio;

  static const String _base = '/api/v1/multiplayer';

  /// Returns the Pusher `auth` string for a private channel.
  Future<String> authorizeChannel({
    required String socketId,
    required String channelName,
  }) async {
    final res = await _dio.post<Object?>(
      '$_base/broadcast-auth',
      data: {'socket_id': socketId, 'channel_name': channelName},
    );
    final body = res.data;
    final auth = body is Map ? body['auth'] : null;
    if (auth is! String || auth.isEmpty) {
      throw const FormatException('broadcast-auth returned no auth token');
    }
    return auth;
  }

  Future<GameRoom> createRoom({
    required String gameType,
    required String mode,
    bool isRanked = false,
    int? maxPlayers,
    Map<String, dynamic>? settings,
  }) async {
    final res = await _dio.post<Object?>(
      '$_base/rooms',
      data: {
        'game_type': gameType,
        'mode': mode,
        'is_ranked': isRanked,
        'max_players': ?maxPlayers,
        'settings': ?settings,
      },
    );
    return GameRoom.fromJson(res.data);
  }

  Future<GameRoom> getRoom(String code) async =>
      GameRoom.fromJson((await _dio.get<Object?>('$_base/rooms/$code')).data);

  Future<GameRoom> joinRoom(String code) async => GameRoom.fromJson(
    (await _dio.post<Object?>('$_base/rooms/$code/join')).data,
  );

  Future<GameRoom> setReady(String code, bool isReady) async =>
      GameRoom.fromJson(
        (await _dio.post<Object?>(
          '$_base/rooms/$code/ready',
          data: {'is_ready': isReady},
        )).data,
      );

  Future<void> leaveRoom(String code) async {
    await _dio.post<Object?>('$_base/rooms/$code/leave');
  }

  Future<GameRoom> startRoom(String code) async => GameRoom.fromJson(
    (await _dio.post<Object?>('$_base/rooms/$code/start')).data,
  );

  /// The room this player is still seated in, or null.
  Future<GameRoom?> fetchActiveRoom() async {
    try {
      final res = await _dio.get<Object?>('$_base/active-room');
      final body = res.data;
      if (body is! Map) return null;
      final raw = body['room'] ?? body['data'];
      if (raw is! Map || raw['code'] == null) return null;
      return GameRoom.fromJson(raw);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 404 || code == 204) return null;
      rethrow;
    }
  }

  Future<RoomPreview> fetchRoomPreview(String code) async =>
      RoomPreview.fromJson(
        (await _dio.get<Object?>('$_base/rooms/$code/preview')).data,
      );

  Future<RematchResponse> requestRematch(String code) async =>
      RematchResponse.fromJson(
        (await _dio.post<Object?>('$_base/rooms/$code/rematch')).data,
      );

  Future<GameRoom> kickPlayer(
    String code, {
    required int progressionId,
  }) async => GameRoom.fromJson(
    (await _dio.post<Object?>(
      '$_base/rooms/$code/kick',
      data: {'progression_id': progressionId},
    )).data,
  );

  Future<MatchmakingTicket> joinQueue({required String gameType}) async =>
      MatchmakingTicket.fromJson(
        (await _dio.post<Object?>(
          '$_base/queue/join',
          data: {'game_type': gameType},
        )).data,
      );

  Future<void> leaveQueue() async {
    await _dio.delete<Object?>('$_base/queue/leave');
  }

  Future<MatchmakingTicket> getQueueStatus() async =>
      MatchmakingTicket.fromJson(
        (await _dio.get<Object?>('$_base/queue/status')).data,
      );
}

final multiplayerRepositoryProvider = Provider<MultiplayerRepository>(
  (ref) => MultiplayerRepository(ref.watch(dioClientProvider)),
);
