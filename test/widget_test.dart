import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/main.dart';

import 'test_utils/hive_test_setup.dart';

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  testWidgets('Arcade home renders mode tiles', (WidgetTester tester) async {
    // Tall enough to lay out every tile at once.
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: AniRankApp()));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('ARCADE'), findsWidgets);
    expect(find.byKey(const Key('mode-wouldYouRather')), findsOneWidget);
    expect(find.byKey(const Key('mode-tierList')), findsOneWidget);
  });
}
