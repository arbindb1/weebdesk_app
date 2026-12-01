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
          .get<Map<String, dynamic>>(_path)
          .timeout(_timeout);
      return KbcTrio.fromJson(_pickTrio(response.data!, after));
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
                '${key.name}_id': int.tryParse(value) ?? value,
            },
          )
          .timeout(_timeout);
      final rows = (_unwrap(response.data!)['characters'] as List)
          .cast<Map<String, dynamic>>();
      final byId = {for (final r in rows) '${r['id']}': r};
      return {
        for (final c in trio.characters) c.id: RoleSplit.fromJson(byId[c.id]!),
      };
    } catch (_) {
      return null;
    }
  }

  /// The API deals a batch; take the first trio that was not just played.
  Map<String, dynamic> _pickTrio(Map<String, dynamic> body, String? after) {
    final batch = (body['data'] as List).cast<Map<String, dynamic>>();
    return batch.firstWhere(
      (t) => '${t['id']}' != after,
      orElse: () => batch.first,
    );
  }

  /// Accepts both bare bodies and Laravel's `{"data": ...}` wrapper.
  Map<String, dynamic> _unwrap(Map<String, dynamic> body) =>
      body['data'] as Map<String, dynamic>? ?? body;
}

final kbcRepositoryProvider = Provider<KbcRepository>(
  (ref) => KbcRepository(ref.watch(dioClientProvider)),
);
