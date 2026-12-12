import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../domain/guess_who_models.dart';
import 'guess_who_bot_pool.dart';

class GuessWhoApiException implements Exception {
  const GuessWhoApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

bool? _bool(Object? v) {
  if (v == null) return null;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v.toString().toLowerCase();
  if (s == 'yes' || s == 'true' || s == '1') return true;
  if (s == 'no' || s == 'false' || s == '0') return false;
  return null;
}

int? _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v');

GwRoom parseRoom(Map<String, dynamic> j) {
  final players = (j['players'] as Map?) ?? const {};
  Map p(String s) => (players[s] as Map?) ?? const {};
  final secrets = (j['secrets'] as Map?) ?? const {};
  return GwRoom(
    code: '${j['code'] ?? ''}',
    status: '${j['status'] ?? ''}',
    you: j['you'] as String?,
    p1Name: p('p1')['name'] as String?,
    p2Name: p('p2')['name'] as String?,
    p1Picked: _bool(p('p1')['has_picked']) ?? false,
    p2Picked: _bool(p('p2')['has_picked']) ?? false,
    board: [
      for (final c in (j['board'] as List? ?? const []))
        if (c is Map)
          GwCharacter(
            id: _int(c['id']) ?? 0,
            name: '${c['name'] ?? '?'}',
            anime: '${c['anime_title'] ?? ''}',
            imageUrl: '${c['image_url'] ?? ''}',
          ).withTraits(guessWhoTraitsForName('${c['name'] ?? ''}') ?? const {}),
    ],
    yourSecretId: _int(j['your_secret_id']),
    isYourTurn: _bool(j['is_your_turn']) ?? false,
    history: [
      for (final e in (j['history'] as List? ?? const []))
        if (e is Map)
          GwHistoryEntry(
            actor: '${e['actor']}',
            type: '${e['type']}',
            traitKey: e['trait_key'] as String?,
            answer: _bool(e['answer']),
            characterId: _int(e['character_id']),
            correct: _bool(e['correct']),
          ),
    ],
    winner: j['winner'] as String?,
    secretP1: _int(secrets['p1']),
    secretP2: _int(secrets['p2']),
  );
}

class GuessWhoApi {
  const GuessWhoApi(this._dio);
  final Dio _dio;

  static const _base = '/api/v1/arcade/guess-who/rooms';

  Future<GwRoom> create(String name) =>
      _send('POST', _base, {'player_name': name, 'vs_bot': false});
  Future<GwRoom> join(String code, String name) =>
      _send('POST', '$_base/$code/join', {'player_name': name});
  Future<GwRoom> fetch(String code) => _send('GET', '$_base/$code');
  Future<GwRoom> pick(String code, int id) =>
      _send('POST', '$_base/$code/pick', {'character_id': id});
  Future<GwRoom> ask(String code, String traitKey) =>
      _send('POST', '$_base/$code/ask', {'trait_key': traitKey});
  Future<GwRoom> guess(String code, int id) =>
      _send('POST', '$_base/$code/guess', {'character_id': id});

  Future<GwRoom> _send(String method, String path, [Object? body]) async {
    try {
      final res = await _dio.request<Map<String, dynamic>>(
        path,
        data: body,
        options: Options(method: method),
      );
      final json = res.data ?? const {};
      final data = json['data'];
      return parseRoom(data is Map<String, dynamic> ? data : json);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw GuessWhoApiException(
        msg is Map && msg['message'] is String
            ? msg['message'] as String
            : 'Server unreachable. Try Play vs Rival Bot.',
      );
    }
  }
}

final guessWhoApiProvider = Provider<GuessWhoApi>(
  (ref) => GuessWhoApi(ref.watch(dioClientProvider)),
);
