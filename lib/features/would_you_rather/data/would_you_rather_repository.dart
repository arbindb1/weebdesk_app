import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../domain/dilemma.dart';
import 'mock_dilemmas.dart';

/// Expected API shapes:
/// - GET  `{"data": [{"id", "option_a", "option_b", "percent_a"}]}`
/// - POST `{"dilemma_id", "choice": "a"|"b"}` -> `{"data": {"percent_a"}}`
class WouldYouRatherRepository {
  const WouldYouRatherRepository(this._dio);

  static const String _path = '/api/v1/arcade/would-you-rather';

  final Dio _dio;

  Future<DilemmaDeck> fetchDeck() async {
    try {
      final response = await _dio
          .get<Map<String, dynamic>>(_path)
          .timeout(const Duration(seconds: 3));
      final dilemmas = [
        for (final item in response.data!['data'] as List)
          Dilemma.fromJson(item as Map<String, dynamic>),
      ];
      if (dilemmas.isNotEmpty) return DilemmaDeck(dilemmas);
    } catch (_) {
      // Offline or malformed: play the bundled deck.
    }
    return const DilemmaDeck(mockDilemmas, isMock: true);
  }

  /// Returns the updated percent for option A, or the cached one on failure.
  Future<int> vote(Dilemma dilemma, DilemmaChoice choice) async {
    try {
      final response = await _dio
          .post<Map<String, dynamic>>(
            '$_path/vote',
            data: {'dilemma_id': dilemma.id, 'choice': choice.name},
          )
          .timeout(const Duration(seconds: 2));
      final data = response.data!['data'] as Map<String, dynamic>;
      return (data['percent_a'] as num).round();
    } catch (_) {
      return dilemma.percentA;
    }
  }
}

final wouldYouRatherRepositoryProvider = Provider<WouldYouRatherRepository>(
  (ref) => WouldYouRatherRepository(ref.watch(dioClientProvider)),
);

final dilemmaDeckProvider = FutureProvider.autoDispose<DilemmaDeck>(
  (ref) => ref.watch(wouldYouRatherRepositoryProvider).fetchDeck(),
);
