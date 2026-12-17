import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/router/app_router.dart';
import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/network/dio_client.dart';
import 'package:weebdesk_app/core/network/token_store.dart';
import 'package:weebdesk_app/features/arcade/domain/arcade_mode.dart';
import 'package:weebdesk_app/features/leagues/domain/league_models.dart';
import 'package:weebdesk_app/features/leagues/presentation/widgets/league_row.dart';
import 'package:weebdesk_app/features/mascot/domain/mascot_models.dart';
import 'package:weebdesk_app/features/mascot/presentation/mascot_wardrobe_screen.dart';
import 'package:weebdesk_app/features/mascot/presentation/widgets/mascot_avatar.dart';
import 'package:weebdesk_app/features/passport/domain/character_matcher.dart';
import 'package:weebdesk_app/features/passport/domain/passport_stats.dart';
import 'package:weebdesk_app/features/passport/presentation/widgets/guild_license_card.dart';
import 'package:weebdesk_app/features/progression/application/progression_controller.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

/// `/me` carries a loadout; `record-match` does not, like the real API.
class _Api implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final Object data = options.path.endsWith('record-match')
        ? {
            'awarded': {'xp': 10, 'coins': 5},
            'progression': {'coins': 15},
          }
        : {
            'coins': 10,
            'mascot_loadout': {
              'background': 'bg_neon_district',
              'base': 'base_frost_kit',
              'headwear': 'head_mage_hat',
              'frame': 'frame_sakura_ring',
            },
          };
    return ResponseBody.fromString(
      jsonEncode({'data': data}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final _overrides = [
  tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
  httpClientAdapterProvider.overrideWithValue(_Api()),
];

PassportStats _stats() => PassportStats(
  displayName: 'Tester',
  guestCode: 'ABCD1234',
  currentStreak: 3,
  bestStreak: 8,
  rankTitle: 'Binge Warrior',
  stampedModes: ArcadeMode.core.toSet(),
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

Widget _app(Widget home) => ProviderScope(
  overrides: _overrides,
  child: MaterialApp(
    theme: ArcadeTheme.light,
    home: Scaffold(body: SingleChildScrollView(child: home)),
  ),
);

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  test('record-match keeps the loadout being worn', () async {
    final container = ProviderContainer(overrides: _overrides);
    addTearDown(container.dispose);
    final controller = container.read(progressionControllerProvider.notifier);
    await controller.refresh();

    await controller.recordMatch(source: 'arena', won: true);

    final p = container.read(progressionControllerProvider);
    expect(p.coins, 15);
    expect(p.mascotLoadout[MascotSlot.base], 'base_frost_kit');
  });

  testWidgets('license shows the live mascot and exports it', (tester) async {
    // The twin photo's image cache asks for a directory.
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      paths,
      (_) async => Directory.systemTemp.path,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        paths,
        null,
      ),
    );
    // No motion sensors here, so the card must not try to listen to any.
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    setScreen(tester, kSmallSize, textScale: 1.3);
    await tester.pumpWidget(_app(GuildLicenseSection(stats: _stats())));
    await tester.pump(const Duration(seconds: 2));

    final avatar = tester.widget<MascotAvatar>(
      find.descendant(
        of: find.byKey(const Key('guild-mascot-avatar')),
        matching: find.byType(MascotAvatar),
      ),
    );
    expect(avatar.loadout[MascotSlot.base], 'base_frost_kit');
    expect(find.byKey(const Key('guild-wardrobe-button')), findsOneWidget);
    expect(tester.takeException(), isNull);

    final export = find.byKey(const Key('guild-export-button'));
    await tester.ensureVisible(export);
    await tester.tap(export);
    await tester.pump(const Duration(seconds: 1));
    // Rasterising needs real time.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump(const Duration(seconds: 1));
    }

    final preview = find.byKey(const Key('guild-export-preview'));
    expect(preview, findsOneWidget);
    final image = tester.widget<Image>(
      find.descendant(of: preview, matching: find.byType(Image)),
    );
    final png = (image.image as MemoryImage).bytes;
    expect(png.sublist(1, 4), 'PNG'.codeUnits);
    final out = Platform.environment['CARD_PNG'];
    if (out != null) File(out).writeAsBytesSync(png);
    // Lets the image cache's cleanup timer run out.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 11));
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a league row wears the member loadout', (tester) async {
    await tester.pumpWidget(
      _app(
        LeagueRow(
          entry: LeagueEntry.fromJson(const {
            'rank': 4,
            'display_name': 'Otaku-1',
            'is_me': true,
            'mascot_loadout': {'base': 'base_matcha'},
          }),
        ),
      ),
    );

    final avatar = tester.widget<MascotAvatar>(find.byType(MascotAvatar));
    expect(avatar.loadout[MascotSlot.base], 'base_matcha');
    expect(avatar.circular, isTrue);
    expect(avatar.size, 40);
    expect(find.textContaining('YOU'), findsOneWidget);
  });

  testWidgets('the router reaches the wardrobe', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides,
        child: MaterialApp.router(
          theme: ArcadeTheme.light,
          routerConfig: appRouter,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
      ),
    );
    appRouter.go('/passport/wardrobe');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(MascotWardrobeScreen), findsOneWidget);
  });
}
