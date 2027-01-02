import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/network/dio_client.dart';
import 'package:weebdesk_app/core/network/token_store.dart';
import 'package:weebdesk_app/core/sharing/image_saver.dart';
import 'package:weebdesk_app/core/sharing/image_sharer.dart';
import 'package:weebdesk_app/core/sharing/share_card_renderer.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state_controller.dart';
import 'package:weebdesk_app/core/storage/arcade_state/date_key.dart';
import 'package:weebdesk_app/features/daily_drop/data/clip_player.dart';
import 'package:weebdesk_app/features/daily_drop/presentation/daily_drop_screen.dart';
import 'package:weebdesk_app/features/daily_drop/presentation/widgets/daily_drop_result_card.dart';

import '../../test_utils/fake_api.dart' show MemoryTokenStore;
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';
import 'daily_drop_fakes.dart';

class _FakeRenderer implements ShareCardRenderer {
  final cards = <Widget>[];

  @override
  Future<Uint8List> renderPng(
    BuildContext context,
    Widget card, {
    List<ImageProvider> precache = const [],
  }) async {
    cards.add(card);
    return Uint8List.fromList(const [1, 2, 3]);
  }
}

class _FakeSaver implements ImageSaver {
  final names = <String>[];

  @override
  Future<SaveImageResult> saveImage(
    Uint8List bytes, {
    required String name,
  }) async {
    names.add(name);
    return SaveImageResult.saved;
  }
}

class _FakeSharer implements ImageSharer {
  final fileNames = <String>[];

  @override
  Future<void> shareImage(
    Uint8List bytes, {
    required String fileName,
    Rect? origin,
  }) async {
    fileNames.add(fileName);
  }
}

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  late FakeDailyDropApi api;
  late FakePlayerFactory players;
  late _FakeRenderer renderer;
  late _FakeSaver saver;
  late _FakeSharer sharer;
  late ProviderContainer container;

  Widget app() {
    api = FakeDailyDropApi();
    players = FakePlayerFactory();
    renderer = _FakeRenderer();
    saver = _FakeSaver();
    sharer = _FakeSharer();
    container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 29, 10)),
        httpClientAdapterProvider.overrideWithValue(api),
        tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
        clipPlayerFactoryProvider.overrideWithValue(players.call),
        shareCardRendererProvider.overrideWithValue(renderer),
        imageSaverProvider.overrideWithValue(saver),
        imageSharerProvider.overrideWithValue(sharer),
      ],
    );
    addTearDown(container.dispose);
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: ArcadeTheme.light,
        home: const DailyDropScreen(),
      ),
    );
  }

  DailyDropState progress() =>
      container.read(arcadeStateControllerProvider).dailyDrop;

  Future<void> guess(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('guess-input')), text);
    await tester.tap(find.byKey(const Key('guess-button')));
    await tester.pumpAndSettle();
  }

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('play view fits at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('clip-0')), findsOneWidget);
      expect(find.byKey(const Key('guess-button')), findsOneWidget);
    });
  }

  testWidgets('loads with guest header and pre-buffers three clips', (
    tester,
  ) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    final get = api.requests.single;
    expect(get.path, '/api/v1/arcade/daily-drop');
    expect(get.headers['X-Guest-UUID'], isA<String>());
    expect(players.players, hasLength(3));
    expect(progress().puzzleId, 'p-42');
  });

  testWidgets('wrong guess unlocks the 2s clip; skip unlocks 4s', (
    tester,
  ) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await guess(tester, 'Naruto');
    expect(progress().guesses, ['Naruto']);
    expect(find.bySemanticsLabel('2s clip, play'), findsOneWidget);
    expect(find.bySemanticsLabel('4s clip, locked'), findsOneWidget);

    await tester.tap(find.byKey(const Key('skip-button')));
    await tester.pumpAndSettle();
    expect(progress().guesses, ['Naruto', '']);
    expect(find.bySemanticsLabel('4s clip, play'), findsOneWidget);
    expect((api.requests.last.data as Map)['skipped'], isTrue);

    await guess(tester, 'Bleach');
    expect(find.byKey(const Key('clue-0')), findsOneWidget);
    expect(find.text('Bones'), findsOneWidget);
  });

  testWidgets('failed request does not consume a guess', (tester) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    api.guessFailure = 500;
    await guess(tester, 'Naruto');

    expect(progress().guesses, isEmpty);
    expect(find.byKey(const Key('guess-error')), findsOneWidget);
  });

  testWidgets('correct guess shows the card, updates streak, and exports', (
    tester,
  ) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await guess(tester, 'Naruto');
    await guess(tester, 'Fullmetal Alchemist: Brotherhood');

    expect(progress().status, DailyDropStatus.won);
    expect(progress().streak, 1);
    expect(find.byKey(const Key('daily-drop-card')), findsOneWidget);
    expect(find.textContaining('🟥🟩⬛⬛⬛⬛'), findsOneWidget);
    expect(find.text('2/6'), findsOneWidget);
    expect(players.players.every((p) => p.disposed), isTrue);

    await tester.tap(find.byKey(const Key('daily-drop-share-button')));
    await tester.pumpAndSettle();
    expect(sharer.fileNames, ['daily_drop_20261129.png']);
    expect(renderer.cards.single, isA<DailyDropResultCard>());

    await tester.tap(find.byKey(const Key('daily-drop-save-button')));
    await tester.pumpAndSettle();
    expect(saver.names, ['daily_drop_20261129']);
    expect(find.text('Saved to your gallery.'), findsOneWidget);
  });

  for (final (size, scale) in [(kSmallSize, 1.0), (kSmallSize, 1.3)]) {
    testWidgets('result view fits at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await guess(tester, 'Fullmetal Alchemist: Brotherhood');

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('daily-drop-share-button')), findsOneWidget);
    });
  }

  testWidgets('six misses lose and reset the streak', (tester) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    for (var i = 0; i < 6; i++) {
      await guess(tester, 'Wrong $i');
    }
    expect(progress().status, DailyDropStatus.lost);
    expect(progress().streak, 0);
    expect(find.text('X/6'), findsOneWidget);
  });
}
