import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state_repository.dart';
import 'package:weebdesk_app/core/storage/arcade_state/date_key.dart';
import 'package:weebdesk_app/core/storage/hive_boxes.dart';
import 'package:weebdesk_app/features/arcade/presentation/arcade_home_screen.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  final today = DateTime(2026, 11, 29, 10);

  Widget app() => ProviderScope(
    overrides: [
      ...FakeApi().overrides,
      clockProvider.overrideWithValue(() => today),
    ],
    child: MaterialApp(
      theme: ArcadeTheme.light,
      home: const ArcadeHomeScreen(),
    ),
  );

  Finder tile(String mode) =>
      find.byKey(Key('mode-$mode'), skipOffstage: false);

  bool ticked(String mode) => find
      .descendant(
        of: tile(mode),
        matching: find.byIcon(Icons.check_circle, skipOffstage: false),
        skipOffstage: false,
      )
      .evaluate()
      .isNotEmpty;

  const modes = [
    'posterSnipe',
    'animeBlitz',
    'blindRank',
    'guildGatekeeper',
    'sealClash',
    'keepBenchCut',
    'wouldYouRather',
    'tierList',
  ];

  Future<void> save(ArcadeState state) => Hive.box<String>(
    HiveBoxes.arcadeState,
  ).put(ArcadeStateRepository.stateKey, jsonEncode(state.toJson()));

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('scrolls without overflow at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(app());
      await tester.pump(const Duration(seconds: 1));
      await tester.scrollUntilVisible(
        find.text('AniArcade'.toUpperCase()),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('level-up games sit above the no-XP section', (tester) async {
    setScreen(tester, const Size(390, 3000));
    await tester.pumpWidget(app());
    await tester.pump(const Duration(seconds: 1));

    final note = tester.getTopLeft(
      find.text('Rank and debate. These give no level XP.'),
    );
    for (final m in modes.take(5)) {
      expect(tester.getTopLeft(tile(m)).dy, lessThan(note.dy), reason: m);
    }
    for (final m in modes.skip(5)) {
      expect(tester.getTopLeft(tile(m)).dy, greaterThan(note.dy), reason: m);
    }
  });

  testWidgets('a fresh player sees no tick marks', (tester) async {
    setScreen(tester, const Size(390, 3000));
    await tester.pumpWidget(app());
    await tester.pump(const Duration(seconds: 1));

    for (final m in modes) {
      expect(ticked(m), isFalse, reason: m);
    }
  });

  testWidgets('only games finished today are ticked', (tester) async {
    await save(
      const ArcadeState(
        bonusModes: {
          'guildGatekeeper': BonusModeState(
            plays: 1,
            lastCompletedDateKey: '2026-11-29',
          ),
          'keepBenchCut': BonusModeState(
            plays: 1,
            lastCompletedDateKey: '2026-11-29',
          ),
          'animeBlitz': BonusModeState(
            plays: 4,
            lastCompletedDateKey: '2026-11-20',
          ),
        },
      ),
    );
    setScreen(tester, const Size(390, 3000));
    await tester.pumpWidget(app());
    await tester.pump(const Duration(seconds: 1));

    expect(ticked('guildGatekeeper'), isTrue);
    expect(ticked('keepBenchCut'), isTrue);
    expect(ticked('animeBlitz'), isFalse);
    expect(ticked('wouldYouRather'), isFalse);
  });

  testWidgets('tapping the streak pill explains what counts', (tester) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byKey(const Key('streak-pill')));
    // The mascot never settles, so wait out the sheet animation.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('streak-rules')), findsOneWidget);
    expect(find.textContaining('00:00 UTC'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
