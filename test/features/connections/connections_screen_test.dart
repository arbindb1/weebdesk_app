import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/network/dio_client.dart';
import 'package:weebdesk_app/core/network/token_store.dart';
import 'package:weebdesk_app/core/sharing/image_saver.dart';
import 'package:weebdesk_app/core/sharing/image_sharer.dart';
import 'package:weebdesk_app/core/sharing/share_card_frame.dart';
import 'package:weebdesk_app/core/sharing/share_card_renderer.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state_controller.dart';
import 'package:weebdesk_app/core/storage/arcade_state/date_key.dart';
import 'package:weebdesk_app/features/connections/application/connections_controller.dart';
import 'package:weebdesk_app/features/connections/data/connections_mock_deck.dart';
import 'package:weebdesk_app/features/connections/domain/connections_board.dart';
import 'package:weebdesk_app/features/connections/domain/connections_puzzle.dart';
import 'package:weebdesk_app/features/connections/presentation/connections_screen.dart';
import 'package:weebdesk_app/features/connections/presentation/widgets/connections_share_card.dart';
import 'package:weebdesk_app/features/connections/presentation/widgets/one_away_toast.dart';

import '../../test_utils/fake_api.dart' show MemoryTokenStore;
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

const String _modeId = 'connections';

/// Server tiles: ints 1..16; groups are 1-4, 5-8, 9-12, 13-16.
const List<String> _serverTitles = [
  'Naruto', 'Bleach', 'One Piece', 'Black Clover', //
  'Monster', 'Erased', 'Another', 'Parasyte', //
  'Toradora!', 'Clannad', 'Nana', 'Horimiya', //
  'Akira', 'Paprika', 'Perfect Blue', 'Your Name',
];

/// Offline by default, so the bundled puzzle plays.
class _FakeApi implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  bool online = false;
  bool failGuess = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (!online) return _json({'message': 'Down'}, 503);
    switch ('${options.method} ${options.path}') {
      case 'GET /api/v1/arcade/connections':
        return _json({
          'data': {
            'id': 'cx-9',
            'number': 9,
            'tiles': [
              for (final (i, t) in _serverTitles.indexed)
                {'id': i + 1, 'title': t},
            ],
          },
        });
      case 'POST /api/v1/arcade/connections/guess':
        if (failGuess) return _json({'message': 'Down'}, 500);
        final ids = ((options.data as Map)['tile_ids'] as List).cast<int>();
        if (ids.every((id) => id <= 4)) {
          return _json({
            'data': {
              'correct': true,
              'group': {
                'category': 'Shonen Jump',
                'tier': 'yellow',
                'tile_ids': [1, 2, 3, 4],
              },
            },
          });
        }
        return _json({
          'data': {'correct': false, 'one_away': true},
        });
    }
    return _json({'message': 'Unhandled'}, 404);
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

class _FakeExport implements ShareCardRenderer, ImageSaver, ImageSharer {
  final cards = <Widget>[];
  final saved = <String>[];
  final shared = <String>[];

  @override
  Future<Uint8List> renderPng(
    BuildContext context,
    Widget card, {
    List<ImageProvider> precache = const [],
  }) async {
    cards.add(card);
    return Uint8List.fromList(const [1]);
  }

  @override
  Future<SaveImageResult> saveImage(
    Uint8List bytes, {
    required String name,
  }) async {
    saved.add(name);
    return SaveImageResult.saved;
  }

  @override
  Future<void> shareImage(
    Uint8List bytes, {
    required String fileName,
    Rect? origin,
  }) async => shared.add(fileName);
}

/// Four distinct wrong guesses that are never "one away".
List<List<String>> twoTwoGuesses(ConnectionsPuzzle p) {
  final g = p.groups!.map((g) => g.tileIds).toList();
  return [
    [g[0][0], g[0][1], g[1][0], g[1][1]],
    [g[0][0], g[0][1], g[1][2], g[1][3]],
    [g[0][2], g[0][3], g[1][0], g[1][1]],
    [g[0][2], g[0][3], g[2][0], g[2][1]],
  ];
}

