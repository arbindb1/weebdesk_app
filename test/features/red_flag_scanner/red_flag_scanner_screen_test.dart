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
import 'package:weebdesk_app/features/red_flag_scanner/application/red_flag_controller.dart';
import 'package:weebdesk_app/features/red_flag_scanner/domain/red_flag_archetype.dart';
import 'package:weebdesk_app/features/red_flag_scanner/domain/scan_result.dart';
import 'package:weebdesk_app/features/red_flag_scanner/presentation/red_flag_scanner_screen.dart';
import 'package:weebdesk_app/features/red_flag_scanner/presentation/widgets/red_flag_card.dart';

import '../../test_utils/fake_api.dart' show MemoryTokenStore;
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

Map<String, Object?> _character(int id) => {
  'id': id,
  'name': 'Character $id With A Very Long Family Name',
  'image_url': null,
  'anime': 'Anime $id With A Very Long Subtitle That Keeps Going',
};

Map<String, Object?> _scan(List<int> ids) => {
  'total': 95,
  'average': 19,
  'results': [
    for (final (i, id) in ids.indexed)
      {
        'character': _character(id),
        'score': i == 0 ? 95 : 0,
        'verdict': i == 0 ? 'Run' : 'Green flag',
        // Laravel encodes an empty flag map as a list.
        'flags': i == 0
            ? {'yandere': 40, 'stalker': 30, 'violent': 25}
            : <Object>[],
      },
  ],
};

