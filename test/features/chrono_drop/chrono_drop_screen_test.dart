import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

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
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state_controller.dart';
import 'package:weebdesk_app/core/storage/arcade_state/date_key.dart';
import 'package:weebdesk_app/features/chrono_drop/application/chrono_drop_controller.dart';
import 'package:weebdesk_app/features/chrono_drop/application/chrono_drop_state.dart';
import 'package:weebdesk_app/features/chrono_drop/data/chrono_drop_mock_deck.dart';
import 'package:weebdesk_app/features/chrono_drop/data/chrono_drop_repository.dart';
import 'package:weebdesk_app/features/chrono_drop/domain/chrono_anime.dart';
import 'package:weebdesk_app/features/chrono_drop/domain/chrono_timeline.dart';
import 'package:weebdesk_app/features/chrono_drop/presentation/chrono_drop_screen.dart';
import 'package:weebdesk_app/features/chrono_drop/presentation/widgets/chrono_timeline_card.dart';

import '../../test_utils/fake_api.dart' show MemoryTokenStore;
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

const _longTitle =
    'That Time I Got Reincarnated as a Slime Season 3 Part 2 The Very Long Subtitle';

/// Release years in deal order; the first is the anchor.
const _years = [2010, 2000, 2020, 2005, 2015, 1990];

