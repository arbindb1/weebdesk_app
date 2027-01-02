import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:weebdesk_app/features/daily_drop/data/clip_player.dart';
import 'package:weebdesk_app/features/daily_drop/domain/daily_drop_puzzle.dart';

typedef Json = Map<String, dynamic>;

Json puzzleJson({int maxGuesses = 6, Object? answer}) => {
  'id': 'p-42',
  'number': 42,
  'max_guesses': maxGuesses,
  // Deliberately out of order: the client sorts by duration.
  'clips': [
    {'url': 'https://cdn.test/4s.mp3', 'duration_ms': 4000},
    {'url': 'https://cdn.test/1s.mp3', 'duration_ms': 1000},
    {'url': 'https://cdn.test/2s.mp3', 'duration_ms': 2000},
  ],
  'clues': [
    {'type': 'metadata', 'label': 'Studio', 'value': 'Bones'},
    {'type': 'silhouette', 'label': 'Silhouette'}, // no image -> metadata
    {'type': 'metadata', 'label': 'Year', 'value': '2009'},
  ],
  'answer': answer,
};

DailyDropPuzzle testPuzzle({int maxGuesses = 6}) =>
    DailyDropPuzzle.fromJson(puzzleJson(maxGuesses: maxGuesses));

class FakeClipPlayer implements ClipPlayer {
  FakeClipPlayer({this.failLoad = false, this.gate});

  bool failLoad;
  final Completer<void>? gate;
  final _audible = StreamController<bool>.broadcast();

  String? url;
  Duration? end;
  int loads = 0;
  int replays = 0;
  int pauses = 0;
  bool disposed = false;

  bool get hasListener => _audible.hasListener;

  @override
  Future<void> load(String url, {Duration? end}) async {
    loads++;
    this.url = url;
    this.end = end;
    await gate?.future;
    if (failLoad) throw Exception('load failed');
  }

  @override
  void replay() {
    replays++;
    _audible.add(true);
  }

  @override
  Future<void> pause() async {
    pauses++;
    if (!_audible.isClosed) _audible.add(false);
  }

  @override
  Stream<bool> get audibleStream => _audible.stream;

  @override
  Future<void> dispose() async {
    disposed = true;
    await _audible.close();
  }
}

/// Records every player the provider creates.
class FakePlayerFactory {
  FakePlayerFactory({this.failFirstLoad = false, this.gate});

  final bool failFirstLoad;
  final Completer<void>? gate;
  final players = <FakeClipPlayer>[];

  ClipPlayer call() {
    final p = FakeClipPlayer(
      failLoad: failFirstLoad && players.isEmpty,
      gate: gate,
    );
    players.add(p);
    return p;
  }
}

/// Transport-level stand-in for the Daily Drop endpoints.
class FakeDailyDropApi implements HttpClientAdapter {
  FakeDailyDropApi({this.answerTitle = 'Fullmetal Alchemist: Brotherhood'});

  final String answerTitle;
  final requests = <RequestOptions>[];
  int? guessFailure;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final key = '${options.method} ${options.path}';
    switch (key) {
      case 'GET /api/v1/arcade/daily-drop':
        return _json({'data': puzzleJson()});
      case 'POST /api/v1/arcade/daily-drop/guess':
        if (guessFailure != null) {
          return _json({'message': 'Nope'}, guessFailure!);
        }
        final body = options.data as Json;
        final correct =
            (body['guess'] as String).toLowerCase() ==
            answerTitle.toLowerCase();
        final last = body['attempt'] == 6;
        return _json({
          'data': {
            'correct': correct,
            if (correct || last) 'answer': {'title': answerTitle},
          },
        });
      default:
        return _json({'message': 'Unhandled $key'}, 404);
    }
  }

  ResponseBody _json(Object body, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}