/// Mirrors the Laravel red-flag endpoints: five characters per call, the next
/// five on each later call, and no server-side search.
class _FakeRedFlagApi implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final failOnce = <String>{};
  var _batches = 0;

  List<RequestOptions> get characterRequests => [
    for (final r in requests)
      if (r.path.endsWith('characters')) r,
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = options.path.split('/').last;
    if (failOnce.remove(path)) return _json({'message': 'Nope'}, 500);

    if (path == 'characters') {
      final first = _batches++ * 5 + 1;
      return _json({
        'data': [for (var id = first; id < first + 5; id++) _character(id)],
      });
    }
    final ids = ((options.data as Map)['character_ids'] as List).cast<int>();
    return _json({'data': _scan(ids)});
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
  late _FakeRedFlagApi api;
  late _FakeExport export;

  setUp(() async {
    await initTestHive();
    api = _FakeRedFlagApi();
    export = _FakeExport();
  });
  tearDown(tearDownTestHive);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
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
          home: const RedFlagScannerScreen(),
        ),
      ),
    );
    await settle(tester);
    return ProviderScope.containerOf(
      tester.element(find.byType(RedFlagScannerScreen)),
    );
  }

  /// Picks through the controller where the list is too short to tap.
  Future<void> pickFive(WidgetTester tester, ProviderContainer c) async {
    final controller = c.read(redFlagControllerProvider.notifier);
    c
        .read(redFlagControllerProvider)
        .pool
        .values
        .take(5)
        .forEach(controller.add);
    await settle(tester);
  }

  testWidgets('pick five, scan, persist, save, share, restart', (tester) async {
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);
    expect(find.text('PICK 5 MORE'), findsOneWidget);

    for (var id = 1; id <= 5; id++) {
      final row = find.byKey(Key('red-flag-character-$id'));
      await tester.scrollUntilVisible(
        row,
        100,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(row);
      await tester.pump();
      await tester.tap(row);
      await settle(tester);
    }

    // Tapping a slot removes that pick.
    await tester.tap(find.byKey(const Key('red-flag-slot-0')));
    await settle(tester);
    expect(find.text('PICK 1 MORE'), findsOneWidget);
    final first = container.read(redFlagControllerProvider).pool[1]!;
    container.read(redFlagControllerProvider.notifier).add(first);
    await settle(tester);

    await tester.tap(find.text('SCAN MY TASTE'));
    await settle(tester);

    final scan = api.requests.last;
    expect(scan.method, 'POST');
    expect(scan.path, '/api/v1/arcade/red-flag/scan');
    expect(scan.data, {
      'character_ids': [2, 3, 4, 5, 1],
    });
    expect(scan.headers['X-Guest-UUID'], isNotEmpty);
    expect(find.text('YANDERE MAGNET'), findsOneWidget);
    expect(find.text('19%'), findsOneWidget);
    expect(
      container.read(arcadeStateControllerProvider).redFlag.archetypeId,
      'yandere-magnet',
    );
    expect(find.byKey(const Key('passport-unlock-banner')), findsNothing);

    await tester.tap(find.byKey(const Key('red-flag-save')));
    await settle(tester);
    expect(export.saved.single, startsWith('red_flag_'));
    expect(find.text('Saved to your gallery.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('red-flag-share')));
    await settle(tester);
    expect(export.shared.single, endsWith('.png'));

    // Let the snackbar leave so it does not cover the restart button.
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await tester.tap(find.byKey(const Key('red-flag-restart')));
    await settle(tester);
    expect(find.text('PICK 5 MORE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search is debounced and filters the pool', (tester) async {
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);
    final field = find.byKey(const Key('red-flag-search'));

    await tester.enterText(field, 'Anime');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(field, 'Anime 7');
    expect(api.characterRequests, hasLength(1));
    await tester.pump(RedFlagController.debounce);
    await settle(tester);

    expect(api.characterRequests, hasLength(2));
    expect(api.characterRequests.last.queryParameters, {'search': 'Anime 7'});
    expect(container.read(redFlagControllerProvider).visible.single.id, 7);
  });

  testWidgets('failed load and scan can be retried', (tester) async {
    setScreen(tester, kDesignSize);
    api.failOnce.add('characters');
    final container = await pumpScreen(tester);
    expect(find.text('Something went wrong.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('red-flag-more')));
    await settle(tester);

    await pickFive(tester, container);
    api.failOnce.add('scan');
    await tester.tap(find.byKey(const Key('red-flag-scan')));
    await settle(tester);
    expect(find.text('Something went wrong.'), findsOneWidget);
    expect(container.read(redFlagControllerProvider).picks, hasLength(5));

    await tester.tap(find.byKey(const Key('red-flag-scan')));
    await settle(tester);
    expect(find.text('YANDERE MAGNET'), findsOneWidget);
  });

  testWidgets('the fourth stamp shows the passport banner', (tester) async {
    setScreen(tester, kDesignSize);
    final container = await pumpScreen(tester);
    final arcade = container.read(arcadeStateControllerProvider.notifier);
    await arcade.finishDailyDrop(won: false);
    await arcade.submitMalClashScore(3);
    await arcade.crownArenaChampion('Anime');

    await pickFive(tester, container);
    await tester.tap(find.byKey(const Key('red-flag-scan')));
    await settle(tester);

    expect(find.byKey(const Key('passport-unlock-banner')), findsOneWidget);
  });

  test('no flags falls back to the wholesome archetype', () {
    const result = ScanResult(average: 0, results: []);
    expect(RedFlagArchetype.of(result), RedFlagArchetype.greenFlag);
  });

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (const Size(360, 640), 1.3),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('no overflow at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      final container = await pumpScreen(tester);
      await pickFive(tester, container);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('red-flag-scan')));
      await settle(tester);
      expect(container.read(redFlagControllerProvider).result, isNotNull);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('result card exports at 1080x1920', (tester) async {
    final result = ScanResult.fromJson(
      jsonDecode(jsonEncode(_scan([1, 2, 3, 4, 5]))) as Map<String, dynamic>,
    );
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1080, 1920);
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    for (final archetype in [
      RedFlagArchetype.greenFlag,
      ...RedFlagArchetype.byTag.values,
    ]) {
      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: ShareCardFrame(
              child: RedFlagCard(result: result, archetype: archetype),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }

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
