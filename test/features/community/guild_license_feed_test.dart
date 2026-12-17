import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/community/presentation/widgets/guild_license_feed_card.dart';
import 'package:weebdesk_app/features/mascot/domain/mascot_models.dart';
import 'package:weebdesk_app/features/passport/domain/guild_license_snapshot.dart';

void main() {
  group('GuildLicenseSnapshot', () {
    test('legacy metadata gets safe defaults', () {
      final s = GuildLicenseSnapshot.fromMetadataJson(const {
        'rank': 'A',
        'archetype': 'Shonen Menace',
        'level': 26,
      }, fallbackAuthorName: 'kai');
      expect(s.displayName, 'kai');
      expect(s.archetypeTitle, 'Shonen Menace');
      expect(s.level, 26);
      expect(s.mascotLoadout.layers, MascotLoadout.starter.layers);
      expect(s.gamesPlayed, 0);
      expect(s.winRatePercent, 0);
    });

    test('garbage and null never throw', () {
      expect(GuildLicenseSnapshot.fromMetadataJson(null).level, 1);
      final s = GuildLicenseSnapshot.fromMetadataJson(const {
        'level': 'x',
        'mascot_loadout': 5,
        'xp_pct': null,
      });
      expect(s.rank.label, 'E-Rank');
    });

    test('round trips through metadata json', () {
      const a = GuildLicenseSnapshot(
        displayName: 'Rin',
        guildId: 'GLD-1',
        level: 40,
        rankTier: 'S-Rank',
        xp: 50,
        nextLevelXp: 200,
        xpProgress: 0.25,
        currentStreak: 4,
        eloRating: 1500,
        archetypeTitle: 'Gacha Goblin',
        gamesPlayed: 10,
        gamesWon: 7,
        mascotLoadout: MascotLoadout({MascotSlot.base: 'base_matcha'}),
      );
      final b = GuildLicenseSnapshot.fromMetadataJson(a.toMetadataJson());
      expect(b.toMetadataJson(), a.toMetadataJson());
      expect(b.mascotLoadout[MascotSlot.base], 'base_matcha');
      expect(b.winRatePercent, 70);
    });
  });

  testWidgets('feed card renders legacy data and the inspector flips/closes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ArcadeTheme.light,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: GuildLicenseFeedCard(
              metadata: {'rank': 'B', 'level': 18},
              authorName: 'kai',
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('ADVENTURER GUILD ID'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('guild-license-inspect')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('guild-inspector-flip')), findsOneWidget);

    await tester.tap(find.byKey(const Key('guild-inspector-flip')));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('GUILD RECORD'), findsWidgets);

    await tester.tap(find.byKey(const Key('guild-inspector-close')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('guild-inspector-flip')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
