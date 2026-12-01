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
import 'package:weebdesk_app/features/emoji_plot/data/emoji_plot_mock_deck.dart';
import 'package:weebdesk_app/features/emoji_plot/domain/emoji_plot_result.dart';
import 'package:weebdesk_app/features/emoji_plot/domain/emoji_puzzle.dart';
import 'package:weebdesk_app/features/emoji_plot/presentation/emoji_plot_screen.dart';
import 'package:weebdesk_app/features/emoji_plot/presentation/widgets/emoji_play_view.dart';
import 'package:weebdesk_app/features/emoji_plot/presentation/widgets/emoji_share_card.dart';

import '../../test_utils/fake_api.dart' show MemoryTokenStore;
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

const _emojis = ['🌊', '🍖', '⚔️', '🗺️', '👒', '🏴‍☠️'];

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
      case 'GET /api/v1/arcade/emoji-plot':
        return _json({
          'data': {'id': 'e-7', 'number': 7, 'emojis': _emojis},
        });
      case 'POST /api/v1/arcade/emoji-plot/guess':
        if (failGuess) return _json({'message': 'Down'}, 500);
        return _json({
          'data': {
            'correct': true,
            'answer': {'title': 'Monster'},
          },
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
        home: const EmojiPlotScreen(),
      ),
    );
  }

  ArcadeState state() => container.read(arcadeStateControllerProvider);

  String answer() =>
      EmojiPlotMockDeck.titleOf(EmojiPlotMockDeck.puzzleFor(dateKeyOf(now)).id);

  Finder locked() => find.byWidgetPredicate((w) {
    final key = w.key;
    return key is ValueKey<String> && key.value.startsWith('emoji-locked-');
  });

  Future<void> guess(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('emoji-guess-input')), text);
    await tester.tap(find.byKey(const Key('emoji-guess-button')));
    await tester.pumpAndSettle();
  }

  Future<void> scrollToShare(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.byKey(const Key('emoji_plot-share')),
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
    testWidgets('play and result fit at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byKey(const Key('emoji-guess-input')), 'an');
      await tester.pump(EmojiPlayView.searchDebounce);
      await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const Key('emoji-guess-input')).hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('each miss opens one slot; the last miss loses', (tester) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    for (var miss = 0; miss < kEmojiAttempts; miss++) {
      expect(locked(), findsNWidgets(miss < 3 ? 3 - miss : 0));
      await guess(tester, 'wrong $miss');
    }

    expect(state().emojiPlot.status, DailyDropStatus.lost);
    // The end state opens the whole sequence.
    expect(find.byKey(const Key('emoji-open-5')), findsWidgets);
    expect(find.byKey(const Key('emoji-answer')), findsOneWidget);
    expect(find.byKey(const Key('emoji-poster')), findsOneWidget);
    expect(state().bonus('emojiPlot').streak, 1);
  });

  testWidgets('a round under way survives a reload', (tester) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await guess(tester, 'wrong');

    api.online = true;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(state().emojiPlot.puzzleId, startsWith(kLocalEmojiPrefix));
    expect(state().emojiPlot.guesses, ['wrong']);
    expect(locked(), findsNWidgets(2));
  });

  testWidgets('win saves the streak, survives reload, and exports', (
    tester,
  ) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await guess(tester, 'wrong title');
    await guess(tester, answer().toUpperCase());

    expect(state().emojiPlot.status, DailyDropStatus.won);
    expect(state().bonus('emojiPlot').completedOn(now), isTrue);

    await scrollToShare(tester);
    expect(find.text('2/6'), findsOneWidget);
    // Spoiler-free: the card never contains the answer.
    expect(
      find.descendant(
        of: find.byKey(const Key('emoji-share-card')),
        matching: find.textContaining(answer().toUpperCase()),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('emoji_plot-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('emoji_plot-share')));
    await tester.pumpAndSettle();
    expect(export.saved, ['emoji_plot_20261129']);
    expect(export.shared, ['emoji_plot_20261129.png']);
    final card = export.cards.first as EmojiShareCard;
    expect(card.result.seenEmojis, hasLength(4));

    // Reopening the same day shows the result without any request.
    final requests = api.requests.length;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('emoji-guess-input')), findsNothing);
    expect(api.requests, hasLength(requests));

    // The next day starts fresh and a second finish extends the streak.
    now = DateTime(2026, 11, 30, 10);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await guess(tester, answer());
    expect(state().bonus('emojiPlot').streak, 2);
  });

  testWidgets('server puzzle: search, and a failed guess is free', (
    tester,
  ) async {
    api
      ..online = true
      ..failGuess = true;
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(state().emojiPlot.puzzleId, 'e-7');

    await tester.enterText(find.byKey(const Key('emoji-guess-input')), 'mon');
    await tester.pump(EmojiPlayView.searchDebounce);
    await tester.pumpAndSettle();
    expect(api.requests.last.queryParameters['q'], 'mon');
    await tester.tap(find.text('Monster'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('emoji-guess-button')));
    await tester.pumpAndSettle();
    expect(state().emojiPlot.guesses, isEmpty);
    expect(find.byKey(const Key('emoji-error')), findsOneWidget);

    api.failGuess = false;
    await tester.tap(find.byKey(const Key('emoji-guess-button')));
    await tester.pumpAndSettle();
    expect(state().emojiPlot.status, DailyDropStatus.won);
    expect(state().emojiPlot.answerTitle, 'Monster');
    expect((api.requests.last.data as Map)['attempt'], 1);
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
            child: EmojiShareCard(
              result: EmojiPlotResult(
                puzzleNumber: 0,
                dateKey: '2026-11-29',
                won: false,
                guessCount: 4,
                seenEmojis: _emojis,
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
