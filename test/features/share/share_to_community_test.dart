import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/arcade/domain/arcade_mode.dart';
import 'package:weebdesk_app/features/community/domain/share_post_type.dart';
import 'package:weebdesk_app/features/community/presentation/widgets/shared_post_cards.dart';
import 'package:weebdesk_app/features/passport/domain/character_matcher.dart';
import 'package:weebdesk_app/features/passport/domain/guild_profile.dart';
import 'package:weebdesk_app/features/passport/domain/passport_stats.dart';
import 'package:weebdesk_app/features/passport/presentation/widgets/guild_license_card.dart';

import '../../test_utils/hive_test_setup.dart';

PassportStats _stats({int stamps = 4}) => PassportStats(
  displayName: 'Tester',
  guestCode: 'ABCD1234',
  currentStreak: 3,
  bestStreak: 8,
  rankTitle: 'Binge Warrior',
  stampedModes: ArcadeMode.core.take(stamps).toSet(),
  perks: const PerkScores(iq: 70, chaos: 40, greed: 30, heart: 55),
  twin: const AnimeTwin(
    name: 'Test Twin',
    title: 'The Tester',
    imageUrl: '',
    roast: 'Roast.',
    accent: Color(0xFFFFC0CB),
    profile: [70, 40, 30, 55],
  ),
  grade: GuildGrade.grade2,
);

void main() {
  group('GuildProfile', () {
    test('rank climbs with power and level comes from xp', () {
      expect(GuildProfile.rankForPower(5), GuildRank.e);
      expect(GuildProfile.rankForPower(70), GuildRank.a);
      expect(GuildProfile.rankForPower(99), GuildRank.monarch);
      final profile = GuildProfile.from(_stats());
      expect(profile.level, greaterThan(1));
      expect(profile.xpProgress, inInclusiveRange(0, 1));
      expect(profile.statBars, hasLength(4));
    });
  });

  testWidgets('embedded cards render for every post type', (tester) async {
    for (final type in SharePostType.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ArcadeTheme.light,
          home: Scaffold(
            body: SharedPostCard(
              type: type,
              metadata: const {
                'rank': 'A',
                'archetype': 'Shonen Menace',
                'score': 84,
                'verdict': 'Menace',
                'game': 'Poster Snipe',
                'headline': 'Sniped it',
                'charges': [
                  {'label': 'X', 'weight': 10},
                ],
              },
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });

  group('Guild license card', () {
    setUp(initTestHive);
    tearDown(tearDownTestHive);

    testWidgets('flips and opens the share sheet without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: ArcadeTheme.light,
            home: Scaffold(
              body: SingleChildScrollView(
                child: GuildLicenseSection(stats: _stats()),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('ADVENTURER GUILD ID'), findsOneWidget);

      await tester.tap(find.byKey(const Key('guild-flip-button')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('GUILD RECORD'), findsOneWidget);
      expect(find.text('Flip to Front'), findsNWidgets(1));

      await tester.ensureVisible(
        find.byKey(const Key('guild-share-community')),
      );
      await tester.tap(find.byKey(const Key('guild-share-community')));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('SHARE TO COMMUNITY'), findsOneWidget);
      expect(find.byKey(const Key('share-caption-field')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
