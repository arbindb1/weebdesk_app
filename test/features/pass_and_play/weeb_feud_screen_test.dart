import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/pass_and_play/weeb_feud/application/weeb_feud_controller.dart';
import 'package:weebdesk_app/features/pass_and_play/weeb_feud/application/weeb_feud_state.dart';
import 'package:weebdesk_app/features/pass_and_play/weeb_feud/data/weeb_feud_fallback_questions.dart';
import 'package:weebdesk_app/features/pass_and_play/weeb_feud/data/weeb_feud_repository.dart';
import 'package:weebdesk_app/features/pass_and_play/weeb_feud/domain/weeb_feud_question.dart';
import 'package:weebdesk_app/features/pass_and_play/weeb_feud/domain/weeb_feud_settings.dart';
import 'package:weebdesk_app/features/pass_and_play/weeb_feud/presentation/weeb_feud_screen.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  // FakeApi answers this endpoint with a 404, so these run on the offline deck.
  Widget app() => ProviderScope(
    overrides: FakeApi().overrides,
    child: MaterialApp(theme: ArcadeTheme.light, home: const WeebFeudScreen()),
  );

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('a match plays through without overflow at $size x$scale', (
      tester,
    ) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(app());
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'feud-start');
      expect(find.text('Offline deck'), findsOneWidget);
      expect(find.text('Round 1 / 3'), findsOneWidget);

      for (var round = 1; round <= 3; round++) {
        // Face-off, peek, then three strikes and a steal.
        await tapKey(tester, 'feud-peek');
        expect(tester.takeException(), isNull);
        await tapKey(tester, 'feud-tile-0');
        await tapKey(tester, 'feud-control-0');
        for (var strike = 0; strike < 3; strike++) {
          await tapKey(tester, 'feud-strike');
        }
        expect(find.text('STEAL CHANCE!'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tapKey(tester, 'feud-steal-yes');
        expect(find.textContaining('(stolen!)'), findsOneWidget);
        await tapKey(tester, 'feud-reveal-rest');
        expect(tester.takeException(), isNull);
        await tapKey(tester, 'feud-next');
      }

      expect(find.textContaining('Round by round'), findsOneWidget);
      expect(find.text('Team Seinen wins!'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'feud-rematch');
      expect(find.text('Round 1 / 3'), findsOneWidget);
    });
  }

  testWidgets('the red X shows on a strike, then clears', (tester) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tapKey(tester, 'feud-start');
    await tapKey(tester, 'feud-control-0');

    await tester.tap(find.byKey(const Key('feud-strike')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('feud-strike-overlay')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.byKey(const Key('feud-strike-overlay')), findsNothing);
  });

  testWidgets('back mid-match asks before quitting', (tester) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tapKey(tester, 'feud-start');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Quit this match?'), findsOneWidget);
    await tapKey(tester, 'feud-quit');
    expect(find.byKey(const Key('feud-start')), findsOneWidget);
  });

  group('controller', () {
    late ProviderContainer container;
    late WeebFeudController controller;
    WeebFeudState state() => container.read(weebFeudControllerProvider);

    setUp(() async {
      container = ProviderContainer(overrides: FakeApi().overrides);
      addTearDown(container.dispose);
      container.listen(weebFeudControllerProvider, (_, _) {});
      controller = container.read(weebFeudControllerProvider.notifier);
      await controller.start();
    });

    int points(int i) => state().question.answers[i].points;

    test('a cleared board banks the pot, and the last tap can be undone', () {
      controller.takeControl(1);
      for (var i = 0; i < 6; i++) {
        controller.reveal(i);
      }
      expect(state().phase, FeudPhase.roundOver);
      final total = state().score(1);
      expect(total, greaterThan(0));

      controller.undoReveal(5);
      expect(state().phase, FeudPhase.playing);
      expect(state().score(1), 0);
      expect(state().pot, total - points(5));
    });

    test('a failed steal gives the pot to the controlling team', () {
      controller
        ..reveal(0)
        ..takeControl(0)
        ..strike()
        ..strike()
        ..strike();
      expect(state().phase, FeudPhase.steal);
      expect(state().activeTeam, 1);
      controller.stealFailed();
      expect(state().score(0), points(0));
      expect(state().score(1), 0);
    });

    test('the final round scores double', () {
      for (var round = 0; round < 2; round++) {
        controller
          ..takeControl(0)
          ..strike()
          ..strike()
          ..strike()
          ..stealFailed()
          ..nextRound();
      }
      expect(state().multiplier, 2);
      controller.reveal(1);
      expect(state().pot, 2 * points(1));
    });

    test('a blank team name falls back to the default', () {
      controller.quit();
      controller.setTeamName(0, '   ');
      expect(state().teamName(0), 'Team Shonen');
    });
  });

  test('offline deck has 6 full surveys and never repeats one', () {
    expect(weebFeudFallbackQuestions, hasLength(6));
    for (final q in weebFeudFallbackQuestions) {
      expect(q.answers, hasLength(6));
    }
    for (final c in FeudCategory.values) {
      final deck = weebFeudFallbackDeck(c, FeudDifficulty.all, 7, Random(1));
      expect(deck.toSet(), hasLength(6));
      if (c != FeudCategory.all) expect(deck.first.category, c.value);
    }
  });

  test('the request asks for the chosen filters and round count', () async {
    final api = FakeApi();
    final container = ProviderContainer(overrides: api.overrides);
    addTearDown(container.dispose);

    final load = await container
        .read(weebFeudRepositoryProvider)
        .load(FeudCategory.tropesMemes, FeudDifficulty.hard, 5);

    expect(load.offline, isTrue);
    expect(load.questions, hasLength(5));
    expect(api.request('GET ${WeebFeudRepository.path}').queryParameters, {
      'category': 'tropes_memes',
      'difficulty': 'hard',
      'count': 5,
    });
  });

  test('an API survey parses, ordered by rank', () {
    final question = WeebFeudQuestion.fromJson({
      'id': 4,
      'prompt': 'Name one.',
      'category': 'shonen',
      'difficulty': 'easy',
      'answers': [
        {'rank': 2, 'label': 'B', 'points': 10},
        {
          'rank': 1,
          'label': 'A',
          'points': '40',
          'aliases': ['a'],
        },
      ],
    });
    expect([for (final a in question.answers) a.label], ['A', 'B']);
    expect(question.answers.first.points, 40);
    expect(question.answers.last.aliases, isEmpty);
  });
}
