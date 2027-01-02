import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/pass_and_play/forehead_charades/data/charades_fallback_cards.dart';
import 'package:weebdesk_app/features/pass_and_play/forehead_charades/data/charades_repository.dart';
import 'package:weebdesk_app/features/pass_and_play/forehead_charades/data/charades_tilt_source.dart';
import 'package:weebdesk_app/features/pass_and_play/forehead_charades/domain/charades_deck.dart';
import 'package:weebdesk_app/features/pass_and_play/forehead_charades/domain/charades_card.dart';
import 'package:weebdesk_app/features/pass_and_play/forehead_charades/domain/charades_deck_option.dart';
import 'package:weebdesk_app/features/pass_and_play/forehead_charades/domain/charades_reward.dart';
import 'package:weebdesk_app/features/pass_and_play/forehead_charades/domain/tilt_detector.dart';
import 'package:weebdesk_app/features/pass_and_play/forehead_charades/presentation/forehead_charades_screen.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

/// The same screen turned sideways.
const Size kLandscape = Size(844, 390);
const Size kSmallLandscape = Size(568, 320);

void main() {
  late StreamController<double> tilt;
  late List<MethodCall> chrome;

  setUp(() async {
    await initTestHive();
    tilt = StreamController<double>.broadcast(sync: true);
    chrome = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method.startsWith('SystemChrome.')) chrome.add(call);
          return null;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    await tilt.close();
    await tearDownTestHive();
  });

  // FakeApi answers this endpoint with a 404, so these run on the offline deck.
  Widget app({List<Override> extra = const []}) => ProviderScope(
    overrides: [
      ...FakeApi().overrides,
      ...extra,
      charadesTiltSourceProvider.overrideWithValue(() => tilt.stream),
    ],
    child: MaterialApp(
      theme: ArcadeTheme.light,
      home: const ForeheadCharadesScreen(),
    ),
  );

  List<Object?> orientations() =>
      chrome
              .lastWhere(
                (c) => c.method == 'SystemChrome.setPreferredOrientations',
              )
              .arguments
          as List<Object?>;

  Future<void> wait(WidgetTester tester, int milliseconds) =>
      tester.pump(Duration(milliseconds: milliseconds));

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await wait(tester, 200);
  }

  Future<void> openRound(WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tapKey(tester, 'charades-start');
    await wait(tester, 200);
  }

  Future<void> countDown(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await wait(tester, 1000);
    }
  }

  void expectScore(int score) =>
      expect(find.text('Score $score'), findsOneWidget);

  for (final (portrait, landscape, scale) in [
    (kDesignSize, kLandscape, 1.0),
    (kSmallSize, kSmallLandscape, 1.3),
  ]) {
    testWidgets('a round plays by tapping without overflow at $portrait', (
      tester,
    ) async {
      setScreen(tester, portrait, textScale: scale);
      await openRound(tester);
      expect(orientations(), [
        'DeviceOrientation.landscapeLeft',
        'DeviceOrientation.landscapeRight',
      ]);

      tester.view.physicalSize = landscape;
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Offline deck'), findsOneWidget);

      await tapKey(tester, 'charades-tap-start');
      expect(find.text('3'), findsOneWidget);
      await countDown(tester);
      expectScore(0);
      expect(find.text('60s'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tapAt(Offset(landscape.width * 0.75, landscape.height / 2));
      await tester.pump();
      expect(find.text('CORRECT!'), findsOneWidget);
      // A second tap during the flash is ignored.
      await tester.tapAt(Offset(landscape.width * 0.75, landscape.height / 2));
      await wait(tester, 750);
      expectScore(1);

      await tester.tapAt(Offset(landscape.width * 0.25, landscape.height / 2));
      await tester.pump();
      expect(find.text('PASS'), findsOneWidget);
      await wait(tester, 750);
      expect(tester.takeException(), isNull);

      for (var i = 0; i < 60; i++) {
        await wait(tester, 1000);
      }
      // Still sideways for a frame while the screen turns back.
      expect(tester.takeException(), isNull);
      expect(orientations(), ['DeviceOrientation.portraitUp']);
      tester.view.physicalSize = portrait;
      await tester.pump();

      expect(find.text('1 Correct • 1 Passed'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tapKey(tester, 'charades-change-deck');
      expect(find.byKey(const Key('charades-start')), findsOneWidget);
      await wait(tester, 100);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('tilts score once per nod', (tester) async {
    setScreen(tester, kLandscape);
    await openRound(tester);

    // Upright for 0.8s starts the countdown without a tap.
    tilt.add(0.5);
    await wait(tester, 700);
    expect(find.text('3'), findsNothing);
    await wait(tester, 100);
    expect(find.text('3'), findsOneWidget);
    await countDown(tester);

    // Screen to the floor: correct. Holding it there does not repeat.
    tilt.add(0);
    tilt.add(-8);
    await tester.pump();
    expect(find.text('CORRECT!'), findsOneWidget);
    await wait(tester, 750);
    tilt.add(-8);
    await tester.pump();
    expectScore(1);
    expect(find.text('CORRECT!'), findsNothing);

    // Back upright, then screen to the ceiling: pass.
    tilt.add(1);
    tilt.add(8);
    await tester.pump();
    expect(find.text('PASS'), findsOneWidget);
    await wait(tester, 750);
    expectScore(1);
    await wait(tester, 100);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('swiping right scores and left passes, once per swipe', (
    tester,
  ) async {
    setScreen(tester, kLandscape);
    await openRound(tester);
    await tapKey(tester, 'charades-tap-start');
    await countDown(tester);
    const centre = Offset(422, 195);

    // A live drag shows which way the card will count.
    final drag = await tester.startGesture(centre);
    await drag.moveBy(const Offset(60, 0));
    await drag.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(find.byKey(const Key('charades-cue-correct')), findsOneWidget);
    await drag.up();
    await tester.pump();
    expect(find.text('CORRECT!'), findsOneWidget);

    // Swiping again while the verdict shows does nothing.
    await tester.dragFrom(centre, const Offset(200, 0));
    await wait(tester, 750);
    expectScore(1);

    await tester.dragFrom(centre, const Offset(-200, 0));
    await tester.pump();
    expect(find.text('PASS'), findsOneWidget);
    await wait(tester, 750);
    expectScore(1);

    // Too short to count.
    await tester.dragFrom(centre, const Offset(30, 0));
    await tester.pump();
    expect(find.text('CORRECT!'), findsNothing);
    expectScore(1);

    expect(tester.takeException(), isNull);
    // Leaving mid-round releases the orientation lock.
    await tester.pumpWidget(const SizedBox());
    expect(orientations(), isEmpty);
  });

  testWidgets('a broken sensor leaves taps working', (tester) async {
    setScreen(tester, kLandscape);
    await openRound(tester);

    tilt.addError(PlatformException(code: 'NO_SENSOR'));
    await tester.pump();
    await tapKey(tester, 'charades-tap-start');
    await countDown(tester);
    await tester.tapAt(const Offset(700, 200));
    await wait(tester, 750);

    expectScore(1);
    expect(tester.takeException(), isNull);
    await wait(tester, 100);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('backing out mid-round restores portrait', (tester) async {
    setScreen(tester, kLandscape);
    await openRound(tester);
    await tapKey(tester, 'charades-tap-start');

    await tester.binding.handlePopRoute();
    await wait(tester, 500);

    expect(find.byKey(const Key('charades-start')), findsOneWidget);
    expect(orientations(), ['DeviceOrientation.portraitUp']);
    expect(tilt.hasListener, isFalse);
    await wait(tester, 100);
    await tester.pumpWidget(const SizedBox());
    expect(orientations(), isEmpty);
  });

  test('the detector waits for neutral before each tilt', () {
    final detector = TiltDetector();

    expect(detector.read(-9), isNull, reason: 'not armed yet');
    expect(detector.read(0), isNull);
    expect(detector.read(-6), isNull, reason: 'under the threshold');
    expect(detector.read(-7), CharadesAction.correct);
    expect(detector.read(-9), isNull);
    expect(detector.read(4), isNull, reason: 'not yet neutral');
    expect(detector.read(8), isNull);
    expect(detector.read(0, busy: true), isNull);
    expect(detector.read(8), isNull, reason: 'flash readings do not arm');
    expect(detector.read(2), isNull);
    expect(detector.read(8), CharadesAction.pass);
  });

  test('the deck deals every card once, then reshuffles', () {
    final cards = charadesFallbackCards.take(5).toList();
    final deck = CharadesDeck(cards, Random(1));

    final first = [for (var i = 0; i < 5; i++) deck.next()];
    expect(first.toSet(), cards.toSet());
    expect(deck.next(), isNot(same(first.last)));
    expect(charadesFallbackCards, hasLength(20));
  });

  test('the deck request follows the Phase 4A contract', () async {
    final api = FakeApi();
    final container = ProviderContainer(overrides: api.overrides);
    addTearDown(container.dispose);
    final repo = container.read(charadesRepositoryProvider);

    final load = await repo.load('shonen_hits');

    expect(load.offline, isTrue);
    expect(api.request('GET ${CharadesRepository.deckPath}').queryParameters, {
      'category': 'shonen_hits',
      'count': 40,
    });
    expect(
      await repo.complete(
        idempotencyKey: 'charades_x',
        playersCount: 4,
        durationSeconds: 60,
        summary: const {},
      ),
      isNull,
      reason: 'a rejected completion is silent',
    );
  });

  test('server decks, cards and rewards parse', () {
    final deck = CharadesDeckOption.fromJson(const {
      'slug': 'mixed_all',
      'name': 'Mixed Bag',
      'description': 'A bit of everything.',
      'card_count': 120,
    });
    final card = CharadesCard.fromJson(const {
      'id': 's-rasengan',
      'label': 'Rasengan',
      'subtitle': 'Naruto',
      'hint': 'Spinning ball',
      'category_tag': 'attack',
      'image_url': null,
    });
    final reward = CharadesReward.fromJson(const {
      'match_record_id': 3,
      'xp_earned': 20,
      'coins_earned': 5,
      'already_recorded': false,
    });

    expect(deck.cardCount, 120);
    expect(
      (card.id, card.hint, card.categoryTag),
      ('s-rasengan', 'Spinning ball', 'attack'),
    );
    expect((reward.xp, reward.coins), (20, 5));
  });

  testWidgets('a finished round is completed once and shows the reward', (
    tester,
  ) async {
    setScreen(tester, kLandscape);
    final repo = _RecordingRepository();
    await tester.pumpWidget(
      app(extra: [charadesRepositoryProvider.overrideWithValue(repo)]),
    );
    await wait(tester, 100);
    await tapKey(tester, 'charades-players-more');
    await tapKey(tester, 'charades-start');
    await wait(tester, 200);
    await tapKey(tester, 'charades-tap-start');
    await countDown(tester);
    await tester.tapAt(const Offset(700, 200));
    await wait(tester, 750);
    for (var i = 0; i < 60; i++) {
      await wait(tester, 1000);
    }
    await wait(tester, 200);

    expect(repo.calls, hasLength(1));
    expect(repo.calls.single.$1, startsWith('charades_'));
    expect(repo.calls.single.$2, 5);
    expect(find.text('+20 XP'), findsOneWidget);
    expect(find.text('+5 Coins'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await wait(tester, 100);
    await tester.pumpWidget(const SizedBox());
  });
}

/// Offline cards, but the completion call succeeds and is recorded.
class _RecordingRepository extends CharadesRepository {
  _RecordingRepository() : super(Dio());

  final List<(String, int)> calls = [];

  @override
  Future<List<CharadesDeckOption>> fetchDecks() async => const [
    CharadesDeckOption.mixed,
  ];

  @override
  Future<CharadesCardLoad> load(String category) async =>
      const CharadesCardLoad(charadesFallbackCards);

  @override
  Future<CharadesReward?> complete({
    required String idempotencyKey,
    required int playersCount,
    required int durationSeconds,
    required Map<String, dynamic> summary,
  }) async {
    calls.add((idempotencyKey, playersCount));
    return const CharadesReward(xp: 20, coins: 5);
  }
}
