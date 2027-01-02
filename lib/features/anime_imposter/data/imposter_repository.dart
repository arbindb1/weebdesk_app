import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/imposter_models.dart';
import 'imposter_characters.dart';

/// `/api/v1/arcade/imposter/*`. Every room call returns the caller's view of
/// the room (see [ImposterRoom.fromJson]).
class ImposterRepository {
  ImposterRepository(this._dio, {Random? random})
    : _random = random ?? Random();

  static const String base = '/api/v1/arcade/imposter';

  final Dio _dio;
  final Random _random;

  Future<ImposterRoom> _room(Future<Response<Object?>> req) async =>
      ImposterRoom.fromJson(dataObject((await req).data));

  Future<ImposterRoom> create({
    required String nickname,
    required int clueRounds,
    required bool hint,
  }) => _room(
    _dio.post<Object?>(
      '$base/rooms',
      data: {
        'player_name': nickname.trim(),
        'clue_cycles': clueRounds,
        'imposter_hint_enabled': hint,
      },
    ),
  );

  Future<ImposterRoom> join({required String code, required String nickname}) =>
      _room(
        _dio.post<Object?>(
          '$base/rooms/$code/join',
          data: {'player_name': nickname.trim()},
        ),
      );

  Future<ImposterRoom> poll(String code) =>
      _room(_dio.get<Object?>('$base/rooms/$code'));

  Future<ImposterRoom> start(String code) =>
      _room(_dio.post<Object?>('$base/rooms/$code/start'));

  Future<ImposterRoom> clue(String code, String word) => _room(
    _dio.post<Object?>('$base/rooms/$code/clue', data: {'word': word}),
  );

  Future<ImposterRoom> vote(String code, int targetId) => _room(
    _dio.post<Object?>('$base/rooms/$code/vote', data: {'target_id': targetId}),
  );

  Future<ImposterRoom> nextRound(String code) =>
      _room(_dio.post<Object?>('$base/rooms/$code/next'));

  Future<void> leave(String code) async {
    try {
      await _dio.post<Object?>('$base/rooms/$code/leave');
    } on DioException {
      // Leaving is best effort.
    }
  }

  /// Secret character for Pass the Phone. Falls back to the local pool when
  /// offline so the mode always works.
  Future<ImposterCharacter> randomCharacter({String? exclude}) async {
    try {
      final res = await _dio.get<Object?>('$base/characters/random');
      final c = ImposterCharacter.fromJson(dataObject(res.data));
      if (c.name != exclude && c.name != '???') return c;
    } on Object {
      // Offline or the endpoint is not deployed yet.
    }
    return randomLocalCharacter(_random, exclude: exclude);
  }
}

final imposterRepositoryProvider = Provider<ImposterRepository>(
  (ref) => ImposterRepository(ref.watch(dioClientProvider)),
);