void main() {
  group('domain', () {
    test('every bundled puzzle: 16 distinct tiles, tiers yellow..purple', () {
      for (var i = 0; i < ConnectionsMockDeck.puzzles.length; i++) {
        final p = ConnectionsMockDeck.puzzleAt(i);
        expect(p.tiles, hasLength(16), reason: 'puzzle $i');
        expect(p.tiles.map((t) => t.title).toSet(), hasLength(16));
        expect(p.groups!.map((g) => g.tier), ConnectionsTier.values);
        final grouped = p.groups!.expand((g) => g.tileIds).toSet();
        expect(grouped, p.tiles.map((t) => t.id).toSet());
      }
    });

    test('daily puzzle is stable, shuffled, and changes daily', () {
      final a = ConnectionsMockDeck.puzzleFor('2026-11-29');
      final b = ConnectionsMockDeck.puzzleFor('2026-11-29');
      expect(a.tiles.map((t) => t.id), b.tiles.map((t) => t.id));
      expect(a.isOffline, isTrue);
      expect(
        ConnectionsMockDeck.puzzleFor('2026-11-30').groups!.first.category,
        isNot(a.groups!.first.category),
      );
      // Not dealt grouped: the first row is not one whole group.
      final firstRow = a.tiles.take(4).map((t) => t.id).toSet();
      expect(a.groups!.any((g) => g.matches(firstRow)), isFalse);
    });

    test('judge: correct, one away, and two-two miss', () {
      final p = ConnectionsMockDeck.puzzleAt(0);
      final g = p.groups!;
      final hit = ConnectionsMockDeck.judge(p, g[2].tileIds.toSet());
      expect(hit.correct, isTrue);
      expect(hit.group!.category, g[2].category);

      final close = ConnectionsMockDeck.judge(p, {
        ...g[0].tileIds.take(3),
        g[1].tileIds.first,
      });
      expect(close.correct, isFalse);
      expect(close.oneAway, isTrue);

      final miss = ConnectionsMockDeck.judge(p, twoTwoGuesses(p).first.toSet());
      expect(miss.oneAway, isFalse);
    });

    test('board: solve, mistakes, loss at four, repeats, share rows', () {
      final p = ConnectionsMockDeck.puzzleAt(0);
      final g = p.groups!;
      var board = ConnectionsBoard.start(p);
      board = board.withSolved(g[0], g[0].tileIds);
      expect(board.order, hasLength(12));
      expect(board.order.any(g[0].tileIds.contains), isFalse);

      final wrong = twoTwoGuesses(p);
      for (final w in wrong.take(3)) {
        board = board.withMistake(w);
      }
      expect(board.tried(wrong[1].reversed.toSet()), isTrue);
      expect(board.isFinished, isFalse);
      expect(board.mistakesLeft, 1);
      board = board.withMistake(wrong[3]);
      expect(board.lost, isTrue);
      expect(board.score, 0);

      final rows = board.shareRows(g);
      expect(rows, hasLength(5));
      expect(rows.first, everyElement(ConnectionsTier.yellow));
      expect(rows[1], [
        ConnectionsTier.yellow,
        ConnectionsTier.yellow,
        ConnectionsTier.green,
        ConnectionsTier.green,
      ]);
      // Unknown solution: wrong guesses render as unknown squares.
      expect(board.shareRows([g[0]])[1].sublist(2), [null, null]);

      var perfect = ConnectionsBoard.start(p);
      for (final grp in g) {
        perfect = perfect.withSolved(grp, grp.tileIds);
      }
      expect(perfect.won, isTrue);
      expect(perfect.score, 5);
    });

    test('server JSON: tiles as strings or maps; bad shapes rejected', () {
      final p = ConnectionsPuzzle.fromJson({
        'id': 3,
        'tiles': [
          ..._serverTitles.take(8),
          for (final (i, t) in _serverTitles.skip(8).indexed)
            {'id': 100 + i, 'name': t},
        ],
      });
      expect(p.tiles.first.id, 'Naruto');
      expect(p.tiles.last.apiId, 107);
      expect(p.maxMistakes, kConnectionsMistakes);
      expect(
        () => ConnectionsPuzzle.fromJson({
          'id': 1,
          'tiles': _serverTitles.take(15).toList(),
        }),
        throwsFormatException,
      );
      final r = ConnectionsGuessResult.fromJson({
        'correct': true,
        'group': {
          'category': 'X',
          'difficulty': 3,
          'tiles': [
            {'id': 1},
            {'id': 2},
            {'id': 3},
            {'id': 4},
          ],
        },
      });
      expect(r.group!.tier, ConnectionsTier.purple);
      expect(r.group!.tileIds, ['1', '2', '3', '4']);
      expect(
        () => ConnectionsGuessResult.fromJson({'correct': true}),
        throwsFormatException,
      );
    });
  });

  group('screen', () {
    setUp(initTestHive);
    tearDown(tearDownTestHive);

    var now = DateTime(2026, 11, 29, 10);
    late _FakeApi api;
    late _FakeExport export;
    late ProviderContainer container;

    setUp(() {
      now = DateTime(2026, 11, 29, 10);
      api = _FakeApi();
      export = _FakeExport();
    });

    /// A fresh container each call, as after an app restart.
    Widget app() {
      container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => now),
          httpClientAdapterProvider.overrideWithValue(api),
          tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
          shareCardRendererProvider.overrideWithValue(export),
          imageSaverProvider.overrideWithValue(export),
          imageSharerProvider.overrideWithValue(export),
          connectionsRandomProvider.overrideWithValue(Random(7)),
        ],
      );
      addTearDown(container.dispose);
      return UncontrolledProviderScope(
        key: UniqueKey(),
        container: container,
        child: MaterialApp(
          theme: ArcadeTheme.light,
          home: const ConnectionsScreen(),
        ),
      );
    }

    ArcadeState state() => container.read(arcadeStateControllerProvider);
    ConnectionsSession session() =>
        container.read(connectionsControllerProvider).requireValue;
    ConnectionsPuzzle puzzle() => ConnectionsMockDeck.puzzleFor(dateKeyOf(now));

    Future<void> tapTile(WidgetTester tester, String id) async {
      final tile = find.byKey(Key('connections-tile-$id'));
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pump();
    }

    Future<void> submit(WidgetTester tester, Iterable<String> ids) async {
      for (final id in ids) {
        await tapTile(tester, id);
      }
      await tester.tap(find.byKey(const Key('connections-submit')));
      await tester.pumpAndSettle();
    }

    Future<void> deselect(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('connections-deselect')));
      await tester.pump();
    }

    Future<void> scrollToShare(WidgetTester tester) async {
      await tester.scrollUntilVisible(
        find.byKey(const Key('connections-share')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
    }

    for (final (size, scale) in [
      (kDesignSize, 1.0),
      (kSmallSize, 1.0),
      (kSmallSize, 1.3),
    ]) {
      testWidgets('grid, controls, and result fit at $size x$scale', (
        tester,
      ) async {
        setScreen(tester, size, textScale: scale);
        await tester.pumpWidget(app());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final tile in puzzle().tiles) {
          expect(find.text(tile.title), findsOneWidget);
        }

        // Every tile fits a quarter of the width; controls stay on screen.
        final grid = tester.getRect(find.byKey(const Key('connections-grid')));
        expect(grid.right, lessThanOrEqualTo(size.width));
        if (scale == 1.0) expect(grid.bottom, lessThanOrEqualTo(size.height));
        final submitRect = tester.getRect(
          find.byKey(const Key('connections-submit')),
        );
        expect(submitRect.bottom, lessThanOrEqualTo(size.height));

        final groups = puzzle().groups!;
        await submit(tester, [
          ...groups[0].tileIds.take(3),
          groups[1].tileIds[0],
        ]);
        expect(tester.takeException(), isNull);
        await deselect(tester);
        for (final g in groups) {
          await submit(tester, g.tileIds);
          expect(tester.takeException(), isNull);
        }
        expect(
          find.byKey(const Key('connections-result-label')),
          findsOneWidget,
        );
        await scrollToShare(tester);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('select caps at four; deselect all and shuffle', (
      tester,
    ) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      final ids = puzzle().tiles.map((t) => t.id).toList();

      for (final id in ids.take(5)) {
        await tapTile(tester, id);
      }
      expect(session().selected, ids.take(4));
      await tapTile(tester, ids[1]);
      expect(session().selected, [ids[0], ids[2], ids[3]]);

      final before = session().board.order;
      await tester.tap(find.byKey(const Key('connections-shuffle')));
      await tester.pump();
      expect(session().board.order, isNot(before));
      expect(session().board.order.toSet(), before.toSet());
      expect(session().selected, hasLength(3));

      await deselect(tester);
      expect(session().selected, isEmpty);
      expect(state().bonus(_modeId).plays, 0);
    });

    testWidgets('one away: toast, pip lost, tiles shake, selection kept', (
      tester,
    ) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      final g = puzzle().groups!;
      final guess = [...g[3].tileIds.take(3), g[0].tileIds[0]];
      for (final id in guess) {
        await tapTile(tester, id);
      }
      await tester.tap(find.byKey(const Key('connections-submit')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('connections-toast')), findsOneWidget);
      expect(find.text('One away...'), findsOneWidget);
      // Mid-shake, the guessed tiles are offset.
      final shaking = tester.widget<Transform>(
        find
            .ancestor(
              of: find.byKey(Key('connections-tile-${guess.first}')),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(shaking.transform.getTranslation().x, isNot(0));

      await tester.pumpAndSettle();
      expect(find.byKey(const Key('connections-pip-3-off')), findsOneWidget);
      expect(session().selected, guess);
      expect(session().board.mistakesLeft, 3);

      await tester.pump(OneAwayToast.visibleFor);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('connections-toast')), findsNothing);

      // Resubmitting the same four is free.
      await tester.tap(find.byKey(const Key('connections-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Already guessed!'), findsOneWidget);
      expect(session().board.mistakesLeft, 3);
    });

    testWidgets('correct group collapses into a top banner', (tester) async {
      setScreen(tester, kSmallSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      final g = puzzle().groups![2];
      await submit(tester, g.tileIds);
      final banner = find.byKey(Key('connections-banner-${g.category}'));
      expect(banner, findsOneWidget);
      expect(
        tester.getRect(banner).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byKey(const Key('connections-grid'))).top,
        ),
      );
      for (final id in g.tileIds) {
        expect(find.byKey(Key('connections-tile-$id')), findsNothing);
      }
      expect(session().selected, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('four mistakes lose, reveal missed groups, record the day', (
      tester,
    ) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      for (final w in twoTwoGuesses(puzzle())) {
        await submit(tester, w);
        if (session().board.isFinished) break;
        await deselect(tester);
      }
      expect(find.text('OUT OF MISTAKES'), findsOneWidget);
      expect(find.text('MISSED'), findsNWidgets(4));
      for (final g in puzzle().groups!) {
        expect(
          find.byKey(Key('connections-banner-${g.category}')),
          findsOneWidget,
        );
      }
      final progress = state().bonus(_modeId);
      expect(progress.completedOn(now), isTrue);
      expect(progress.streak, 0);
      expect(progress.highScore, 0);
    });

    testWidgets('win saves streak, exports, stays done, resets next day', (
      tester,
    ) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      final groups = puzzle().groups!;
      await submit(tester, twoTwoGuesses(puzzle()).first);
      await deselect(tester);
      for (final g in groups.reversed) {
        await submit(tester, g.tileIds);
      }

      expect(find.text('ALL CONNECTED'), findsOneWidget);
      final progress = state().bonus(_modeId);
      expect(progress.completedOn(now), isTrue);
      expect(progress.streak, 1);
      expect(progress.highScore, 4);

      // Spoiler-free: no titles or categories on the card.
      final card = find.byKey(const Key('connections-share-card'));
      for (final g in groups) {
        expect(
          find.descendant(of: card, matching: find.text(g.category)),
          findsNothing,
        );
        for (final id in g.tileIds) {
          expect(
            find.descendant(
              of: card,
              matching: find.textContaining(puzzle().tile(id).title),
            ),
            findsNothing,
          );
        }
      }
      expect(
        find.descendant(of: card, matching: find.text('STREAK 1')),
        findsOneWidget,
      );

      await scrollToShare(tester);
      await tester.tap(find.byKey(const Key('connections-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('connections-share')));
      await tester.pumpAndSettle();
      expect(export.saved, ['connections_20261129']);
      expect(export.shared, ['connections_20261129.png']);
      final exported = export.cards.first as ConnectionsShareCard;
      expect(exported.rows, hasLength(5));
      expect(exported.rows.last, everyElement(ConnectionsTier.yellow));

      // Reopening the same day after a restart: done, no request.
      final requests = api.requests.length;
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('connections-done-today')), findsOneWidget);
      expect(find.byKey(const Key('connections-grid')), findsNothing);
      expect(api.requests, hasLength(requests));

      // Next day: a fresh grid, and a second win extends the streak.
      now = DateTime(2026, 11, 30, 10);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('connections-grid')), findsOneWidget);
      for (final g in puzzle().groups!) {
        await submit(tester, g.tileIds);
      }
      expect(state().bonus(_modeId).streak, 2);
      expect(state().bonus(_modeId).highScore, 5);
    });

    testWidgets('server puzzle: raw tile ids sent, failed guess is free', (
      tester,
    ) async {
      api
        ..online = true
        ..failGuess = true;
      setScreen(tester, kSmallSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('Perfect Blue'), findsOneWidget);

      await submit(tester, ['1', '2', '3', '4']);
      expect(find.byKey(const Key('connections-error')), findsOneWidget);
      expect(session().board.mistakesLeft, 4);
      expect(session().selected, hasLength(4));

      api.failGuess = false;
      await tester.tap(find.byKey(const Key('connections-submit')));
      await tester.pumpAndSettle();
      final body = api.requests.last.data as Map;
      expect(body['puzzle_id'], 'cx-9');
      expect((body['tile_ids'] as List).toSet(), {1, 2, 3, 4});
      expect(
        find.byKey(const Key('connections-banner-Shonen Jump')),
        findsOneWidget,
      );

      await submit(tester, ['5', '6', '7', '9']);
      expect(find.text('One away...'), findsOneWidget);
      expect(session().board.mistakesLeft, 3);
      await tester.pump(OneAwayToast.visibleFor);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('exported card is 1080x1920 with seven rows', (tester) async {
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1080, 1920);
      addTearDown(tester.view.reset);
      final p = ConnectionsMockDeck.puzzleAt(1);
      final g = p.groups!;
      var board = ConnectionsBoard.start(p);
      final wrong = twoTwoGuesses(p);
      for (var i = 0; i < 3; i++) {
        board = board.withMistake(wrong[i]);
        board = board.withSolved(g[i], g[i].tileIds);
      }
      board = board.withSolved(g[3], g[3].tileIds);
      final key = GlobalKey();
      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: ShareCardFrame(
              child: ConnectionsShareCard(
                rows: board.shareRows(g),
                won: board.won,
                mistakes: board.mistakes,
                puzzleNumber: 0,
                dateKey: '2026-11-29',
                streak: 0,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(board.shareRows(g), hasLength(7));

      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = await tester.runAsync(
        () => OverlayShareCardRenderer.capturePng(boundary),
      );
      final header = ByteData.sublistView(bytes!);
      expect(header.getUint32(16), 1080);
      expect(header.getUint32(20), 1920);
    });
  });
}
