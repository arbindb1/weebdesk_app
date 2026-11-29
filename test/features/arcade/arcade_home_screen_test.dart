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
import 'package:weebdesk_app/features/arcade/domain/arcade_mode.dart';
import 'package:weebdesk_app/features/arcade/presentation/arcade_home_screen.dart';
import 'package:weebdesk_app/features/arcade/presentation/widgets/quick_play_card.dart';

import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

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
      expect(find.byKey(const Key('streak-pill')), findsOneWidget);
      expect(find.byKey(const Key('daily-drop-hero')), findsOneWidget);
      // Every quick-play mode sits in the vertical grid, incl. Blind Rank.
      expect(
        find.byType(QuickPlayCard),
        findsNWidgets(ArcadeMode.values.length - 1),
      );
      await _scrollTo(tester, find.text('BLIND RANK 5'));
      expect(tester.takeException(), isNull);
      await _scrollToPassport(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('0/4 PASSPORT'), findsOneWidget);
    });
  }

  testWidgets('Blind Rank card shows plays from bonusModes', (tester) async {
    await Hive.box<String>(HiveBoxes.arcadeState).put(
      ArcadeStateRepository.stateKey,
      jsonEncode(
        const ArcadeState(
          bonusModes: {'blindRank': BonusModeState(plays: 4)},
        ).toJson(),
      ),
    );
    setScreen(tester, kSmallSize);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('RANKED 4X'));
    expect(find.text('RANKED 4X'), findsOneWidget);
  });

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
    expect(find.text('2/4 stamps'), findsOneWidget);
    expect(find.text('BEST 12'), findsOneWidget);
    expect(find.text('COMING SOON'), findsNothing);
    expect(find.text('DONE TODAY'), findsOneWidget); // Daily Drop hero.
    await _scrollToPassport(tester);
    expect(find.text('2/4 PASSPORT'), findsOneWidget);
  });
}

Future<void> _scrollToPassport(WidgetTester tester) =>
    _scrollTo(tester, find.byKey(const Key('passport-progress-tile')));

Future<void> _scrollTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}
