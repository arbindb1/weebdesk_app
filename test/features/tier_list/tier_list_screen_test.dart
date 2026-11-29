import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/features/tier_list/presentation/tier_list_screen.dart';

Widget _wrap() {
  return const ProviderScope(
    child: MaterialApp(home: TierListScreen()),
  );
}

void main() {
  testWidgets('renders unranked pool and empty tier rows', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('unranked-pool')), findsOneWidget);
    for (final rank in ['s', 'a', 'b', 'c', 'd', 'f']) {
      expect(find.byKey(Key('tier-row-$rank')), findsOneWidget);
    }
    expect(find.byKey(const Key('tier-item-death-note')), findsOneWidget);
  });

  testWidgets('dragging an item from the pool into a tier row ranks it', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    final item = find.byKey(const Key('tier-item-death-note'));
    final sRow = find.byKey(const Key('tier-row-s'));

    final from = tester.getCenter(item);
    final to = tester.getCenter(sRow);

    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveTo(to);
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();

    final sRowFinder = find.ancestor(
      of: find.byKey(const Key('tier-item-death-note')),
      matching: sRow,
    );
    expect(sRowFinder, findsOneWidget);
  });

  testWidgets('dragging a ranked item back to the pool unranks it', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    final item = find.byKey(const Key('tier-item-death-note'));
    final sRow = find.byKey(const Key('tier-row-s'));
    final pool = find.byKey(const Key('unranked-pool'));

    // Move into the S tier first.
    var gesture = await tester.startGesture(tester.getCenter(item));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveTo(tester.getCenter(sRow));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();

    // Then drag it back down into the unranked pool.
    gesture = await tester.startGesture(tester.getCenter(item));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveTo(tester.getCenter(pool));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();

    final poolFinder = find.ancestor(
      of: find.byKey(const Key('tier-item-death-note')),
      matching: pool,
    );
    expect(poolFinder, findsOneWidget);
  });
}
