import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../domain/kbc_trio.dart';
import 'kbc_mock_trios.dart';

class KbcRepository {
  const KbcRepository(this._dio);

  static const String _path = '/api/v1/arcade/keep-bench-cut';

  /// Short enough that an offline player is not left staring at a spinner.
  static const Duration _timeout = Duration(seconds: 3);

  final Dio _dio;

  /// Never throws: falls back to the bundled trio at [mockIndex].
  Future<KbcTrio> fetchTrio({String? after, required int mockIndex}) async {
    try {
      final response = await _dio
          .get<Map<String, dynamic>>(
            _path,
            queryParameters: {'after': ?after},
          )
          .timeout(_timeout);
      return KbcTrio.fromJson(_unwrap(response.data!));
    } catch (_) {
      return kbcMockTrios[mockIndex % kbcMockTrios.length];
    }
  }

  /// Returns the updated global splits, or null if they could not be fetched.
  Future<Map<String, RoleSplit>?> vote(
    KbcTrio trio,
    Map<KbcRole, String> picks,
  ) async {
    if (trio.isSample) return null;
    try {
      final response = await _dio
          .post<Map<String, dynamic>>(
            '$_path/vote',
            data: {
              'trio_id': trio.id,
              for (final MapEntry(:key, :value) in picks.entries)
                key.name: value,
            },
          )
          .timeout(_timeout);
      final results =
          _unwrap(response.data!)['results'] as Map<String, dynamic>;
      return {
        for (final c in trio.characters)
          c.id: RoleSplit.fromJson(results[c.id] as Map<String, dynamic>),
      };
    } catch (_) {
      return null;
    }
  }

  /// Accepts both bare bodies and Laravel's `{"data": ...}` wrapper.
  Map<String, dynamic> _unwrap(Map<String, dynamic> body) =>
      body['data'] as Map<String, dynamic>? ?? body;
}

final kbcRepositoryProvider = Provider<KbcRepository>(
  (ref) => KbcRepository(ref.watch(dioClientProvider)),
);
