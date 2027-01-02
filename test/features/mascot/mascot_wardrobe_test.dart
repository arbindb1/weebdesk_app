import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/network/dio_client.dart';
import 'package:weebdesk_app/core/network/token_store.dart';
import 'package:weebdesk_app/features/leagues/domain/league_models.dart';
import 'package:weebdesk_app/features/mascot/application/mascot_wardrobe_controller.dart';
import 'package:weebdesk_app/features/mascot/application/saved_looks.dart';
import 'package:weebdesk_app/features/mascot/data/mascot_repository.dart';
import 'package:weebdesk_app/features/mascot/domain/mascot_models.dart';
import 'package:weebdesk_app/features/mascot/presentation/mascot_wardrobe_screen.dart';
import 'package:weebdesk_app/features/mascot/presentation/widgets/mascot_avatar.dart';
import 'package:weebdesk_app/features/progression/application/progression_controller.dart';
import 'package:weebdesk_app/features/progression/domain/player_progression.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

Json _item(
  String slug,
  String slot, {
  int price = 0,
  int level = 1,
  bool owned = false,
  String rarity = 'common',
}) => {
  'slug': slug,
  'name': 'Name of $slug',
  'slot': slot,
  'rarity': rarity,
  'price_coins': price,
  'unlock_level': level,
  'is_default': owned,
  'asset_key': slug,
  'metadata': {'primary_hex': '#123456', 'tagline': 'Tagline of $slug'},
  'is_owned': owned,
  'is_equipped': false,
  'can_afford': true,
  'meets_level': true,
};

/// Answers the mascot and progression routes the way the Laravel API does.
class _MascotApi implements HttpClientAdapter {
  int coins = 100;
  bool offline = false;
  bool rejectWrites = false;
  final List<String> writes = [];

  final Map<String, String?> worn = {
    'background': 'bg_guild_slate',
    'base': 'base_classic',
    'outfit': 'outfit_recruit_tunic',
    'headwear': null,
    'accessory': null,
    'frame': 'frame_guild_basic',
  };

  final List<Json> catalog = [
    _item('base_classic', 'base', owned: true),
    _item('base_matcha', 'base', price: 60),
    _item('base_ember_spirit', 'base', price: 350, rarity: 'epic'),
    _item('outfit_recruit_tunic', 'outfit', owned: true),
    _item('outfit_vanguard_coat', 'outfit', level: 10, rarity: 'legendary'),
  ];

