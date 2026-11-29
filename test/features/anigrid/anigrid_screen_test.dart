import 'dart:convert';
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
import 'package:weebdesk_app/features/anigrid/data/anigrid_mock_deck.dart';
import 'package:weebdesk_app/features/anigrid/domain/anigrid_board.dart';
import 'package:weebdesk_app/features/anigrid/domain/anigrid_puzzle.dart';
import 'package:weebdesk_app/features/anigrid/domain/grid_anime.dart';
import 'package:weebdesk_app/features/anigrid/presentation/anigrid_screen.dart';
import 'package:weebdesk_app/features/anigrid/presentation/widgets/anigrid_share_card.dart';
import 'package:weebdesk_app/features/anigrid/presentation/widgets/anime_picker_sheet.dart';

import '../../test_utils/fake_api.dart' show MemoryTokenStore;
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

/// Offline by default, so the bundled grid plays.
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
      case 'GET /api/v1/arcade/anigrid':
        return _json({
          'data': {
            'id': 'g-12',
            'number': 12,
            'rows': ['Shonen Jump', 'Studio Bones', 'Isekai'],
            'columns': [
              {'id': 'c1', 'label': 'Aired before 2010'},
              {'id': 'c2', 'label': 'Movie'},
              {'id': 'c3', 'label': 'Score 8.5+'},
            ],
            'max_guesses': 9,
          },
        });
      case 'POST /api/v1/arcade/anigrid/guess':
        if (failGuess) return _json({'message': 'Down'}, 500);
        return _json({
          'data': {'correct': true, 'rarity_percent': 4.2},
        });
      case 'GET /api/v1/tier-lists/anime-pool':
        return _json({
          'data': [
            {'id': 5114, 'title': 'Fullmetal Alchemist: Brotherhood'},
          ],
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

/// Nine different anime, one valid pick per cell (row-major), or null.
List<GridAnime>? solve(AniGridPuzzle puzzle) {
  final picks = <GridAnime>[];
  bool place(int i) {
    if (i == 9) return true;
    for (final a in AniGridMockDeck.answersFor(puzzle, i ~/ 3, i % 3)) {
      if (picks.any((p) => p.id == a.id)) continue;
      picks.add(a);
      if (place(i + 1)) return true;
      picks.removeLast();
    }
    return false;
  }

  return place(0) ? picks : null;
}

/// Fits no cell of any bundled grid (1990s original).
const String kAlwaysWrong = 'Cowboy Bebop';

void main() {
  group('domain', () {
    test('every bundled grid has a full solution of distinct anime', () {
      for (var i = 0; i < AniGridMockDeck.grids.length; i++) {
        final puzzle = AniGridMockDeck.puzzleAt(i);
        expect(solve(puzzle), isNotNull, reason: 'grid $i');
        for (var r = 0; r < 3; r++) {
          for (var c = 0; c < 3; c++) {
            // No cell forces a 100% (zero-point) pick.
            expect(
              AniGridMockDeck.answersFor(puzzle, r, c).length,
              greaterThanOrEqualTo(2),
              reason: 'grid $i cell $r,$c',
            );
            expect(
              AniGridMockDeck.answersFor(
                puzzle,
                r,
                c,
              ).any((a) => a.title == kAlwaysWrong),
              isFalse,
            );
          }
        }
      }
    });

    test('offline rarity is a share of the cell; rarer scores more', () {
      final puzzle = AniGridMockDeck.puzzleAt(0);
      final answers = AniGridMockDeck.answersFor(puzzle, 0, 0);
      final rarities = [
        for (final a in answers)
          AniGridMockDeck.judge(puzzle, 0, 0, a.id).rarityPercent,
      ];
      expect(rarities.reduce((a, b) => a + b), closeTo(100, 0.5));
      final common = GridPlacement(anime: answers[0], rarityPercent: 60);
      final rare = GridPlacement(anime: answers[0], rarityPercent: 4.2);
      expect(rare.points, greaterThan(common.points));
      expect(rare.rarityLabel, '4.2%');
    });

    test('board ends on a full board or when guesses run out', () {
      var board = AniGridBoard();
      for (var i = 0; i < 8; i++) {
        board = board.missed();
      }
      expect(board.isFinished, isFalse);
      expect(board.missed().isFinished, isTrue);
      expect(board.missed().rarityScore, 0);
    });

    test('puzzle parses string and object constraints', () {
      final p = AniGridPuzzle.fromJson({
        'id': 3,
        'rows': ['A', 'B', 'C'],
        'columns': [
          {'id': 'x', 'label': 'X'},
          {'name': 'Y'},
          {'title': 'Z'},
        ],
      });
      expect(p.rows.map((c) => c.label), ['A', 'B', 'C']);
      expect(p.columns.map((c) => c.label), ['X', 'Y', 'Z']);
      expect(p.maxGuesses, kGridGuesses);
      expect(
        () => AniGridPuzzle.fromJson({
          'id': 1,
          'rows': ['A'],
          'columns': ['X', 'Y', 'Z'],
        }),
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
        ],
      );
      addTearDown(container.dispose);
      return UncontrolledProviderScope(
        key: UniqueKey(),
        container: container,
        child: MaterialApp(
          theme: ArcadeTheme.light,
          home: const AniGridScreen(),
        ),
      );
    }

    ArcadeState state() => container.read(arcadeStateControllerProvider);
    AniGridPuzzle puzzle() => AniGridMockDeck.puzzleFor(dateKeyOf(now));

    Future<void> openCell(WidgetTester tester, int r, int c) async {
      await tester.tap(find.byKey(Key('anigrid-cell-$r-$c')));
      await tester.pumpAndSettle();
    }

    Future<void> search(WidgetTester tester, String query) async {
      await tester.enterText(find.byKey(const Key('anigrid-search')), query);
      await tester.pump(AnimePickerSheet.searchDebounce);
      await tester.pumpAndSettle();
    }

    Future<void> pick(WidgetTester tester, int r, int c, String title) async {
      await openCell(tester, r, c);
      await search(tester, title);
      final hit = AniGridMockDeck.search(
        title,
      ).firstWhere((a) => a.title == title);
      await tester.tap(find.byKey(Key('anigrid-result-${hit.id}')));
      await tester.pumpAndSettle();
    }

    void expectOnScreen(WidgetTester tester, Finder finder, Size screen) {
      final rect = tester.getRect(finder);
      expect(rect.right, lessThanOrEqualTo(screen.width));
      expect(rect.bottom, lessThanOrEqualTo(screen.height));
      expect(rect.left, greaterThanOrEqualTo(0));
    }

    for (final (size, scale) in [
      (kDesignSize, 1.0),
      (kSmallSize, 1.0),
      (kSmallSize, 1.3),
    ]) {
      testWidgets('board, picker, and result fit at $size x$scale', (
        tester,
      ) async {
        setScreen(tester, size, textScale: scale);
        await tester.pumpWidget(app());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // The whole board, headers included, is on screen without scrolling.
        expectOnScreen(tester, find.byKey(const Key('anigrid-board')), size);
        for (final label in [...puzzle().rows, ...puzzle().columns]) {
          expect(find.text(label.label.toUpperCase()), findsOneWidget);
        }

        final picks = solve(puzzle())!;
        await openCell(tester, 0, 0);
        expect(find.byKey(const Key('anigrid-picker')), findsOneWidget);
        await search(tester, picks[0].title);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(Key('anigrid-result-${picks[0].id}')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        for (var i = 1; i < 9; i++) {
          await pick(tester, i ~/ 3, i % 3, picks[i].title);
        }
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('anigrid-score')), findsWidgets);

        await tester.scrollUntilVisible(
          find.byKey(const Key('anigrid-share')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('picker fits with the keyboard up at 320x568', (tester) async {
      setScreen(tester, kSmallSize);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await openCell(tester, 1, 1);
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const Key('anigrid-search')).hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets('wrong pick costs a guess; placed anime cannot be reused', (
      tester,
    ) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      final picks = solve(puzzle())!;

      await pick(tester, 0, 0, kAlwaysWrong);
      expect(find.text('8'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('anigrid-cell-0-0')),
          matching: find.byIcon(Icons.add_rounded),
        ),
        findsOneWidget,
      );
      expect(
        container.read(arcadeStateControllerProvider).bonus('aniGrid').plays,
        0,
      );

      await pick(tester, 0, 0, picks[0].title);
      expect(find.text('7'), findsOneWidget);
      final placed = AniGridMockDeck.judge(puzzle(), 0, 0, picks[0].id);
      expect(
        find.descendant(
          of: find.byKey(const Key('anigrid-cell-0-0')),
          matching: find.text(
            GridPlacement(
              anime: picks[0],
              rarityPercent: placed.rarityPercent,
            ).rarityLabel,
          ),
        ),
        findsOneWidget,
      );

      // The same anime is marked and refuses the tap.
      await openCell(tester, 1, 1);
      await search(tester, picks[0].title);
      expect(find.text('ON BOARD'), findsOneWidget);
      await tester.tap(find.byKey(Key('anigrid-result-${picks[0].id}')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('anigrid-picker')), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
    });

    testWidgets('nine misses end the grid with a zero score', (tester) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      for (var i = 0; i < kGridGuesses; i++) {
        await pick(tester, 0, 0, kAlwaysWrong);
      }
      expect(
        tester.widget<Text>(find.byKey(const Key('anigrid-score')).first).data,
        '0',
      );
      expect(state().bonus('aniGrid').completedOn(now), isTrue);
      expect(state().bonus('aniGrid').highScore, 0);
    });

    testWidgets('full board saves completion, exports, and stays done', (
      tester,
    ) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      final picks = solve(puzzle())!;
      var expected = 0.0;
      for (var i = 0; i < 9; i++) {
        await pick(tester, i ~/ 3, i % 3, picks[i].title);
        final r = AniGridMockDeck.judge(puzzle(), i ~/ 3, i % 3, picks[i].id);
        expected += 100 - r.rarityPercent;
      }

      final progress = state().bonus('aniGrid');
      expect(progress.completedOn(now), isTrue);
      expect(progress.streak, 1);
      expect(progress.highScore, expected.round());
      expect(
        tester.widget<Text>(find.byKey(const Key('anigrid-score')).first).data,
        '${expected.round()}',
      );
      expect(find.byKey(const Key('anigrid-share-card')), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('anigrid-share')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('anigrid-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('anigrid-share')));
      await tester.pumpAndSettle();
      expect(export.saved, ['anigrid_20261129']);
      expect(export.shared, ['anigrid_20261129.png']);
      expect(export.cards.first, isA<AniGridShareCard>());

      // Reopening the same day after a restart: done, no new grid, no request.
      final requests = api.requests.length;
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('anigrid-done-today')), findsOneWidget);
      expect(find.byKey(const Key('anigrid-board')), findsNothing);
      expect(api.requests, hasLength(requests));

      // The next day deals a fresh grid.
      now = DateTime(2026, 11, 30, 10);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('anigrid-board')), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
    });

    testWidgets('server grid: cell + anime_id sent, rarity badge, failed '
        'guess is free', (tester) async {
      api
        ..online = true
        ..failGuess = true;
      setScreen(tester, kSmallSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('SHONEN JUMP'), findsOneWidget);
      expect(find.text('SCORE 8.5+'), findsOneWidget);

      await openCell(tester, 1, 2);
      await search(tester, 'full');
      expect(api.requests.last.queryParameters['q'], 'full');
      await tester.tap(find.byKey(const Key('anigrid-result-5114')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('anigrid-error')), findsOneWidget);
      expect(find.text('9'), findsOneWidget);

      api.failGuess = false;
      await openCell(tester, 1, 2);
      await search(tester, 'full');
      await tester.tap(find.byKey(const Key('anigrid-result-5114')));
      await tester.pumpAndSettle();
      final body = api.requests.last.data as Map;
      expect(body['puzzle_id'], 'g-12');
      expect(body['cell'], [1, 2]);
      expect(body['anime_id'], 5114);
      expect(find.text('4.2%'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('exported card is 1080x1920 with a full board', (tester) async {
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1080, 1920);
      addTearDown(tester.view.reset);
      final grid = AniGridMockDeck.puzzleAt(1);
      var board = AniGridBoard();
      for (final (i, a) in solve(grid)!.indexed) {
        board = board.placed(
          i ~/ 3,
          i % 3,
          GridPlacement(anime: a, rarityPercent: 12.5),
        );
      }
      final key = GlobalKey();
      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: ShareCardFrame(
              child: AniGridShareCard(
                puzzle: grid,
                board: board,
                dateKey: '2026-11-29',
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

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
