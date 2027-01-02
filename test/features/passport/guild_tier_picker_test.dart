import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/passport/domain/guild_profile.dart';
import 'package:weebdesk_app/features/passport/presentation/widgets/guild_tier_extras.dart';

void main() {
  testWidgets('tiers above the level are locked and cannot be equipped', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final equipped = <GuildRank>[];

    await tester.pumpWidget(
      MaterialApp(
        theme: ArcadeTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: TierPicker(
              level: 5,
              equipped: GuildRank.d,
              onEquip: equipped.add,
            ),
          ),
        ),
      ),
    );

    for (final level in [10, 17, 25, 35, 50]) {
      expect(find.text('Unlocks at Lv. $level'), findsOneWidget);
    }
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(5));

    for (final rank in ['c', 'b', 'a', 's', 'monarch']) {
      await tester.tap(find.byKey(Key('guild-tier-$rank')));
    }
    await tester.pumpAndSettle();
    expect(equipped, isEmpty);

    await tester.tap(find.byKey(const Key('guild-tier-e')));
    await tester.pumpAndSettle();
    expect(equipped, [GuildRank.e]);
    expect(tester.takeException(), isNull);
  });
}
