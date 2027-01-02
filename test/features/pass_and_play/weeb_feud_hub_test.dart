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

  testWidgets('Weeb Feud and Community are gone from the app', (tester) async {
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
    expect(find.text('Community'), findsNothing);

    await tester.tap(find.text('PASS & PLAY'));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.byKey(const Key('mode-weebFeud'), skipOffstage: false),
      findsNothing,
    );

    // Old links land on the hub.
    for (final link in [
      '/arcade/weeb-feud',
      '/community',
      '/community/post/1',
    ]) {
      appRouter.go(link);
      await tester.pump(const Duration(seconds: 1));
      expect(
        appRouter.routerDelegate.currentConfiguration.uri.path,
        '/arcade',
        reason: link,
      );
    }
    expect(tester.takeException(), isNull);
  });
}
