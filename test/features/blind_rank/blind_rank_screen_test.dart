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
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state_controller.dart';
import 'package:weebdesk_app/core/storage/arcade_state/date_key.dart';
import 'package:weebdesk_app/features/blind_rank/application/blind_rank_controller.dart';
import 'package:weebdesk_app/features/blind_rank/data/blind_rank_mock_deck.dart';
import 'package:weebdesk_app/features/blind_rank/data/blind_rank_repository.dart';
import 'package:weebdesk_app/features/blind_rank/domain/blind_rank_item.dart';
import 'package:weebdesk_app/features/blind_rank/presentation/blind_rank_screen.dart';
import 'package:weebdesk_app/features/blind_rank/presentation/widgets/blind_top5_card.dart';

import '../../test_utils/fake_api.dart' show MemoryTokenStore;
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

const _longTitle =
    'That Time I Got Reincarnated as a Slime Season 3 Part 2 The Very Long Subtitle';

/// Mirrors `GET /api/v1/arcade/blind-rank`.
class _FakeBlindRankApi implements HttpClientAdapter {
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
    final type = options.queryParameters['type'];
    final batch = requests.length;
    return _json({
      'data': [
        for (var i = 1; i <= 5; i++)
          type == 'character'
              ? {
                  'id': batch * 10 + i,
                  'name': 'Char $i',
                  'anime_title': _longTitle,
                  'image_url': null,
                }
              : {
                  'id': batch * 10 + i,
                  'title': i == 1 ? _longTitle : 'Anime $i',
                  'image_url': null,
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
  late _FakeBlindRankApi api;
  late _FakeExport export;

  setUp(() async {
    await initTestHive();
    api = _FakeBlindRankApi();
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
          blindRankMockDeckProvider.overrideWithValue(
            BlindRankMockDeck(random: Random(7)),
          ),
          clockProvider.overrideWithValue(() => DateTime(2026, 11, 29, 10)),
        ],
        child: MaterialApp(
          theme: ArcadeTheme.light,
          home: const BlindRankScreen(),
        ),
      ),
    );
    await settle(tester);
    return ProviderScope.containerOf(
      tester.element(find.byType(BlindRankScreen)),
    );
  }

  Future<void> lock(WidgetTester tester, int rank) async {
    final slot = find.byKey(Key('blind-rank-slot-$rank'));
    await tester.ensureVisible(slot);
    await tester.pump();
    await tester.tap(slot);
    await settle(tester);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('deal, lock all five, save, share, replay', (tester) async {
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);

    expect(api.requests.single.path, '/api/v1/arcade/blind-rank');
    expect(api.requests.single.queryParameters, {'type': 'anime', 'count': 5});
    expect(api.requests.single.headers['X-Guest-UUID'], isNotEmpty);
    expect(find.byKey(const Key('blind-rank-offline')), findsNothing);
    expect(find.text('CARD 1 OF 5'), findsOneWidget);

    // Item 1 -> #3. Taking #3 again does nothing.
    await lock(tester, 3);
    expect(find.text('CARD 2 OF 5'), findsOneWidget);
    await lock(tester, 3);
    expect(find.text('CARD 2 OF 5'), findsOneWidget);

    for (final rank in [1, 5, 2, 4]) {
      await lock(tester, rank);
    }

    final run = container.read(blindRankControllerProvider);
    expect(run.phase, BlindRankPhase.done);
    expect(run.round!.ranking.map((i) => i.title), [
      'Anime 2',
      'Anime 4',
      _longTitle,
      'Anime 5',
      'Anime 3',
    ]);
    expect(find.byKey(const Key('blind-rank-card')), findsOneWidget);
    expect(find.text('MY BLIND TOP 5'), findsOneWidget);
    expect(
      container.read(arcadeStateControllerProvider).bonus('blindRank').plays,
      1,
    );

    await tapKey(tester, 'blind_top5-save');
    expect(export.saved.single, 'blind_top5_20261129');
    expect(find.text('Saved to your gallery.'), findsOneWidget);

    await tapKey(tester, 'blind_top5-share');
    expect(export.shared.single, 'blind_top5_20261129.png');

    await tapKey(tester, 'blind-rank-replay');
    // A finished round is reported for XP and the streak.
    expect(
      api.requests.map((r) => r.path),
      contains('/api/v1/progression/record-match'),
    );
    expect(
      api.requests.where((r) => r.path.contains('/arcade/')),
      hasLength(2),
    );
    expect(
      container.read(blindRankControllerProvider).phase,
      BlindRankPhase.playing,
    );
    expect(find.text('CARD 1 OF 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Characters toggle deals a character deck', (tester) async {
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);
    await lock(tester, 1);

    await tapKey(tester, 'blind-rank-kind-characters');

    expect(api.requests.last.queryParameters['type'], 'character');
    final run = container.read(blindRankControllerProvider);
    expect(run.kind, BlindRankKind.characters);
    expect(run.round!.dealt, 0);
    expect(find.text('CHAR 1'), findsOneWidget);
  });

  testWidgets('API failure falls back to the local mock deck', (tester) async {
    api.fail = true;
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);

    final run = container.read(blindRankControllerProvider);
    expect(run.phase, BlindRankPhase.playing);
    expect(run.isOffline, isTrue);
    expect(run.round!.items.first.id, startsWith('m-a'));
    expect(find.byKey(const Key('blind-rank-offline')), findsOneWidget);
  });

  for (final size in [kDesignSize, kSmallSize]) {
    testWidgets('no overflow at $size with 1.3 text, play and result', (
      tester,
    ) async {
      setScreen(tester, size, textScale: 1.3);
      await pumpScreen(tester);
      expect(tester.takeException(), isNull);

      for (var rank = 1; rank <= 5; rank++) {
        await lock(tester, rank);
        expect(tester.takeException(), isNull);
      }
      expect(find.byKey(const Key('blind-rank-card')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('blind_top5-share')),
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('blind-rank-result')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('top 5 card exports at 1080x1920 with long titles', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1080, 1920);
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(
      Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: key,
          child: ShareCardFrame(
            child: BlindTop5Card(
              kind: BlindRankKind.characters,
              ranking: [
                for (var i = 0; i < 5; i++)
                  BlindRankItem(
                    id: '$i',
                    title: _longTitle,
                    subtitle: _longTitle,
                  ),
              ],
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
