import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/router/app_router.dart';
import 'package:weebdesk_app/app/theme/arcade_theme.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  testWidgets('the Pass & Play card opens Weeb Feud setup', (tester) async {
    setScreen(tester, kDesignSize);
    await tester.pumpWidget(
      ProviderScope(
        overrides: FakeApi().overrides,
        child: MaterialApp.router(
          theme: ArcadeTheme.light,
          routerConfig: appRouter,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('PASS & PLAY'));
    await tester.pump(const Duration(seconds: 1));
    final card = find.byKey(const Key('mode-weebFeud'));
    await tester.scrollUntilVisible(
      card,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(card);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byKey(const Key('feud-start')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
