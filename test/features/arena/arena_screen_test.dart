import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
import 'package:weebdesk_app/features/arena/application/arena_controller.dart';
import 'package:weebdesk_app/features/arena/application/arena_run_state.dart';
import 'package:weebdesk_app/features/arena/domain/arena_tree.dart';
import 'package:weebdesk_app/features/arena/presentation/arena_screen.dart';
import 'package:weebdesk_app/features/arena/presentation/widgets/champion_card.dart';

import '../../test_utils/fake_api.dart' show MemoryTokenStore;
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

Map<String, Object?> _anime(int id) => {
  'id': id,
  'title': 'Anime $id With A Very Long Subtitle That Keeps Going',
  'image_url': null,
};

/// Mirrors the Laravel arena endpoints. The crowd always backs the left side,
/// and `next-round` reorders winners like the server's shuffle.
class _FakeArenaApi implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final failOnce = <String>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = options.path.split('/').last;
    if (failOnce.remove(path)) return _json({'message': 'Nope'}, 500);

    switch (path) {
      case 'bracket':
        return _json({
          'data': {
            'pairs': _pairs([1, 2, 3, 4, 5, 6, 7, 8]),
          },
        });
      case 'vote':
        final body = options.data as Map<String, dynamic>;
        return _json({
          'data': {'winner_id': body['left_id']},
        });
      default:
        final ids = ((options.data as Map)['winner_ids'] as List).cast<int>();
        return _json({
          'data': ids.length == 1
              ? {'champion': _anime(ids.single)}
              : {'pairs': _pairs(ids.reversed.toList())},
        });
    }
  }

  List<Object> _pairs(List<int> ids) => [
    for (var i = 0; i + 1 < ids.length; i += 2)
      {'left': _anime(ids[i]), 'right': _anime(ids[i + 1])},
  ];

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
  late _FakeArenaApi api;
  late _FakeExport export;

  setUp(() async {
    await initTestHive();
    api = _FakeArenaApi();
    export = _FakeExport();
  });
  tearDown(tearDownTestHive);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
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
        child: MaterialApp(theme: ArcadeTheme.light, home: const ArenaScreen()),
      ),
    );
    await settle(tester);
    return ProviderScope.containerOf(tester.element(find.byType(ArenaScreen)));
  }

  Future<void> pick(WidgetTester tester, [String side = 'right']) async {
    await tester.tap(find.byKey(Key('arena-$side')));
    await settle(tester);
    await tester.pump(ArenaController.advanceHold);
    await settle(tester);
  }

  testWidgets('seven picks crown a champion, then save, share, restart', (
    tester,
  ) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);

    for (final label in [
      'QUARTERFINALS 1/4',
      'QUARTERFINALS 2/4',
      'QUARTERFINALS 3/4',
      'QUARTERFINALS 4/4',
      'SEMIFINALS 1/2',
      'SEMIFINALS 2/2',
      'FINAL 1/1',
    ]) {
      expect(find.text(label), findsOneWidget);
      await pick(tester);
    }

    final run = container.read(arenaControllerProvider);
    expect(run.phase, ArenaPhase.champion);
    expect(find.byKey(const Key('arena-card')), findsOneWidget);
    expect(
      container.read(arcadeStateControllerProvider).arena.championId,
      run.champion!.title,
    );
    expect(
      haptics.where((h) => h == 'HapticFeedbackType.mediumImpact'),
      hasLength(7),
    );
    expect(haptics, contains('HapticFeedbackType.heavyImpact'));

    // Slot i of each tree column is fed by slots 2i and 2i+1 before it.
    final columns = arenaTreeColumns(run.rounds);
    expect(columns.map((c) => c.length), [8, 4, 2, 1]);
    for (var c = 1; c < columns.length; c++) {
      for (final (i, winner) in columns[c].indexed) {
        expect([
          columns[c - 1][i * 2].id,
          columns[c - 1][i * 2 + 1].id,
        ], contains(winner.id));
      }
    }

    await tester.tap(find.byKey(const Key('arena-save')));
    await settle(tester);
    expect(export.saved.single, startsWith('arena_'));
    expect(find.text('Saved to your gallery.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('arena-share')));
    await settle(tester);
    expect(export.shared.single, endsWith('.png'));

    // Let the snackbar leave so it does not cover the restart button.
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await tester.tap(find.byKey(const Key('arena-restart')));
    await settle(tester);
    expect(find.text('QUARTERFINALS 1/4'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final guid = api.requests.first.headers['X-Guest-UUID'] as String;
    expect(guid, isNotEmpty);
    expect(
      api.requests.every((r) => r.headers['X-Guest-UUID'] == guid),
      isTrue,
    );
    expect(api.requests.first.queryParameters['size'], 8);
    expect(api.requests[1].data, {'left_id': 1, 'right_id': 2, 'picked_id': 2});
  });

  testWidgets('failed requests keep the picks and can be retried', (
    tester,
  ) async {
    setScreen(tester, kDesignSize);
    api.failOnce.add('bracket');
    final container = await pumpScreen(tester);
    await tester.tap(find.byKey(const Key('arena-retry')));
    await settle(tester);

    api.failOnce.add('vote');
    await pick(tester);
    expect(find.text('QUARTERFINALS 1/4'), findsOneWidget);
    expect(find.text('Something went wrong.'), findsOneWidget);

    api.failOnce.add('next-round');
    for (var i = 0; i < 4; i++) {
      await pick(tester);
    }
    expect(
      container.read(arenaControllerProvider).phase,
      ArenaPhase.loadFailed,
    );

    await tester.tap(find.byKey(const Key('arena-retry')));
    await settle(tester);
    expect(find.text('SEMIFINALS 1/2'), findsOneWidget);
  });

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (const Size(360, 640), 1.3),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('no overflow at $size x$scale through champion', (
      tester,
    ) async {
      setScreen(tester, size, textScale: scale);
      final container = await pumpScreen(tester);
      expect(tester.takeException(), isNull);

      for (var i = 0; i < 7; i++) {
        await pick(tester, 'left');
      }
      expect(
        container.read(arenaControllerProvider).phase,
        ArenaPhase.champion,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('champion card exports at 1080x1920', (tester) async {
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);
    for (var i = 0; i < 7; i++) {
      await pick(tester);
    }
    final run = container.read(arenaControllerProvider);

    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1080, 1920);
    final key = GlobalKey();
    await tester.pumpWidget(
      Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: key,
          child: ShareCardFrame(
            child: ChampionCard(champion: run.champion!, rounds: run.rounds),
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
