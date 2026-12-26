import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/multiplayer_models.dart';

/// Anime Fibbage party endpoints. Calls return the unwrapped payload, which
/// may carry `server_now` for clock sync.
class AnimeFibbageRepository {
  const AnimeFibbageRepository(this._dio);

  final Dio _dio;

  static String _base(String code) => '/api/v1/multiplayer/rooms/$code/fibbage';

  Future<Map<String, dynamic>> fetchFibbageState(String code) async =>
      unwrapBody((await _dio.get<Object?>('${_base(code)}/state')).data);

  Future<Map<String, dynamic>> submitFibbageLie(
    String code, {
    required int roundIndex,
    required String lieText,
  }) async => unwrapBody(
    (await _dio.post<Object?>(
      '${_base(code)}/lie',
      data: {'round_index': roundIndex, 'lie_text': lieText},
    )).data,
  );

  Future<Map<String, dynamic>> submitFibbageVote(
    String code, {
    required int roundIndex,
    required String choiceId,
  }) async => unwrapBody(
    (await _dio.post<Object?>(
      '${_base(code)}/vote',
      data: {'round_index': roundIndex, 'choice_id': choiceId},
    )).data,
  );

  Future<Map<String, dynamic>> tickFibbage(String code) async =>
      unwrapBody((await _dio.post<Object?>('${_base(code)}/tick')).data);

  Future<void> leaveFibbage(String code) async {
    await _dio.post<Object?>('${_base(code)}/leave');
  }
}

final animeFibbageRepositoryProvider = Provider<AnimeFibbageRepository>(
  (ref) => AnimeFibbageRepository(ref.watch(dioClientProvider)),
);
