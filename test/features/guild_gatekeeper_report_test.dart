import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/guild_gatekeeper/presentation/gatekeeper_screen.dart';

import '../test_utils/fake_api.dart';
import '../test_utils/hive_test_setup.dart';
import '../test_utils/screen_sizes.dart';

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  const record = 'POST /api/v1/progression/record-match';

  for (final (judge, plays) in [(false, 0), (true, 1)]) {
    testWidgets('a shift with judge=$judge counts $plays play', (tester) async {
      setScreen(tester, kDesignSize);
      final api = FakeApi();
      final container = ProviderContainer(overrides: api.overrides);
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ArcadeTheme.light,
            home: const GatekeeperScreen(),
          ),
        ),
      );
      if (judge) await tester.tap(find.text('APPROVE'));
      // Let the 60s shift run out.
      for (var i = 0; i < 70; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      expect(api.calls.where((c) => c == record), hasLength(plays));
      await tester.pumpWidget(const SizedBox());
    });
  }
}
