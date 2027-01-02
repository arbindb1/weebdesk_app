import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/network/dio_client.dart';
import 'package:weebdesk_app/core/network/token_store.dart';
import 'package:weebdesk_app/features/anime_blitz/application/blitz_state.dart';
import 'package:weebdesk_app/features/pass_and_play/data/pass_and_play_repository.dart';
import 'package:weebdesk_app/features/progression/application/progression_controller.dart';
import 'package:weebdesk_app/features/progression/data/match_outbox.dart';
import 'package:weebdesk_app/features/progression/domain/daily_quests.dart';
import 'package:weebdesk_app/features/progression/domain/player_progression.dart';
import 'package:weebdesk_app/features/progression/presentation/daily_quest_card.dart';
import 'package:weebdesk_app/features/progression/presentation/match_reward_banner.dart';

import '../test_utils/fake_api.dart';
import '../test_utils/hive_test_setup.dart';
import '../test_utils/screen_sizes.dart';

Map<String, dynamic> _quests({bool claimed = false}) => {
  'date': '2027-01-02',
  'quests': [
    {
      'key': 'play_3',
      'title': 'Finish 3 games',
      'source': null,
      'target': 3,
      'progress': 3,
      'coins': 15,
      'claimed': claimed,
    },
    {
      'key': 'blind_rank',
      'title': 'Lock in a Blind Rank 5',
      'source': 'blind_rank',
      'target': 1,
      'progress': 0,
      'coins': 20,
      'claimed': false,
    },
  ],
  'all_clear': {'coins': 40, 'claimed': false},
};

/// Offline until [online]; [status] is then what record calls answer.
class _Api implements HttpClientAdapter {
  bool online = false;
  int status = 200;
  final List<RequestOptions> sent = [];

  Iterable<RequestOptions> get posts => sent.where((r) => r.method == 'POST');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!online) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    sent.add(options);
    final Object data;
    if (options.path.endsWith('/claim')) {
      data = {
        'claimed': true,
        'coins_awarded': 15,
        'coins': 115,
        'daily_quests': _quests(claimed: true),
      };
    } else if (options.method == 'POST') {
      data = {
        'duplicate': false,
        'awarded': {'xp': 10, 'coins': 5},
        'progression': {'coins': 105},
      };
    } else {
      data = {'coins': 100, 'streak_freezes': 1, 'daily_quests': _quests()};
    }
    return ResponseBody.fromString(
      jsonEncode({'data': data}),
      options.method == 'POST' ? status : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  List<Override> overrides(_Api api) => [
    tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
    httpClientAdapterProvider.overrideWithValue(api),
  ];

  (ProviderContainer, ProgressionController) start(_Api api) {
    final container = ProviderContainer(overrides: overrides(api));
    addTearDown(container.dispose);
    return (container, container.read(progressionControllerProvider.notifier));
  }

  group('offline matches', () {
    test('are queued, then sent once with the same key', () async {
      final api = _Api();
      final (_, controller) = start(api);
      await controller.refresh();

      expect(await controller.recordMatch(source: 'a', won: true), isNull);
      expect(await controller.recordMatch(source: 'b', won: false), isNull);
      final keys = [
        for (final m in const MatchOutbox().pending())
          m.body['idempotency_key'],
      ];
      expect(keys.toSet(), hasLength(2));

      api.online = true;
      await controller.refresh();
      await controller.refresh();

      expect([
        for (final r in api.posts) (r.data as Map)['idempotency_key'],
      ], keys);
      expect(const MatchOutbox().pending(), isEmpty);
    });

    test('a finished party is queued for its own endpoint', () async {
      final api = _Api();
      final (container, controller) = start(api);
      await controller.refresh();
      final reward = await container
          .read(passAndPlayRepositoryProvider)
          .completePassAndPlaySession(
            gameType: 'pass_the_bomb',
            idempotencyKey: 'party-1',
            playersCount: 4,
            roundsPlayed: 3,
            durationSeconds: 200,
            summary: const {},
          );
      expect(reward, isNull);

      api.online = true;
      await controller.refresh();
      expect(api.posts.single.path, PassAndPlayRepository.completePath);
      expect(const MatchOutbox().pending(), isEmpty);
    });

    test('a server fault keeps the match, a refusal drops it', () async {
      final api = _Api()
        ..online = true
        ..status = 500;
      final (_, controller) = start(api);
      await controller.refresh();
      await controller.recordMatch(source: 'a', won: true);
      await controller.refresh();
      expect(const MatchOutbox().pending(), hasLength(1));

      api.status = 422;
      await controller.refresh();
      expect(const MatchOutbox().pending(), isEmpty);

      await controller.recordMatch(source: 'a', won: true);
      expect(const MatchOutbox().pending(), isEmpty);
    });

    test('the queue is capped at the newest entries', () async {
      const outbox = MatchOutbox();
      for (var i = 0; i < MatchOutbox.cap + 5; i++) {
        await outbox.add('/x', {'idempotency_key': '$i'});
      }
      expect(outbox.pending(), hasLength(MatchOutbox.cap));
      expect(outbox.pending().first.body['idempotency_key'], '5');
    });
  });

  test('quests and freezes survive a match and a cache round trip', () async {
    final api = _Api()..online = true;
    final (container, controller) = start(api);
    await controller.refresh();
    await controller.recordMatch(source: 'a', won: true);

    final p = PlayerProgression.fromJson(
      container.read(progressionControllerProvider).toJson(),
    );
    expect(p.coins, 105);
    expect(p.dailyQuests!.quests, hasLength(2));
    expect(p.dailyQuests!.isCurrent(DateTime.utc(2027, 1, 2, 23)), isTrue);
    expect(p.dailyQuests!.isCurrent(DateTime.utc(2027, 1, 3)), isFalse);
  });

  testWidgets('quest card claims coins and links to the game', (tester) async {
    setScreen(tester, kSmallSize, textScale: 1.3);
    final api = _Api()..online = true;
    final opened = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(api),
        child: MaterialApp(
          theme: ArcadeTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Consumer(
                builder: (context, ref, _) => DailyQuestCard(
                  quests:
                      ref.watch(progressionControllerProvider).dailyQuests ??
                      DailyQuests.fromJson(_quests()),
                  onPlay: opened.add,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('quest-blind_rank')));
    expect(opened, ['/arcade/blind-rank']);

    await tester.tap(find.byKey(const Key('quest-play_3')));
    await tester.pumpAndSettle();
    expect(api.posts.single.path, endsWith('/quests/play_3/claim'));
    expect(find.text('+15 coins!'), findsOneWidget);
    expect(find.text('Claim 15'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the reward bar shows XP inside the level', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ArcadeTheme.light,
        home: const Scaffold(
          body: MatchRewardBanner(
            award: MatchAward(xp: 30),
            progression: PlayerProgression(
              xp: 1280,
              level: 5,
              currentLevelXp: 80,
              nextLevelXp: 300,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('80 / 300'), findsOneWidget);
  });

  test('a Blitz run speeds up with the streak', () {
    expect([0, 4, 5, 9, 10, 14].map((s) => BlitzState.limitFor(s).inSeconds), [
      10,
      10,
      8,
      8,
      6,
      6,
    ]);
  });
}
