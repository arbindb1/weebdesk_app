import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/pass_and_play/data/pass_and_play_repository.dart';
import 'package:weebdesk_app/features/pass_and_play/pass_the_bomb/data/bomb_fallback_prompts.dart';
import 'package:weebdesk_app/features/pass_and_play/pass_the_bomb/data/bomb_prompt_repository.dart';
import 'package:weebdesk_app/features/pass_and_play/pass_the_bomb/domain/bomb_deck.dart';
import 'package:weebdesk_app/features/pass_and_play/pass_the_bomb/domain/bomb_pack.dart';
import 'package:weebdesk_app/features/pass_and_play/pass_the_bomb/presentation/pass_the_bomb_screen.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  // FakeApi answers this endpoint with a 404, so these run on the offline deck.
  Widget app() => ProviderScope(
    overrides: FakeApi().overrides,
    child: MaterialApp(
      theme: ArcadeTheme.light,
      home: const PassTheBombScreen(),
    ),
  );

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 200));
  }

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tapKey(tester, 'bomb-start');
    await tester.pump(const Duration(milliseconds: 200));
  }

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('a round plays through without overflow at $size x$scale', (
      tester,
    ) async {
      setScreen(tester, size, textScale: scale);
      await start(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('OFFLINE DECK', skipOffstage: false), findsNothing);
      expect(find.text('Offline deck'), findsOneWidget);
      expect(find.text('Passes: 0'), findsOneWidget);

      await tapKey(tester, 'bomb-pass');
      expect(find.text('Passes: 1'), findsOneWidget);

      // Still live just before the shortest possible fuse.
      await tester.pump(const Duration(seconds: 11));
      expect(find.text('BOOM!'), findsNothing);
      await tester.pump(const Duration(seconds: 18));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('BOOM!'), findsOneWidget);
      expect(find.text('1 pass survived this round'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tapKey(tester, 'bomb-next');
      expect(find.text('ROUND 2 / 5'), findsOneWidget);
      expect(find.text('Passes: 0'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('leaving mid-round defuses the bomb', (tester) async {
    setScreen(tester, kDesignSize);
    await start(tester);

    // System back returns to setup and cancels the fuse.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 60));

    expect(find.text('BOOM!'), findsNothing);
    expect(find.byKey(const Key('bomb-start')), findsOneWidget);
  });

  test('the deck deals every prompt once, then reshuffles', () {
    final prompts = bombFallbackPrompts.take(5).toList();
    final deck = BombDeck(prompts, Random(1));

    final first = [for (var i = 0; i < 5; i++) deck.next()];
    expect(first.toSet(), prompts.toSet());
    final sixth = deck.next();
    expect(sixth, isNot(same(first.last)));
    expect(prompts, contains(sixth));
  });

  test('offline deck has 20 cards and keeps every pack playable', () {
    expect(bombFallbackPrompts, hasLength(20));
    for (final pack in BombPack.defaults) {
      final deck = bombFallbackDeck(pack.slug);
      expect(deck.length, greaterThanOrEqualTo(3));
      expect(deck.first.minFuseSeconds, pack.minFuseSeconds);
      expect(deck.first.maxFuseSeconds, pack.maxFuseSeconds);
      expect(deck.every((p) => p.exampleAnswers.isNotEmpty), isTrue);
    }
  });

  testWidgets('Judge Examples shows and hides the answers', (tester) async {
    setScreen(tester, kSmallSize, textScale: 1.3);
    await start(tester);
    expect(find.textContaining('e.g. '), findsNothing);
    await tapKey(tester, 'bomb-examples');
    expect(find.textContaining('e.g. '), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tapKey(tester, 'bomb-new-prompt');
    expect(find.textContaining('e.g. '), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test('the request asks for the chosen pack', () async {
    final api = FakeApi();
    final container = ProviderContainer(overrides: api.overrides);
    addTearDown(container.dispose);

    final load = await container
        .read(bombPromptRepositoryProvider)
        .load('genre_chaos');

    expect(load.offline, isTrue);
    expect(
      api.request('GET ${PassAndPlayRepository.bombPath}').queryParameters,
      {'pack': 'genre_chaos', 'count': 30},
    );
  });
}