  Json get _rich => {
    for (final e in worn.entries)
      e.key: e.value == null
          ? null
          : {
              'slug': e.value,
              'asset_key': e.value,
              'metadata': <String, dynamic>{},
            },
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) return _json({'message': 'down'}, 500);
    if (options.method != 'GET') {
      writes.add(
        '${options.method} ${options.path} ${jsonEncode(options.data)}',
      );
      if (rejectWrites) return _json({'message': 'Nope.'}, 422);
    }
    final body = options.data as Json?;
    switch (options.path) {
      case '/api/v1/mascot/wardrobe':
        return _json({
          'data': {
            'coins': coins,
            'level': 3,
            'loadout': _rich,
            'catalog': catalog,
          },
        });
      case '/api/v1/mascot/loadout':
        worn.addAll((body!['loadout'] as Map).cast<String, String?>());
        return _json({
          'data': {'loadout': _rich},
        });
      case '/api/v1/mascot/unlock':
        final item = catalog.firstWhere((i) => i['slug'] == body!['item_slug']);
        coins -= item['price_coins'] as int;
        item['is_owned'] = true;
        worn[item['slot'] as String] = item['slug'] as String;
        return _json({
          'data': {'coins': coins, 'loadout': _rich},
        });
      default:
        return _json({
          'data': {'coins': coins, 'level': 3, 'mascot_loadout': worn},
        });
    }
  }

  ResponseBody _json(Object body, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

Future<ProviderContainer> _pump(WidgetTester tester, _MascotApi api) async {
  final container = ProviderContainer(
    overrides: [
      tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
      httpClientAdapterProvider.overrideWithValue(api),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: ArcadeTheme.light,
        // The stage breathes forever otherwise.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const MascotWardrobeScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

MascotAvatar _stage(WidgetTester tester) =>
    tester.widget(find.byKey(const Key('wardrobe-stage-avatar')));

void main() {
  group('MascotLoadout', () {
    test('reads the compact and the rich map alike', () {
      final compact = MascotLoadout.fromJson({
        'base': 'base_matcha',
        'headwear': 'head_mage_hat',
        'outfit': null,
      });
      final rich = MascotLoadout.fromJson({
        'base': {'slug': 'x', 'asset_key': 'base_matcha'},
        'headwear': {'slug': 'head_mage_hat'},
        'outfit': null,
      });
      expect(compact, rich);
      expect(compact[MascotSlot.outfit], isNull);
    });

    test('a missing or baseless map falls back to the starters', () {
      expect(MascotLoadout.fromJson(null), MascotLoadout.starter);
      expect(
        MascotLoadout.fromJson({'base': null, 'frame': null}),
        MascotLoadout.starter,
      );
      expect(
        LeagueEntry.fromJson(const {}).mascotLoadout,
        MascotLoadout.starter,
      );
      expect(
        PlayerProgression.fromJson(const <String, dynamic>{}).mascotLoadout,
        MascotLoadout.starter,
      );
    });

    test('survives the progression cache round trip', () {
      final p = PlayerProgression.fromJson(const {
        'mascot_loadout': {'base': 'base_matcha'},
      });
      expect(
        PlayerProgression.fromJson(p.toJson()).mascotLoadout,
        p.mascotLoadout,
      );
    });
  });

  group('MascotWardrobeScreen', () {
    setUp(initTestHive);
    tearDown(tearDownTestHive);

    for (final (size, scale) in [
      (kDesignSize, 1.0),
      (kSmallSize, 1.0),
      (kSmallSize, 1.3),
    ]) {
      testWidgets('fits $size x$scale, with and without the bar', (
        tester,
      ) async {
        setScreen(tester, size, textScale: scale);
        await _pump(tester, _MascotApi());
        expect(tester.takeException(), isNull);

        await _tap(tester, 'wardrobe-item-base_ember_spirit');
        expect(find.byKey(const Key('wardrobe-buy')), findsOneWidget);
        expect(tester.takeException(), isNull);

        for (final slot in MascotSlot.values) {
          await _tap(tester, 'slot-tab-${slot.name}');
          expect(tester.takeException(), isNull);
        }
      });
    }

    testWidgets('trying on an item previews it without saving', (tester) async {
      setScreen(tester, kDesignSize);
      final api = _MascotApi();
      final container = await _pump(tester, api);

      await _tap(tester, 'wardrobe-item-base_ember_spirit');
      expect(_stage(tester).loadout[MascotSlot.base], 'base_ember_spirit');
      expect(find.text('Need 250 more coins'), findsOneWidget);
      expect(api.writes, isEmpty);
      expect(
        container.read(progressionControllerProvider).mascotLoadout,
        MascotLoadout.starter,
      );

      await _tap(tester, 'wardrobe-reset-preview');
      expect(_stage(tester).loadout[MascotSlot.base], 'base_classic');
      expect(find.byKey(const Key('wardrobe-buy')), findsNothing);
    });

    testWidgets('a look is saved, worn again in one go and deleted', (
      tester,
    ) async {
      setScreen(tester, kSmallSize, textScale: 1.3);
      final api = _MascotApi()
        ..catalog.addAll([
          _item('pose_cheer', 'gesture', owned: true),
          _item('skin_honey', 'skin', owned: true),
          _item('bg_guild_slate', 'background', owned: true),
          _item('frame_guild_basic', 'frame', owned: true),
        ])
        ..worn['gesture'] = 'pose_cheer'
        ..worn['skin'] = 'skin_honey';
      final container = await _pump(tester, api);

      await _tap(tester, 'wardrobe-looks');
      await _tap(tester, 'save-look');
      expect(container.read(savedLooksProvider), hasLength(1));
      expect(container.read(mascotRepositoryProvider).readLooks(), [
        container.read(mascotWardrobeProvider).equipped,
      ]);
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.byKey(const Key('save-look')))).pop();
      await tester.pumpAndSettle();

      final wardrobe = container.read(mascotWardrobeProvider.notifier);
      // Not awaited: saving to disk never ends on the test clock.
      unawaited(
        wardrobe.wear(
          const MascotLoadout({
            MascotSlot.base: 'base_classic',
            MascotSlot.outfit: 'outfit_recruit_tunic',
          }),
        ),
      );
      await tester.pumpAndSettle();
      expect(_stage(tester).loadout[MascotSlot.gesture], isNull);

      await _tap(tester, 'wardrobe-looks');
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('saved-look-0')),
          matching: find.byType(MascotAvatar),
        ),
      );
      await tester.pumpAndSettle();
      expect(api.writes, hasLength(2));
      expect(_stage(tester).loadout[MascotSlot.gesture], 'pose_cheer');
      expect(_stage(tester).loadout[MascotSlot.skin], 'skin_honey');

      await _tap(tester, 'wardrobe-looks');
      await _tap(tester, 'delete-look-1');
      expect(container.read(savedLooksProvider), isEmpty);
    });

    testWidgets('a look never puts on what is not owned', (tester) async {
      setScreen(tester, kDesignSize);
      final api = _MascotApi();
      final container = await _pump(tester, api);
      await container
          .read(mascotWardrobeProvider.notifier)
          .wear(
            MascotLoadout.starter
                .withSlot(MascotSlot.base, 'base_ember_spirit')
                .withSlot(MascotSlot.outfit, 'outfit_vanguard_coat'),
          );
      expect(api.writes, isEmpty);

      final snapshot = container.read(mascotWardrobeProvider).snapshot!;
      final owned = {
        for (final item in snapshot.catalog)
          if (item.isOwned) item.assetKey,
      };
      for (var seed = 0; seed < 30; seed++) {
        final look = shuffledLook(snapshot, math.Random(seed));
        expect(look[MascotSlot.base], 'base_classic');
        for (final slot in MascotSlot.values) {
          expect(
            look[slot] == null ||
                owned.contains(look[slot]) ||
                look[slot] == snapshot.loadout[slot],
            isTrue,
          );
        }
      }
    });

    testWidgets('a level-gated item cannot be bought', (tester) async {
      setScreen(tester, kDesignSize);
      final api = _MascotApi();
      await _pump(tester, api);

      await _tap(tester, 'slot-tab-outfit');
      await _tap(tester, 'wardrobe-item-outfit_vanguard_coat');
      expect(find.text('Reach Lv. 10'), findsOneWidget);
      await tester.tap(find.byKey(const Key('wardrobe-buy')));
      await tester.pumpAndSettle();
      expect(api.writes, isEmpty);
    });

    testWidgets('buying spends coins and updates the whole app', (
      tester,
    ) async {
      setScreen(tester, kDesignSize);
      final api = _MascotApi();
      final container = await _pump(tester, api);

      await _tap(tester, 'wardrobe-item-base_matcha');
      await _tap(tester, 'wardrobe-buy');

      expect(api.writes, [
        'POST /api/v1/mascot/unlock {"item_slug":"base_matcha","equip":true}',
      ]);
      final progression = container.read(progressionControllerProvider);
      expect(progression.coins, 40);
      expect(progression.mascotLoadout[MascotSlot.base], 'base_matcha');
      expect(find.byKey(const Key('wardrobe-buy')), findsNothing);
      expect(find.text('40'), findsOneWidget);
    });

    testWidgets('None takes a layer off and syncs it', (tester) async {
      setScreen(tester, kDesignSize);
      final api = _MascotApi();
      final container = await _pump(tester, api);

      // The body has no None tile.
      expect(find.byKey(const Key('wardrobe-item-none')), findsNothing);
      await _tap(tester, 'slot-tab-outfit');
      await _tap(tester, 'wardrobe-item-none');

      expect(api.writes, [
        'PUT /api/v1/mascot/loadout {"loadout":{"outfit":null}}',
      ]);
      expect(
        container
            .read(progressionControllerProvider)
            .mascotLoadout[MascotSlot.outfit],
        isNull,
      );
    });

    testWidgets('the hood button puts the last hood back on', (tester) async {
      setScreen(tester, kSmallSize, textScale: 1.3);
      final api = _MascotApi();
      await _pump(tester, api);
      // An older catalog has no hoods to change.
      expect(find.byKey(const Key('wardrobe-hood-toggle')), findsNothing);

      api.catalog.addAll([
        _item('hood_off', 'hood', owned: true),
        _item('hood_cat', 'hood', owned: true),
      ]);
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, api);
      String? hood() => _stage(tester).loadout[MascotSlot.hood];

      await _tap(tester, 'slot-tab-hood');
      expect(find.text('Controller Hood'), findsOneWidget);
      await _tap(tester, 'wardrobe-item-hood_cat');
      for (final expected in ['hood_off', 'hood_cat']) {
        await _tap(tester, 'wardrobe-hood-toggle');
        expect(hood(), expected);
      }
      expect(tester.takeException(), isNull);
      expect(api.writes, [
        for (final h in ['hood_cat', 'hood_off', 'hood_cat'])
          'PUT /api/v1/mascot/loadout {"loadout":{"hood":"$h"}}',
      ]);
    });

    testWidgets('a refused equip is rolled back', (tester) async {
      setScreen(tester, kDesignSize);
      final api = _MascotApi()..rejectWrites = true;
      await _pump(tester, api);

      await _tap(tester, 'slot-tab-outfit');
      await _tap(tester, 'wardrobe-item-none');

      expect(_stage(tester).loadout[MascotSlot.outfit], 'outfit_recruit_tunic');
      expect(find.text('Nope.'), findsOneWidget);
    });

    testWidgets('offline with nothing saved recovers on retry', (tester) async {
      setScreen(tester, kSmallSize);
      final api = _MascotApi()..offline = true;
      await _pump(tester, api);

      api.offline = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wardrobe-stage-avatar')), findsOneWidget);
    });
  });
}
