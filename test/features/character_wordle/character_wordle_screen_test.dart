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
import 'package:weebdesk_app/features/character_wordle/data/character_wordle_mock_deck.dart';
import 'package:weebdesk_app/features/character_wordle/domain/attribute_hint.dart';
import 'package:weebdesk_app/features/character_wordle/domain/wordle_character.dart';
import 'package:weebdesk_app/features/character_wordle/domain/wordle_puzzle.dart';
import 'package:weebdesk_app/features/character_wordle/presentation/character_wordle_screen.dart';
import 'package:weebdesk_app/features/character_wordle/presentation/widgets/character_picker_sheet.dart';
import 'package:weebdesk_app/features/character_wordle/presentation/widgets/wordle_share_card.dart';

import '../../test_utils/fake_api.dart' show MemoryTokenStore;
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

const String _modeId = 'characterWordle';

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
      case 'GET /api/v1/arcade/character-wordle':
        return _json({
          'data': {'id': 'cw-7', 'number': 7, 'max_guesses': 6},
        });
      case 'POST /api/v1/arcade/character-wordle/guess':
        if (failGuess) return _json({'message': 'Down'}, 500);
        return _json({
          'data': {
            'correct': false,
            'character': {
              'id': 417,
              'name': 'Lelouch Lamperouge',
              'anime': 'Code Geass',
            },
            'hints': [
              {'attribute': 'series', 'match': 'miss', 'value': 'Code Geass'},
              {
                'attribute': 'year',
                'match': 'close',
                'value': 2006,
                'direction': 'up',
              },
              {'attribute': 'role', 'match': 'exact', 'value': 'protagonist'},
              {
                'attribute': 'favorites_tier',
                'match': 'miss',
                'value': 'S',
                'direction': 'down',
              },
            ],
          },
        });
      case 'GET /api/v1/arcade/red-flag/characters':
        return _json({
          'data': [
            {'id': 417, 'name': 'Lelouch Lamperouge', 'anime': 'Code Geass'},
            {'id': 40, 'name': 'Levi', 'anime': 'Attack on Titan'},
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

WordleCharacter _char(String id) => CharacterWordleMockDeck.byId(id)!;

void main() {
  group('domain', () {
    test('judge colors, franchise close, and arrows', () {
      final hints = WordleJudge.compare(_char('naruto'), _char('itachi'));
      expect(hints.map((h) => h.attribute), WordleAttribute.values);
      final [series, year, role, tier] = hints;
      expect(series.match, HintMatch.close); // Naruto vs Naruto Shippuden.
      expect(year.match, HintMatch.miss); // 2002 vs 2007.
      expect(year.direction, HintDirection.up);
      expect(role.match, HintMatch.miss);
      expect(role.direction, isNull);
      expect(tier.match, HintMatch.close); // A vs S.
      expect(tier.direction, HintDirection.up);
      expect(tier.value, 'Tier A');

      final leads = WordleJudge.compare(_char('mikasa'), _char('eren'));
      expect(leads[0].match, HintMatch.exact);
      expect(leads[1].match, HintMatch.exact);
      expect(leads[1].direction, isNull);
      expect(leads[2].match, HintMatch.close); // Both leads.
      expect(leads[3].direction, HintDirection.up);

      final near = WordleJudge.compare(_char('l'), _char('edward'));
      expect(near[1].match, HintMatch.close); // 2006 vs 2009.
      expect(near[3].direction, HintDirection.down);
    });

    test('bundled puzzle is stable per day and changes daily', () {
      final a = CharacterWordleMockDeck.puzzleFor('2026-11-29');
      expect(
        CharacterWordleMockDeck.puzzleFor('2026-11-29').answer!.id,
        a.answer!.id,
      );
      expect(
        CharacterWordleMockDeck.puzzleFor('2026-11-30').answer!.id,
        isNot(a.answer!.id),
      );
      expect(a.isOffline, isTrue);
      expect(a.maxGuesses, kWordleGuesses);
      final ids = CharacterWordleMockDeck.characters.map((c) => c.id).toSet();
      expect(ids, hasLength(CharacterWordleMockDeck.characters.length));
    });

    test('board scoring, meter, and spoiler-free emoji grid', () {
      final puzzle = CharacterWordleMockDeck.puzzleFor('2026-11-29');
      final answer = puzzle.answer!;
      final wrong = CharacterWordleMockDeck.characters
          .where((c) => c.id != answer.id)
          .toList();
      var board = const WordleBoard();
      board = board.withGuess(
        CharacterWordleMockDeck.judge(puzzle, wrong[0].id),
      );
      expect(board.isFinished, isFalse);
      board = board.withGuess(CharacterWordleMockDeck.judge(puzzle, answer.id));
      expect(board.won, isTrue);
      expect(board.score, 5);
      expect(board.meter, '2/6');
      expect(board.emojiGrid.split('\n').last, '🟩🟩🟩🟩');
      expect(board.emojiGrid, isNot(contains(answer.name)));

      var lost = const WordleBoard();
      for (var i = 0; i < kWordleGuesses; i++) {
        lost = lost.withGuess(
          CharacterWordleMockDeck.judge(puzzle, wrong[i].id),
        );
      }
      expect(lost.isFinished, isTrue);
      expect(lost.score, 0);
      expect(lost.meter, 'X/6');
    });

    test('guess result parses list and map hints; rejects partial', () {
      const pick = WordleSuggestion(id: '1', apiId: 1, name: 'X');
      final fromMap = WordleGuessResult.fromJson({
        'correct': true,
        'hints': {
          'favorites_tier': {'match': 'exact', 'value': 5},
          'series': {'match': 'exact', 'value': 'A'},
          'year': {'match': 'exact', 'value': 2001, 'direction': 'up'},
          'role': {'match': 'exact', 'value': 'main'},
        },
      }, pick);
      expect(fromMap.hints.map((h) => h.attribute), WordleAttribute.values);
      expect(fromMap.hints[1].direction, isNull); // Exact drops the arrow.
      expect(fromMap.hints[2].value, 'Protagonist');
      expect(fromMap.hints[3].value, 'Tier S');
      expect(fromMap.guess.name, 'X');
      expect(
        () => WordleGuessResult.fromJson({
          'hints': [
            {'attribute': 'series', 'match': 'exact', 'value': 'A'},
          ],
        }, pick),
        throwsFormatException,
      );
    });

    test('favorites tier parses numbers, letters, and counts', () {
      expect(FavoritesTier.parse(4, null), 4);
      expect(FavoritesTier.parse('s', null), 5);
      expect(FavoritesTier.parse(null, 120000), 5);
      expect(FavoritesTier.parse(null, 6000), 2);
      expect(FavoritesTier.parse(9, null), 5);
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
          home: const CharacterWordleScreen(),
        ),
      );
    }

    ArcadeState state() => container.read(arcadeStateControllerProvider);
    WordleCharacter answer() =>
        CharacterWordleMockDeck.puzzleFor(dateKeyOf(now)).answer!;
    List<WordleCharacter> wrong() => CharacterWordleMockDeck.characters
        .where((c) => c.id != answer().id)
        .toList();

    Future<void> search(WidgetTester tester, String query) async {
      await tester.enterText(find.byKey(const Key('wordle-search')), query);
      await tester.pump(CharacterPickerSheet.searchDebounce);
      await tester.pumpAndSettle();
    }

    Future<void> openPicker(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('wordle-guess')));
      await tester.pumpAndSettle();
    }

    Future<void> guess(WidgetTester tester, WordleCharacter c) async {
      await openPicker(tester);
      await search(tester, c.name);
      await tester.tap(find.byKey(Key('wordle-result-${c.id}')));
      await tester.pumpAndSettle();
    }

    Future<void> scrollToShare(WidgetTester tester) async {
      await tester.scrollUntilVisible(
        find.byKey(const Key('character_wordle-share')),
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
      testWidgets('board, picker, and result fit at $size x$scale', (
        tester,
      ) async {
        setScreen(tester, size, textScale: scale);
        await tester.pumpWidget(app());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('6 LEFT'), findsOneWidget);

        // The guess button is always reachable without scrolling.
        final button = tester.getRect(find.byKey(const Key('wordle-guess')));
        expect(button.bottom, lessThanOrEqualTo(size.height));
        expect(button.right, lessThanOrEqualTo(size.width));

        // Long series name in a narrow tile.
        final fma = _char('edward');
        await guess(tester, fma.id == answer().id ? _char('mustang') : fma);
        expect(tester.takeException(), isNull);
        expect(find.text('5 LEFT'), findsOneWidget);

        await guess(tester, answer());
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('wordle-result-label')), findsOneWidget);
        await scrollToShare(tester);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('picker fits with the keyboard up at 320x568', (tester) async {
      setScreen(tester, kSmallSize);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await openPicker(tester);
      await search(tester, 'ka');
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const Key('wordle-search')).hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets('row reveals four tiles; repeats are refused for free', (
      tester,
    ) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      final first = wrong().first;
      await guess(tester, first);

      final row = find.byKey(const Key('wordle-row-0'));
      expect(
        find.descendant(of: row, matching: find.text(first.name)),
        findsOneWidget,
      );
      final expected = WordleJudge.compare(first, answer());
      for (final h in expected) {
        expect(
          find.descendant(
            of: row,
            matching: find.bySemanticsLabel(h.semanticLabel),
          ),
          findsOneWidget,
        );
      }

      await openPicker(tester);
      await search(tester, first.name);
      expect(find.text('GUESSED'), findsOneWidget);
      await tester.tap(find.byKey(Key('wordle-result-${first.id}')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('wordle-picker')), findsOneWidget);
      Navigator.of(
        tester.element(find.byKey(const Key('wordle-picker'))),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.text('5 LEFT'), findsOneWidget);
      expect(state().bonus(_modeId).plays, 0);
    });

    testWidgets('six misses lose, reveal the answer, and record the day', (
      tester,
    ) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      for (final c in wrong().take(kWordleGuesses)) {
        await guess(tester, c);
      }
      expect(find.text('OUT OF GUESSES'), findsOneWidget);
      expect(find.text('X/6'), findsWidgets);
      expect(
        tester.widget<Text>(find.byKey(const Key('wordle-answer'))).data,
        answer().name,
      );
      final progress = state().bonus(_modeId);
      expect(progress.completedOn(now), isTrue);
      expect(progress.streak, 0);
      expect(progress.highScore, 0);
    });

    testWidgets('win saves streak, exports, stays done, and resets next day', (
      tester,
    ) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await guess(tester, wrong()[3]);
      await guess(tester, answer());

      expect(find.text('SOLVED'), findsOneWidget);
      final progress = state().bonus(_modeId);
      expect(progress.completedOn(now), isTrue);
      expect(progress.streak, 1);
      expect(progress.highScore, 5);

      // The card is spoiler-free: no character names.
      await scrollToShare(tester);
      final card = find.byKey(const Key('wordle-share-card'));
      expect(card, findsOneWidget);
      for (final name in [answer().name, wrong()[3].name]) {
        expect(
          find.descendant(of: card, matching: find.text(name)),
          findsNothing,
        );
      }
      expect(
        find.descendant(of: card, matching: find.text('STREAK 1')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('character_wordle-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('character_wordle-share')));
      await tester.pumpAndSettle();
      expect(export.saved, ['character_wordle_20261129']);
      expect(export.shared, ['character_wordle_20261129.png']);
      expect(export.cards.first, isA<WordleShareCard>());

      // Reopening the same day after a restart: done, no request.
      final requests = api.requests.length;
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('wordle-done-today')), findsOneWidget);
      expect(find.byKey(const Key('wordle-board')), findsNothing);
      expect(api.requests, hasLength(requests));

      // Next day: fresh board, and a second win extends the streak.
      now = DateTime(2026, 11, 30, 10);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('6 LEFT'), findsOneWidget);
      await guess(tester, answer());
      expect(state().bonus(_modeId).streak, 2);
      expect(state().bonus(_modeId).highScore, 6);
    });

    testWidgets('server puzzle: shared character search, character_id sent, '
        'failed guess is free', (tester) async {
      api
        ..online = true
        ..failGuess = true;
      setScreen(tester, kSmallSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await openPicker(tester);
      await search(tester, 'lel');
      expect(api.requests.last.path, '/api/v1/arcade/red-flag/characters');
      expect(api.requests.last.queryParameters['search'], 'lel');
      // Server ignores `search`; non-matching hits are filtered out.
      expect(find.byKey(const Key('wordle-result-40')), findsNothing);
      await tester.tap(find.byKey(const Key('wordle-result-417')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('wordle-error')), findsOneWidget);
      expect(find.text('6 LEFT'), findsOneWidget);

      api.failGuess = false;
      await openPicker(tester);
      await search(tester, 'lel');
      await tester.tap(find.byKey(const Key('wordle-result-417')));
      await tester.pumpAndSettle();
      final body = api.requests.last.data as Map;
      expect(body['puzzle_id'], 'cw-7');
      expect(body['character_id'], 417);
      expect(find.text('5 LEFT'), findsOneWidget);
      expect(find.text('Tier S'), findsOneWidget);
      expect(find.text('2006'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_upward_rounded), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('exported card is 1080x1920 with a full board', (tester) async {
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1080, 1920);
      addTearDown(tester.view.reset);
      final puzzle = CharacterWordleMockDeck.puzzleFor('2026-11-29');
      var board = const WordleBoard();
      for (final c
          in CharacterWordleMockDeck.characters
              .where((c) => c.id != puzzle.answer!.id)
              .take(kWordleGuesses)) {
        board = board.withGuess(CharacterWordleMockDeck.judge(puzzle, c.id));
      }
      final key = GlobalKey();
      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: ShareCardFrame(
              child: WordleShareCard(
                board: board,
                puzzleNumber: 0,
                dateKey: '2026-11-29',
                streak: 0,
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
