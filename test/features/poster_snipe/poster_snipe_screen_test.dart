import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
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
import 'package:weebdesk_app/features/poster_snipe/data/poster_snipe_mock_deck.dart';
import 'package:weebdesk_app/features/poster_snipe/domain/poster_puzzle.dart';
import 'package:weebdesk_app/features/poster_snipe/domain/poster_snipe_result.dart';
import 'package:weebdesk_app/features/poster_snipe/domain/poster_title.dart';
import 'package:weebdesk_app/features/poster_snipe/presentation/poster_snipe_screen.dart';
import 'package:weebdesk_app/features/poster_snipe/presentation/widgets/blurred_poster.dart';
import 'package:weebdesk_app/features/poster_snipe/presentation/widgets/poster_play_view.dart';
import 'package:weebdesk_app/features/poster_snipe/presentation/widgets/poster_share_card.dart';

import '../../test_utils/fake_api.dart' show MemoryTokenStore;
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

/// Offline by default, so the bundled puzzle plays.
class _FakeApi implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  /// Serves a server puzzle instead of failing.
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
      case 'GET /api/v1/arcade/poster-snipe':
        return _json({
          'data': {'id': 'p-7', 'number': 7, 'image_url': 'https://x.test/p'},
        });
      case 'POST /api/v1/arcade/poster-snipe/guess':
        if (failGuess) return _json({'message': 'Down'}, 500);
        return _json({
          'data': {'correct': false},
        });
      case 'GET /api/v1/tier-lists/anime-pool':
        return _json({
          'data': [
            {'id': 1, 'title': 'Monster'},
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

/// `pumpAndSettle` never returns here: the poster spinner and the mascot keep
/// animating.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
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
        home: const PosterSnipeScreen(),
      ),
    );
  }

  ArcadeState state() => container.read(arcadeStateControllerProvider);

  String answer() => PosterSnipeMockDeck.titleOf(
    PosterSnipeMockDeck.puzzleFor(dateKeyOf(now)).id,
  );

  /// The remote poster never loads in tests, so read what it was asked to show.
  BlurredPoster poster(WidgetTester tester) =>
      tester.widget(find.byType(BlurredPoster));

  Future<void> guess(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('poster-guess-input')), text);
    await tester.pump(); // builds the chips
    // The keyboard action takes the first suggestion chip.
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
  }

  Future<void> skip(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('poster-skip-button')));
    await settle(tester);
  }

  Future<void> scrollToShare(WidgetTester tester) async {
    // The share card is collapsed until asked for.
    await tester.scrollUntilVisible(
      find.byKey(const Key('poster-share-toggle')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('poster-share-toggle')));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('poster_snipe-share')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
  }

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('play and result fit at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(app());
      await settle(tester);
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byKey(const Key('poster-guess-input')), 'an');
      await tester.pump(PosterPlayView.searchDebounce);
      await settle(tester);
      expect(find.byKey(const Key('poster-suggestions')), findsOneWidget);
      expect(tester.takeException(), isNull);

      await guess(tester, answer());
      expect(tester.takeException(), isNull);
      await scrollToShare(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('keeps the field usable with the keyboard up', (tester) async {
    setScreen(tester, kSmallSize);
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpWidget(app());
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const Key('poster-guess-input')).hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('untouched offline poster gives way to the server one', (
    tester,
  ) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await settle(tester);
    expect(state().posterSnipe.puzzleId, startsWith(kLocalPosterPrefix));

    api.online = true;
    await tester.pumpWidget(app());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(state().posterSnipe.puzzleId, 'p-7');
  });

  testWidgets('blur steps down once per miss and ends lost', (tester) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await settle(tester);

    for (var miss = 0; miss < kPosterAttempts; miss++) {
      expect(poster(tester).sigma, kPosterBlurSteps[miss]);
      await skip(tester);
    }

    expect(state().posterSnipe.status, DailyDropStatus.lost);
    expect(find.byKey(const Key('poster-answer')), findsOneWidget);
    await scrollToShare(tester);
    expect(export.cards, isEmpty);
    expect(state().bonus('posterSnipe').streak, 0);
  });

  testWidgets('win saves completion, survives reload, and exports', (
    tester,
  ) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await settle(tester);
    await skip(tester);
    await guess(tester, answer().toUpperCase());

    expect(state().posterSnipe.status, DailyDropStatus.won);
    expect(state().bonus('posterSnipe').completedOn(now), isTrue);
    await scrollToShare(tester);

    // Spoiler-free: the card never contains the answer.
    expect(
      find.descendant(
        of: find.byKey(const Key('poster-share-card')),
        matching: find.textContaining(answer().toUpperCase()),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('poster_snipe-save')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('poster_snipe-share')));
    await settle(tester);
    expect(export.saved, ['poster_snipe_20261129']);
    expect(export.shared, ['poster_snipe_20261129.png']);
    expect(export.cards.first, isA<PosterShareCard>());
    expect((export.cards.first as PosterShareCard).result.meter, '🖼️ 2/6');

    // Reopening the same day starts a new poster, not the old end screen.
    await tester.pumpWidget(app());
    await settle(tester);
    expect(find.byKey(const Key('poster-guess-input')), findsOneWidget);
    expect(find.byKey(const Key('poster-answer')), findsNothing);
    expect(find.text('Endless · Poster'.toUpperCase()), findsOneWidget);

    // The finished daily is one tap away.
    await tester.tap(find.byKey(const Key('poster-daily-result')));
    await settle(tester);
    expect(find.byKey(const Key('poster-answer')), findsOneWidget);

    // The next day starts fresh and a second finish extends the streak.
    now = DateTime(2026, 11, 30, 10);
    await tester.pumpWidget(app());
    await settle(tester);
    await guess(tester, answer());
    expect(state().bonus('posterSnipe').streak, 2);
  });

  testWidgets('a wrong guess is not repeated after leaving', (tester) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await settle(tester);
    final wrong = PosterSnipeMockDeck.titles.firstWhere((t) => t != answer());
    await guess(tester, wrong);
    expect(find.textContaining('· not '), findsOneWidget);

    await tester.pumpWidget(app());
    await settle(tester);
    expect(find.textContaining('· not '), findsNothing);
    // The attempt stays spent: the daily round is not restarted.
    expect(state().posterSnipe.guesses, hasLength(1));
  });

  test('the revealed answer prefers the English title', () {
    final result = PosterGuessResult.fromJson({
      'correct': true,
      'answer': {
        'title': 'Shingeki no Kyojin',
        'title_english': 'Attack on Titan',
      },
    });
    expect(result.answerTitle, 'Attack on Titan');
    expect(
      PosterGuessResult.fromJson({
        'correct': true,
        'answer': {'title': 'Monster', 'title_english': ''},
      }).answerTitle,
      'Monster',
    );
    expect(
      englishPosterName(const [
        PosterTitle('Sousou no Frieren', [], null, 'Frieren'),
      ], 'Sousou no Frieren'),
      'Frieren',
    );
  });

  testWidgets('server puzzle: cached image, search, failed guess is free', (
    tester,
  ) async {
    api
      ..online = true
      ..failGuess = true;
    setScreen(tester, kDesignSize);
    // The image spinner never settles in tests.
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.pumpWidget(app());
    await settle();
    expect(state().posterSnipe.puzzleId, 'p-7');
    expect(find.byType(CachedNetworkImage), findsOneWidget);

    await tester.enterText(find.byKey(const Key('poster-guess-input')), 'mon');
    await settle();
    expect(api.requests.last.queryParameters['q'], 'mon');
    await tester.tap(find.text('Monster'));
    await settle();

    expect(state().posterSnipe.guesses, isEmpty);
    expect(find.byKey(const Key('poster-error')), findsOneWidget);

    api.failGuess = false;
    await tester.tap(find.byKey(const Key('poster-skip-button')));
    await settle();
    expect(state().posterSnipe.guesses, ['']);
    expect((api.requests.last.data as Map)['skipped'], isTrue);
  });

  testWidgets('exported card is 1080x1920', (tester) async {
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1080, 1920);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: key,
          child: const ShareCardFrame(
            child: PosterShareCard(
              result: PosterSnipeResult(
                puzzleNumber: 0,
                dateKey: '2026-11-29',
                won: false,
                guessCount: 6,
                streak: 0,
                bestStreak: 0,
              ),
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
}
