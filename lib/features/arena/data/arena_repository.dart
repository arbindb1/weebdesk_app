import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/arena_contender.dart';
import '../domain/arena_match.dart';

/// `next-round` answers with either more matchups or the champion.
typedef ArenaAdvance = ({List<ArenaMatch> matches, ArenaContender? champion});

/// 1v1 Arena API. `X-Guest-UUID` is attached by [dioClientProvider].
class ArenaRepository {
  ArenaRepository(this._dio);

  static const String _base = '/api/v1/arcade/arena';
  static const String bracketPath = '$_base/bracket';
  static const String votePath = '$_base/vote';
  static const String nextRoundPath = '$_base/next-round';
  static const int bracketSize = 8;

  final Dio _dio;

  Future<List<ArenaMatch>> fetchBracket() async {
    final response = await _dio.get<Json>(
      bracketPath,
      queryParameters: {'size': bracketSize},
    );
    return _matches(dataObject(response.data));
  }

  /// Returns the id the crowd favors in [match].
  Future<int> vote(ArenaMatch match, int pickedId) async {
    final response = await _dio.post<Json>(
      votePath,
      data: {
        'left_id': match.left.id,
        'right_id': match.right.id,
        'picked_id': pickedId,
      },
    );
    return jsonInt(dataObject(response.data)['winner_id']);
  }

  Future<ArenaAdvance> nextRound(List<int> winnerIds) async {
    final response = await _dio.post<Json>(
      nextRoundPath,
      data: {'winner_ids': winnerIds},
    );
    final data = dataObject(response.data);
    final champion = data['champion'];
    return champion == null
        ? (matches: _matches(data), champion: null)
        : (
            matches: const <ArenaMatch>[],
            champion: ArenaContender.fromJson(champion as Json),
          );
  }

  List<ArenaMatch> _matches(Json data) => [
    for (final pair in data['pairs'] as List) ArenaMatch.fromJson(pair as Json),
  ];
}

final arenaRepositoryProvider = Provider<ArenaRepository>((ref) {
  return ArenaRepository(ref.watch(dioClientProvider));
});
