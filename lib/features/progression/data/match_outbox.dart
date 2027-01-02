import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../../core/storage/hive_boxes.dart';

/// A finished match waiting to be sent: the endpoint and its request body.
typedef QueuedMatch = ({String path, Map<String, dynamic> body});

/// Finished matches that never reached the server, oldest first. Each body
/// carries its idempotency key, so sending one twice cannot pay twice.
class MatchOutbox {
  const MatchOutbox();

  static const String _key = 'match_outbox';

  /// Oldest entries are dropped beyond this.
  static const int cap = 50;

  Box<String>? get _box => Hive.isBoxOpen(HiveBoxes.identity)
      ? Hive.box<String>(HiveBoxes.identity)
      : null;

  /// No answer, throttled or a server fault: the same request may work later.
  static bool shouldRetry(Object error) {
    if (error is! DioException) return false;
    final status = error.response?.statusCode;
    return status == null || status == 429 || status >= 500;
  }

  List<QueuedMatch> pending() {
    final raw = _box?.get(_key);
    if (raw == null) return const [];
    try {
      return [
        for (final e in jsonDecode(raw) as List)
          (
            path: (e as Map)['path'] as String,
            body: Map<String, dynamic>.from(e['body'] as Map),
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> add(String path, Map<String, dynamic> body) async {
    final key = body['idempotency_key'];
    final all = [
      ...pending().where((m) => m.body['idempotency_key'] != key),
      (path: path, body: body),
    ];
    await _save(all.length > cap ? all.sublist(all.length - cap) : all);
  }

  Future<void> remove(Object? idempotencyKey) => _save([
    ...pending().where((m) => m.body['idempotency_key'] != idempotencyKey),
  ]);

  Future<void> _save(List<QueuedMatch> matches) async => matches.isEmpty
      ? await _box?.delete(_key)
      : await _box?.put(
          _key,
          jsonEncode([
            for (final m in matches) {'path': m.path, 'body': m.body},
          ]),
        );
}

final matchOutboxProvider = Provider<MatchOutbox>((ref) => const MatchOutbox());