/// Mirrors `GET /api/v1/arcade/chrono-drop`.
class _FakeChronoApi implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  bool fail = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (fail) return _json({'message': 'Down'}, 503);
    return _json({
      'data': [
        for (final (i, year) in _years.indexed)
          {
            'id': i + 1,
            'title': i < 2 ? '$_longTitle $year' : 'Anime $year',
            'image_url': null,
            'year': year,
            'season': 'spring',
          },
      ],
    });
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
  final saved = <String>[];
  final shared = <String>[];

  @override
  Future<Uint8List> renderPng(
    BuildContext context,
    Widget card, {
    List<ImageProvider> precache = const [],
  }) async => Uint8List(1);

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
  late _FakeChronoApi api;
  late _FakeExport export;

  setUp(() async {
    await initTestHive();
    api = _FakeChronoApi();
    export = _FakeExport();
  });
  tearDown(tearDownTestHive);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<ProviderContainer> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          httpClientAdapterProvider.overrideWithValue(api),
          tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
          shareCardRendererProvider.overrideWithValue(export),
          imageSaverProvider.overrideWithValue(export),
          imageSharerProvider.overrideWithValue(export),
          chronoDropMockDeckProvider.overrideWithValue(
            ChronoDropMockDeck(random: Random(7)),
          ),
          clockProvider.overrideWithValue(() => DateTime(2026, 11, 29, 10)),
        ],
        child: MaterialApp(
          theme: ArcadeTheme.light,
          home: const ChronoDropScreen(),
        ),
      ),
    );
    await settle(tester);
    return ProviderScope.containerOf(
      tester.element(find.byType(ChronoDropScreen)),
    );
  }

  /// Scrolls the screen's list to the widget (building it if needed), taps.
  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        120,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
  }

  /// Taps, then waits out the reveal and the next deal.
  Future<void> answer(WidgetTester tester, String key) async {
    await tapKey(tester, key);
    await tester.pump(ChronoDropController.revealHold);
    await settle(tester);
  }

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('full run without overflow at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      final container = await pumpScreen(tester);
      ChronoDropState run() => container.read(chronoDropControllerProvider);

      expect(api.requests.single.path, '/api/v1/arcade/chrono-drop');
      expect(api.requests.single.headers['X-Guest-UUID'], isNotEmpty);
      expect(run().timeline!.anchor.year, 2010);
      expect(run().isOffline, isFalse);
      expect(tester.takeException(), isNull);

      await answer(tester, 'chrono-before'); // 2000
      await answer(tester, 'chrono-after'); // 2020
      expect(run().usesGaps, isFalse);
      await answer(tester, 'chrono-before'); // 2005
      expect(run().streak, 3);
      expect(run().usesGaps, isTrue);
      expect(find.byKey(const Key('chrono-before')), findsNothing);
      expect(tester.takeException(), isNull);

      // 2015 belongs between 2010 and 2020 in [2000, 2005, 2010, 2020].
      await answer(tester, 'chrono-gap-3');
      expect(run().streak, 4);
      expect(run().timeline!.entries.map((e) => e.year), [
        2000,
        2005,
        2010,
        2015,
        2020,
      ]);

      // 1990 at the bottom is wrong: reveal first, then game over.
      await tapKey(tester, 'chrono-gap-5');
      expect(run().phase, ChronoPhase.revealed);
      expect(run().correct, isFalse);
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
      await tester.pump(ChronoDropController.revealHold);
      await settle(tester);

      expect(run().phase, ChronoPhase.over);
      expect(find.text('GAME OVER'), findsOneWidget);
      expect(find.text('Streak 4 · Best 4'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final saved = container
          .read(arcadeStateControllerProvider)
          .bonus('chronoDrop');
      expect(saved.highScore, 4);
      expect(saved.plays, 1);

      await tapKey(tester, 'chrono_drop-save');
      await settle(tester);
      expect(export.saved.single, 'chrono_drop_20261129');
      await tapKey(tester, 'chrono_drop-share');
      await settle(tester);
      expect(export.shared.single, 'chrono_drop_20261129.png');
      expect(tester.takeException(), isNull);

      await tester.drag(find.byType(ListView), const Offset(0, 2000));
      await settle(tester);
      await tapKey(tester, 'chrono-replay');
      await settle(tester);
      expect(run().phase, ChronoPhase.guessing);
      expect(run().streak, 0);
      expect(run().best, 4);
      expect(api.requests, hasLength(2));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('reveal flips to the year and blocks double answers', (
    tester,
  ) async {
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);

    expect(find.byKey(const Key('chrono-card-front')), findsOneWidget);
    await tapKey(tester, 'chrono-before');
    container
        .read(chronoDropControllerProvider.notifier)
        .guessSide(ChronoSide.after);
    expect(container.read(chronoDropControllerProvider).correct, isTrue);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('chrono-card-back')), findsOneWidget);
    expect(find.text('RIGHT · SPRING 2000'), findsOneWidget);
    await tester.pump(ChronoDropController.revealHold);
    await settle(tester);
    expect(container.read(chronoDropControllerProvider).streak, 1);
  });

  testWidgets('falls back to the local deck when the API is down', (
    tester,
  ) async {
    api.fail = true;
    setScreen(tester, kSmallSize, textScale: 1.3);
    final container = await pumpScreen(tester);

    final run = container.read(chronoDropControllerProvider);
    expect(run.phase, ChronoPhase.guessing);
    expect(run.isOffline, isTrue);
    expect(find.text('Offline deck'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('placing every card clears the deck', (tester) async {
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);
    final controller = container.read(chronoDropControllerProvider.notifier);
    ChronoDropState run() => container.read(chronoDropControllerProvider);

    // The refill only repeats cards, so five correct drops end the run.
    for (var i = 0; i < _years.length - 1; i++) {
      final card = run().dealt!;
      if (run().usesGaps) {
        var gap = 0;
        while (!run().timeline!.fitsGap(card, gap)) {
          gap++;
        }
        controller.guessGap(gap);
      } else {
        controller.guessSide(
          card.year < 2010 ? ChronoSide.before : ChronoSide.after,
        );
      }
      await tester.pump(ChronoDropController.revealHold);
      await settle(tester);
    }

    expect(run().clearedDeck, isTrue);
    expect(find.text('DECK CLEARED!'), findsOneWidget);
    expect(run().streak, 5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('timeline card exports at 1080x1920 with a long run', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1080, 1920);
    addTearDown(tester.view.reset);

    ChronoAnime anime(int year) => ChronoAnime(
      id: '$year',
      title: '$_longTitle $year',
      year: year,
      season: AnimeSeason.fall,
    );
    var timeline = ChronoTimeline.start(anime(2000));
    for (var year = 2001; year < 2015; year++) {
      timeline = timeline.insert(anime(year));
    }

    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: ArcadeTheme.light,
        home: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: ShareCardFrame(
              child: ChronoTimelineCard(
                timeline: timeline,
                streak: 14,
                missed: anime(1990),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('STREAK 14'), findsOneWidget);
    expect(find.text('+10 more on the timeline'), findsOneWidget);

    final bytes = await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(
        pixelRatio: ShareCardFrame.pixelRatio,
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data!.buffer.asByteData();
    });
    expect(bytes!.getUint32(16), 1080);
    expect(bytes.getUint32(20), 1920);
  });
}
