import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:weebdesk_app/core/network/dio_client.dart';
import 'package:weebdesk_app/core/network/token_store.dart';

class MemoryTokenStore extends TokenStore {
  MemoryTokenStore([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String token) async => this.token = token;

  @override
  Future<void> delete() async => token = null;
}

typedef Json = Map<String, dynamic>;

const Json kUser = {'id': 7, 'name': 'otaku99', 'email': 'o@example.com'};

Json tierListJson({
  int id = 1,
  String title = 'Best of the season',
  int authorId = 2,
  int upvotes = 5,
  int comments = 0,
  List<Json> items = const [
    {'tier': 'S', 'anime_id': 101},
  ],
}) => {
  'id': id,
  'title': title,
  'description': 'A very opinionated ranking of everything.',
  'items': items,
  'upvotes_count': upvotes,
  'downvotes_count': 0,
  'score': upvotes,
  'comments_count': comments,
  'user': {'id': authorId, 'name': 'senpai_with_a_rather_long_username'},
  'created_at': '2026-11-28T10:00:00.000000Z',
};

Json commentJson({
  int id = 11,
  int? parentId,
  String body = 'Hot take.',
  int authorId = 2,
  List<Json>? replies,
}) => {
  'id': id,
  'parent_id': parentId,
  'body': body,
  'upvotes_count': 3,
  'downvotes_count': 0,
  'user': {'id': authorId, 'name': 'binge_watcher'},
  'replies': ?replies,
  'created_at': '2026-11-28T11:00:00.000000Z',
};

/// Stands in for the Laravel API at the transport layer, so the real Dio
/// client, interceptors and repositories all run.
class FakeApi implements HttpClientAdapter {
  FakeApi({List<Json>? tierLists, List<Json>? comments})
    : tierLists = tierLists ?? [tierListJson()],
      comments = comments ?? [];

  final List<Json> tierLists;
  final List<Json> comments;
  final List<RequestOptions> requests = [];

  /// Forces a status for a "METHOD /path" key.
  final Map<String, int> failures = {};

  final MemoryTokenStore tokens = MemoryTokenStore();

  List<Override> get overrides => [
    tokenStoreProvider.overrideWithValue(tokens),
    httpClientAdapterProvider.overrideWithValue(this),
  ];

  List<String> get calls => [for (final r in requests) '${r.method} ${r.path}'];

  RequestOptions request(String call) =>
      requests.lastWhere((r) => '${r.method} ${r.path}' == call);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final key = '${options.method} ${options.path}';
    final failure = failures[key];
    if (failure != null) return _json({'message': 'Nope.'}, failure);

    final path = options.path.replaceFirst('/api/v1/', '').split('/');
    final body = options.data as Json?;

    switch ((options.method, path)) {
      case ('POST', ['auth', 'login' || 'register']):
        return _json({'user': kUser, 'token': 'secret-token'});
      case ('POST', ['auth', 'logout']):
        return _json(null, 204);
      case ('GET', ['arcade', 'arena', 'bracket']):
        return _json({
          'data': {
            'pairs': [
              for (var i = 0; i < 8; i++)
                {
                  'left': {'id': 101 + i * 2, 'title': 'Anime ${101 + i * 2}'},
                  'right': {'id': 102 + i * 2, 'title': 'Anime ${102 + i * 2}'},
                },
            ],
          },
        });
      case ('GET', ['tier-lists']):
        return _json({
          'data': tierLists,
          'meta': {'current_page': 1, 'last_page': 1},
        });
      case ('POST', ['tier-lists']):
        final created = {
          ...tierListJson(id: 50, authorId: 7, upvotes: 0),
          ...body!,
        };
        tierLists.insert(0, created);
        return _json({'data': created}, 201);
      case ('GET', ['tier-lists', final id]):
        return _json({'data': _list(id)});
      case ('PUT', ['tier-lists', final id]):
        _list(id).addAll(body!);
        return _json({'data': _list(id)});
      case ('DELETE', ['tier-lists', final id]):
        tierLists.removeWhere((t) => '${t['id']}' == id);
        return _json(null, 204);
      case ('GET', ['tier-lists', _, 'comments']):
        return _json({'data': comments});
      case ('POST', ['tier-lists', _, 'comments']):
        return _json({
          'data': commentJson(
            id: 90 + requests.length,
            parentId: body!['parent_id'] as int?,
            body: body['body'] as String,
            authorId: 7,
          ),
        }, 201);
      case ('PUT', ['comments', final id]):
        return _json({
          'data': commentJson(
            id: int.parse(id),
            body: body!['body'] as String,
            authorId: 7,
          ),
        });
      case ('DELETE', ['comments', _]):
        return _json(null, 204);
      case ('POST', ['tier-lists' || 'comments', _, 'votes']):
        return _json({
          'data': {'value': 1, 'upvotes_count': 6, 'downvotes_count': 0},
        });
      default:
        return _json({'message': 'Unhandled $key'}, 404);
    }
  }

  Json _list(String id) => tierLists.firstWhere((t) => '${t['id']}' == id);

  ResponseBody _json(Object? body, [int status = 200]) {
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
