import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/main.dart';

import 'test_utils/hive_test_setup.dart';

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  testWidgets('Arcade home renders mode tiles', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AniRankApp()));
    await tester.pumpAndSettle();

    expect(find.text('Arcade'), findsWidgets);
    expect(find.text('DAILY DROP'), findsOneWidget);
    expect(find.text('MAL CLASH'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('RED FLAG SCANNER'), 200);
    expect(find.text('RED FLAG SCANNER'), findsOneWidget);
  });
}
