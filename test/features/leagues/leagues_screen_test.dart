import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/network/dio_client.dart';
import 'package:weebdesk_app/core/network/token_store.dart';
import 'package:weebdesk_app/features/leagues/presentation/leagues_screen.dart';
import 'package:weebdesk_app/features/leagues/presentation/widgets/league_countdown_pill.dart';
import 'package:weebdesk_app/features/progression/application/progression_controller.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

/// Answers the league and progression routes the way the Laravel API does.
class _LeagueApi implements HttpClientAdapter {
  _LeagueApi({this.members = 30, this.unclaimed = false});

  final int members;
  bool unclaimed;
  bool offline = false;
  int coins = 10;
  int claims = 0;

  Json get _result => {
    'participant_id': 5,
    'week_key': '2026-W50',
    'previous_tier': 1,
    'new_tier': 2,
    'final_rank': 1,
    'outcome': 'promoted',
    'reward_coins': 200,
  };

  Json get _current => {
    'season': {
      'week_key': '2026-W51',
      'starts_at': '2026-12-14T00:00:00Z',
      'ends_at': '2099-01-01T00:00:00Z',
      'seconds_remaining': 100,
    },
    'tier': {'level': 2, 'key': 'silver', 'name': 'Silver Guild'},
    'my_standing': {
      'rank': 1,
      'weekly_xp': 240,
      'zone': 'promotion',
      'total_members': members,
    },
    'zones': {
      'promotion_cutoff_rank': members < 8 ? 1 : 5,
      'demotion_start_rank': members >= 10 ? members - 4 : null,
    },
    'leaderboard': [
      for (var i = 1; i <= members; i++)
        {
          'rank': i,
          'display_name': 'Otaku-AB${i}CDEF',
          'rank_tier': 'Monarch',
          'level': 50,
          'weekly_xp': 1000 - i,
          'zone': 'safe',
          'is_me': i == 1,
        },
    ],
    'unclaimed_result': unclaimed ? _result : null,
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) return _json({'message': 'down'}, 500);
    switch (options.path) {
      case '/api/v1/leagues/current':
        return _json({'data': _current});
      case '/api/v1/leagues/claim-reward':
        claims++;
        unclaimed = false;
        coins += 200;
        return _json({
          'data': {'claimed': true, 'coins': coins, 'league_tier': 2},
        });
      case '/api/v1/leagues/history':
        return _json({
          'data': [
            {..._result, 'weekly_xp': 300, 'claimed': true},
          ],
        });
      default:
        return _json({
          'data': {'coins': coins},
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

Future<ProviderContainer> _pump(WidgetTester tester, _LeagueApi api) async {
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
      child: MaterialApp(theme: ArcadeTheme.light, home: const LeaguesScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  test('countdown format', () {
    expect(
      formatLeagueCountdown(const Duration(days: 3, hours: 14, minutes: 9)),
      '3d 14h',
    );
    expect(
      formatLeagueCountdown(const Duration(hours: 4, minutes: 22, seconds: 15)),
      '04:22:15',
    );
    expect(formatLeagueCountdown(Duration.zero), 'Ended');
  });

  for (final (size, scale, members) in [
    (kDesignSize, 1.0, 30),
    (kSmallSize, 1.0, 30),
    (kSmallSize, 1.3, 2),
  ]) {
    testWidgets('fits $size x$scale with $members members', (tester) async {
      setScreen(tester, size, textScale: scale);
      await _pump(tester, _LeagueApi(members: members));

      expect(find.text('Silver Guild'), findsOneWidget);
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 12; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('draws both zone lines', (tester) async {
    setScreen(tester, const Size(390, 3000));
    await _pump(tester, _LeagueApi(members: 12));

    expect(find.text('PROMOTION ZONE'), findsOneWidget);
    expect(find.text('DEMOTION ZONE'), findsOneWidget);
  });

  testWidgets('claims the reward once and syncs coins', (tester) async {
    setScreen(tester, kSmallSize, textScale: 1.3);
    final api = _LeagueApi(unclaimed: true);
    final container = await _pump(tester, api);

    expect(find.text('PROMOTED!'), findsOneWidget);
    expect(find.text('+200 Coins'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final button = find.byKey(const Key('claim-league-reward'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(api.claims, 1);
    expect(find.text('PROMOTED!'), findsNothing);
    expect(find.text('Weekly reward waiting'), findsNothing);
    expect(container.read(progressionControllerProvider).coins, 210);
  });

  testWidgets('history sheet lists past weeks', (tester) async {
    setScreen(tester, kSmallSize);
    await _pump(tester, _LeagueApi());

    await tester.tap(find.byKey(const Key('league-history')));
    await tester.pumpAndSettle();

    expect(find.text('2026-W50'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the saved league when offline', (tester) async {
    setScreen(tester, kDesignSize);
    final api = _LeagueApi();
    await _pump(tester, api);

    api.offline = true;
    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('league-offline')), findsOneWidget);
    expect(find.text('Silver Guild'), findsOneWidget);
  });
}
