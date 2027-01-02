import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/network/dio_client.dart';
import 'package:weebdesk_app/core/sharing/image_saver.dart';
import 'package:weebdesk_app/core/sharing/image_sharer.dart';
import 'package:weebdesk_app/core/sharing/share_card_frame.dart';
import 'package:weebdesk_app/core/sharing/share_card_renderer.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state_controller.dart';
import 'package:weebdesk_app/features/mal_clash/application/mal_clash_controller.dart';
import 'package:weebdesk_app/features/mal_clash/domain/clash_round.dart';
import 'package:weebdesk_app/features/mal_clash/presentation/mal_clash_screen.dart';
import 'package:weebdesk_app/features/mal_clash/presentation/widgets/clash_result_card.dart';

import '../../test_utils/fake_api.dart' show MemoryTokenStore;
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';
import 'package:weebdesk_app/core/network/token_store.dart';

const _longTitle =
    'That Time I Got Reincarnated as a Slime Season 3 Part 2 The Very Long Subtitle';

/// Mirrors the Laravel resources. "higher" is always the right answer.
class _FakeClashApi implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  bool failNextGuess = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (options.method == 'GET') {
      final stat = options.queryParameters['stat'] as String;
      return _json({
        'data': [
          for (var i = 0; i < 10; i++)
            {
              'stat': stat,
              'left': {
                'id': i * 2 + 1,
                'title': _longTitle,
                'image_url': null,
                'value': stat == 'score' ? '7.50' : 1234567,
              },
              'right': {
                'id': i * 2 + 2,
                'title': 'Right $i',
                'image_url': null,
              },
            },
        ],
      });
    }
    if (failNextGuess) {
      failNextGuess = false;
      return _json({'message': 'Nope'}, 500);
    }
    final body = options.data as Map<String, dynamic>;
    return _json({
      'data': {
        'correct': body['guess'] == 'higher',
        'stat': body['stat'],
        'left_value': 7.5,
        'right_value': 8,
      },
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
  late _FakeClashApi api;
  late _FakeExport export;

  setUp(() async {
    await initTestHive();
    api = _FakeClashApi();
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
        ],
        child: MaterialApp(
          theme: ArcadeTheme.light,
          home: const MalClashScreen(),
        ),
      ),
    );
    await settle(tester);
    return ProviderScope.containerOf(
      tester.element(find.byType(MalClashScreen)),
    );
  }

  Future<void> guess(WidgetTester tester, String which) async {
    await tester.tap(find.byKey(Key('mal-clash-$which')));
    await settle(tester);
    await tester.pump(MalClashController.revealHold);
    await settle(tester);
  }

  testWidgets('three correct rounds, game over, save, share, replay', (
    tester,
  ) async {
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);

    for (var i = 0; i < 3; i++) {
      await guess(tester, 'higher');
      expect(container.read(malClashControllerProvider).streak, i + 1);
    }
    await guess(tester, 'lower');

    expect(find.text('GAME OVER'), findsOneWidget);
    expect(find.text('Streak 3 · New best!'), findsOneWidget);
    expect(container.read(arcadeStateControllerProvider).malClash.highScore, 3);

    await tester.tap(find.byKey(const Key('mal-clash-save')));
    await settle(tester);
    expect(export.saved.single, startsWith('mal_clash_'));
    expect(find.text('Saved to your gallery.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mal-clash-share')));
    await settle(tester);
    expect(export.shared.single, endsWith('.png'));

    await tester.tap(find.byKey(const Key('mal-clash-replay')));
    await settle(tester);
    expect(find.text('GAME OVER'), findsNothing);
    expect(container.read(malClashControllerProvider).streak, 0);
    expect(find.byKey(const Key('mal-clash-higher')), findsOneWidget);
    expect(tester.takeException(), isNull);

    final guid = api.requests.first.headers['X-Guest-UUID'] as String;
    expect(guid, isNotEmpty);
    expect(
      api.requests.every((r) => r.headers['X-Guest-UUID'] == guid),
      isTrue,
    );
    expect(api.requests.last.queryParameters['stat'], 'score');
    expect(api.requests.firstWhere((r) => r.method == 'POST').data, {
      'stat': 'score',
      'left_id': 1,
      'right_id': 2,
      'guess': 'higher',
    });
  });

  testWidgets('switching stat starts a new run for that stat', (tester) async {
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);
    await guess(tester, 'higher');

    for (final stat in [ClashStat.members, ClashStat.favorites]) {
      await tester.tap(find.byKey(Key('mal-clash-stat-${stat.name}')));
      await settle(tester);
      expect(api.requests.last.queryParameters['stat'], stat.name);
      expect(container.read(malClashControllerProvider).streak, 0);
      expect(find.text('1,234,567'), findsOneWidget);
    }
  });

  testWidgets('a failed guess keeps the round and streak', (tester) async {
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);
    await guess(tester, 'higher');
    final round = container.read(malClashControllerProvider).round;

    api.failNextGuess = true;
    await guess(tester, 'higher');

    final run = container.read(malClashControllerProvider);
    expect(run.phase, ClashPhase.guessing);
    expect(run.streak, 1);
    expect(run.round, same(round));
    expect(find.text('Something went wrong.'), findsOneWidget);
  });

  for (final size in [kDesignSize, kSmallSize]) {
    testWidgets('no overflow at $size with 1.3 text, incl. game over', (
      tester,
    ) async {
      setScreen(tester, size, textScale: 1.3);
      await pumpScreen(tester);
      expect(tester.takeException(), isNull);

      await guess(tester, 'lower');
      expect(find.text('GAME OVER'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('result card exports at 1080x1920', (tester) async {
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
            child: ClashResultCard(
              run: ClashRunState(
                streak: 9999,
                round: ClashRound(
                  stat: ClashStat.members,
                  left: ClashAnime(id: 1, title: _longTitle),
                  right: ClashAnime(id: 2, title: _longTitle),
                ),
                result: ClashResult(
                  correct: false,
                  leftValue: 4000000,
                  rightValue: 3999999,
                ),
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
