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

import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

const _featured = [
  'wouldYouRather',
  'tierList',
  'chronoDrop',
  'posterSnipe',
  'emojiPlot',
  'squadBuilder',
  'keepBenchCut',
  'realOrFake',
];

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  Widget app() => ProviderScope(
    overrides: [
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 29, 10)),
    ],
    child: MaterialApp(
      theme: ArcadeTheme.light,
      home: const ArcadeHomeScreen(),
    ),
  );

  Finder tile(String mode) =>
      find.byKey(Key('mode-$mode'), skipOffstage: false);

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('scrolls without overflow at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(app());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text('AniRank'.toUpperCase()),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('featured games come first, in the requested order', (
    tester,
  ) async {
    // Tall enough to lay out the whole list at once.
    setScreen(tester, const Size(390, 3000));
    await tester.pumpWidget(app());
    await tester.pump(const Duration(seconds: 1));

    final positions = [for (final m in _featured) tester.getTopLeft(tile(m))];
    for (var i = 1; i < positions.length; i++) {
      final prev = positions[i - 1];
      final next = positions[i];
      expect(
        next.dy > prev.dy || (next.dy == prev.dy && next.dx > prev.dx),
        isTrue,
        reason: '${_featured[i]} should follow ${_featured[i - 1]}',
      );
    }
    expect(
      tester.getTopLeft(tile('malClash')).dy,
      greaterThan(positions.last.dy),
    );
  });

  testWidgets('shows saved progress on a tile', (tester) async {
    await Hive.box<String>(HiveBoxes.arcadeState).put(
      ArcadeStateRepository.stateKey,
      jsonEncode(
        const ArcadeState(malClash: MalClashState(highScore: 12)).toJson(),
      ),
    );
    setScreen(tester, const Size(390, 3000));
    await tester.pumpWidget(app());
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Best 12'), findsOneWidget);
  });
}
