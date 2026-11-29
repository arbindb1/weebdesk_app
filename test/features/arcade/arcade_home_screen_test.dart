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

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  Widget app() => ProviderScope(
    overrides: [
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 29, 10)),
    ],
    child: MaterialApp(theme: ArcadeTheme.dark, home: const ArcadeHomeScreen()),
  );

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('renders without overflow at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('0/4 PASSPORT'), findsOneWidget);
      expect(find.byKey(const Key('streak-pill')), findsOneWidget);
    });
  }

  testWidgets('shows live streak and passport progress', (tester) async {
    await Hive.box<String>(HiveBoxes.arcadeState).put(
      ArcadeStateRepository.stateKey,
      jsonEncode(
        const ArcadeState(
          dailyDrop: DailyDropState(
            dateKey: '2026-11-29',
            status: DailyDropStatus.won,
            streak: 3,
            bestStreak: 3,
            lastWinDateKey: '2026-11-29',
          ),
          malClash: MalClashState(highScore: 12),
        ).toJson(),
      ),
    );
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('3 DAYS'), findsOneWidget);
    expect(find.text('2/4 PASSPORT'), findsOneWidget);
    expect(find.text('BEST 12'), findsOneWidget);
    expect(find.text('COMING SOON'), findsOneWidget); // Arena only.
    expect(find.text('DONE TODAY'), findsOneWidget); // Daily Drop.
  });
}
