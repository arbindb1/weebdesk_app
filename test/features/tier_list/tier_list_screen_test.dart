import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/tier_list/presentation/tier_list_screen.dart';

import '../../test_utils/community_app.dart';
import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

const _bracket = 'GET /api/v1/arcade/arena/bracket';
const _publish = 'POST /api/v1/tier-lists';

Widget _wrap(FakeApi api) => ProviderScope(
  overrides: api.overrides,
  child: MaterialApp(theme: ArcadeTheme.light, home: const TierListScreen()),
);

Finder _item(int id) => find.byKey(Key('tier-item-$id'));

Future<void> _drag(WidgetTester tester, Finder from, Finder to) async {
  final gesture = await tester.startGesture(tester.getCenter(from));
  await tester.pump(const Duration(milliseconds: 100));
  // Move straight up or down first so the pool's vertical affinity wins.
  await gesture.moveBy(
    Offset(0, tester.getCenter(to).dy - tester.getCenter(from).dy),
  );
  await tester.pump(const Duration(milliseconds: 100));
  await gesture.moveTo(tester.getCenter(to));
  await tester.pump(const Duration(milliseconds: 100));
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('renders without overflow at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(_wrap(FakeApi()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('unranked-pool')), findsOneWidget);
      expect(_item(101), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('loads the pool as a guest, without a sign-in prompt', (
    tester,
  ) async {
    final api = FakeApi();
    await tester.pumpWidget(_wrap(api));
    await tester.pumpAndSettle();

    final sent = api.request(_bracket);
    expect(sent.queryParameters, {'size': 16});
    expect(sent.headers['X-Guest-UUID'], isNotEmpty);
    expect(sent.headers.containsKey('Authorization'), isFalse);
    expect(find.byKey(const Key('auth-email-field')), findsNothing);
  });

  testWidgets('items drag into a tier and back to the pool', (tester) async {
    await tester.pumpWidget(_wrap(FakeApi()));
    await tester.pumpAndSettle();
    final sRow = find.byKey(const Key('tier-row-s'));
    final pool = find.byKey(const Key('unranked-pool'));

    await _drag(tester, _item(101), sRow);
    expect(find.descendant(of: sRow, matching: _item(101)), findsOneWidget);

    await _drag(tester, _item(101), pool);
    expect(find.descendant(of: pool, matching: _item(101)), findsOneWidget);
  });

  testWidgets('publishing asks for sign-in, then posts the ranking', (
    tester,
  ) async {
    final api = FakeApi();
    await tester.pumpWidget(_wrap(api));
    await tester.pumpAndSettle();
    await _drag(tester, _item(101), find.byKey(const Key('tier-row-s')));

    await tapAndSettle(tester, 'publish-tier-list-button');
    expect(find.byKey(const Key('auth-email-field')), findsOneWidget);
    await signIn(tester);

    await tester.enterText(
      find.byKey(const Key('tier-list-title-field')),
      'My ranking',
    );
    await tapAndSettle(tester, 'tier-list-submit-button');

    expect(api.request(_publish).data, {
      'title': 'My ranking',
      'description': null,
      'items': [
        {'tier': 'S', 'anime_id': 101},
      ],
    });
    expect(find.text('Published to Community.'), findsOneWidget);
  });

  testWidgets('publish stays disabled until something is ranked', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(FakeApi()));
    await tester.pumpAndSettle();

    await tapAndSettle(tester, 'publish-tier-list-button');
    expect(find.byKey(const Key('auth-email-field')), findsNothing);
  });

  testWidgets('offers a retry when the pool cannot load', (tester) async {
    final api = FakeApi()..failures[_bracket] = 500;
    await tester.pumpWidget(_wrap(api));
    await tester.pumpAndSettle();

    api.failures.clear();
    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();
    expect(_item(101), findsOneWidget);
  });
}
