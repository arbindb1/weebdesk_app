import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state_controller.dart';
import 'package:weebdesk_app/features/mascot/domain/mascot_models.dart';
import 'package:weebdesk_app/features/mascot/presentation/widgets/mascot_avatar.dart';
import 'package:weebdesk_app/features/seal_clash/domain/seal_game.dart';
import 'package:weebdesk_app/features/seal_clash/presentation/seal_clash_screen.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

const _seed = 5;

Finder _key(String k) => find.byKey(Key(k));

/// Lets time pass in small steps, so chained timers all run.
Future<void> _wait(WidgetTester tester, int ms) async {
  for (var i = 0; i < ms; i += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _watch(WidgetTester tester, SealGame twin) => _wait(
  tester,
  1000 + twin.chain.length * (twin.showTime.inMilliseconds + 200),
);

String? _expression(WidgetTester tester) => tester
    .widget<MascotAvatar>(_key('seal-fighter'))
    .loadout[MascotSlot.expression];

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  Future<(FakeApi, ProviderContainer)> open(WidgetTester tester) async {
    final api = FakeApi();
    final container = ProviderContainer(overrides: api.overrides);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ArcadeTheme.light,
          home: SealClashScreen(random: Random(_seed)),
        ),
      ),
    );
    // Lets the first progression refresh answer.
    await tester.pump(const Duration(milliseconds: 10));
    return (api, container);
  }

  Future<void> start(WidgetTester tester) async {
    await tester.tap(_key('seal-start'));
    await tester.pump();
  }

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('a whole run fits $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      final (api, container) = await open(tester);
      // The same random, so the twin knows every chain.
      final twin = SealGame(random: Random(_seed));
      await start(tester);

      // Win through the first boss, take a perk, then run out of time.
      while (twin.wave <= SealGame.bossEvery) {
        await _watch(tester, twin);
        expect(tester.takeException(), isNull);
        for (final s in List.of(twin.answer)) {
          await tester.tap(_key('seal-${s.name}'));
          await tester.pump();
          twin.tap(s, quick: true);
        }
        expect(_expression(tester), 'expr_smug');
        await _wait(tester, 1200);
        if (twin.earnsPerk) {
          final perk = twin.offerPerks().first;
          expect(tester.takeException(), isNull);
          await tester.ensureVisible(_key('perk-${perk.name}'));
          await tester.tap(_key('perk-${perk.name}'));
          await tester.pump();
          twin.take(perk);
        }
        twin.advance();
      }
      expect(tester.widget<Text>(_key('seal-score')).data, '${twin.score}');
      expect(tester.takeException(), isNull);

      for (var i = 0; i < 9 && _key('play-again').evaluate().isEmpty; i++) {
        await _wait(tester, 16000);
      }
      expect(tester.takeException(), isNull);
      expect(find.text('NEW BEST!'), findsOneWidget);
      expect(
        container
            .read(arcadeStateControllerProvider)
            .bonus(SealClashScreen.modeId)
            .highScore,
        twin.score,
      );

      final sent = api.request('POST /api/v1/progression/record-match').data;
      expect(sent, containsPair('source', 'seal_clash'));
      expect(sent, containsPair('won', true));
      expect(sent, containsPair('score', twin.score));
      expect(jsonEncode(sent), isNot(contains('null,null')));
    });
  }

  testWidgets('backing out of the intro is clean', (tester) async {
    setScreen(tester, kDesignSize);
    await open(tester);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('pads are dead while the chain is shown', (tester) async {
    setScreen(tester, kDesignSize);
    await open(tester);
    await start(tester);
    for (final s in Seal.values) {
      await tester.tap(_key('seal-${s.name}'), warnIfMissed: false);
    }
    await tester.pump();
    expect(_expression(tester), 'expr_determined');
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));
  });

  testWidgets('a wrong seal costs a heart and shows the answer', (
    tester,
  ) async {
    setScreen(tester, kDesignSize);
    await open(tester);
    final twin = SealGame(random: Random(_seed));
    await start(tester);
    await _watch(tester, twin);
    final wrong = Seal.values.firstWhere((s) => s != twin.answer.first);
    await tester.tap(_key('seal-${wrong.name}'));
    await tester.pump();
    expect(_expression(tester), 'expr_tears');
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(2));
    expect(
      tester.widget<Text>(_key('seal-line')).data,
      contains(twin.answer.map((s) => s.label).join(', ')),
    );
  });

  testWidgets('leaving the app mid-chain costs nothing', (tester) async {
    setScreen(tester, kDesignSize);
    await open(tester);
    final twin = SealGame(random: Random(_seed));
    await start(tester);
    await _watch(tester, twin);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await _wait(tester, 20000);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));
    expect(_expression(tester), 'expr_determined');
  });
}
