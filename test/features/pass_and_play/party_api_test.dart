import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/router/app_router.dart';
import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/pass_and_play/data/pass_and_play_repository.dart';
import 'package:weebdesk_app/features/pass_and_play/pass_the_bomb/presentation/pass_the_bomb_screen.dart';
import 'package:weebdesk_app/features/pass_and_play/weeb_feud/presentation/weeb_feud_screen.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

Json _answer(int rank, String text, int points) => {
  'rank': rank,
  'text': text,
  'aliases': ['alt $text'],
  'points': points,
};

/// Answers the party endpoints in the server's shapes.
class _PartyApi extends FakeApi {
  Json? completion;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final Json? body = switch (options.path) {
      PassAndPlayRepository.decksPath => {
        'pass_the_bomb': {
          'packs': [
            {
              'slug': 'classic',
              'name': 'Classic',
              'min_fuse_seconds': 12,
              'max_fuse_seconds': 28,
            },
          ],
        },
      },
      PassAndPlayRepository.bombPath => {
        'prompts': [
          {
            'id': 'b-one',
            'prompt': 'Name a live prompt',
            'example_answers': ['Zoro'],
            'difficulty': 'easy',
            'category_tag': 'characters',
            'min_fuse_seconds': 2,
            'max_fuse_seconds': 3,
          },
        ],
      },
      PassAndPlayRepository.feudPath => {
        'boards': [
          for (var i = 0; i < 3; i++)
            {
              'board_id': 'ff-$i',
              'question': 'Live board $i',
              'category_tag': 'tropes',
              'multiplier': [1, 1, 2][i],
              'answers': [_answer(1, 'Top', 60), _answer(2, 'Next', 40)],
            },
        ],
        'fast_money': [
          for (var i = 0; i < 5; i++)
            {
              'board_id': 'fm-$i',
              'question': 'Quick $i',
              'answers': [_answer(1, 'Yes', 30), _answer(2, 'No', 10)],
            },
        ],
      },
      PassAndPlayRepository.completePath => {
        'match_record_id': 1,
        'xp_earned': 25,
        'coins_earned': 8,
        'already_recorded': false,
      },
      _ => null,
    };
    if (body == null) {
      return super.fetch(options, requestStream, cancelFuture);
    }
    requests.add(options);
    if (options.path == PassAndPlayRepository.completePath) {
      completion = options.data as Json;
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  Widget app(FakeApi api, Widget home) => ProviderScope(
    overrides: api.overrides,
    child: MaterialApp(theme: ArcadeTheme.light, home: home),
  );

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a live bomb game completes once, after the last round', (
    tester,
  ) async {
    setScreen(tester, kDesignSize);
    final api = _PartyApi();
    await tester.pumpWidget(app(api, const PassTheBombScreen()));
    await tester.pump(const Duration(milliseconds: 200));
    await tapKey(tester, 'bomb-start');
    expect(find.text('Name a live prompt'), findsOneWidget);

    for (var round = 1; round <= 5; round++) {
      expect(api.completion, isNull);
      // The prompt's own 2 to 3 second fuse, far under the offline one.
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('BOOM!'), findsOneWidget);
      if (round < 5) await tapKey(tester, 'bomb-next');
    }

    expect(api.completion, containsPair('game_type', 'pass_the_bomb'));
    expect(api.completion!['idempotency_key'], startsWith('bomb_'));
    expect(api.completion, containsPair('players_count', 4));
    expect(api.completion, containsPair('rounds_played', 5));
    expect(api.completion, containsPair('duration_seconds', 10));
    expect(
      api.calls.where((c) => c.endsWith(PassAndPlayRepository.completePath)),
      hasLength(1),
    );
    expect(find.text('+25 XP'), findsOneWidget);
    expect(find.text('+8 Coins'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (size, scale) in [(kDesignSize, 1.0), (kSmallSize, 1.3)]) {
    testWidgets(
      'a live feud pays out, then plays Fast Money at $size x$scale',
      (tester) async {
        setScreen(tester, size, textScale: scale);
        final api = _PartyApi();
        await tester.pumpWidget(app(api, const WeebFeudScreen()));
        await tapKey(tester, 'feud-start');
        expect(find.textContaining('Live board'), findsOneWidget);

        // Team 1 clears all three boards: 100 x (1 + 1 + 2).
        for (var round = 0; round < 3; round++) {
          await tapKey(tester, 'feud-control-0');
          await tapKey(tester, 'feud-tile-0');
          await tapKey(tester, 'feud-tile-1');
          await tapKey(tester, 'feud-next');
        }

        expect(api.completion, containsPair('game_type', 'family_feud'));
        expect(api.completion!['idempotency_key'], startsWith('feud_'));
        expect(api.completion!['summary'], containsPair('team_a_score', 400));
        expect(api.completion!['summary'], containsPair('team_b_score', 0));
        expect(
          api.completion!['summary'],
          containsPair('winner_team', 'Team Shonen'),
        );
        expect(find.text('+25 XP'), findsOneWidget);

        await tapKey(tester, 'feud-fast-money');
        for (var q = 0; q < 5; q++) {
          await tapKey(tester, 'feud-fast-$q-0');
          expect(tester.takeException(), isNull);
          await tapKey(tester, 'feud-fast-next');
        }
        expect(find.text('Fast Money +150'), findsOneWidget);
        expect(find.byKey(const Key('feud-fast-money')), findsNothing);
        expect(
          api.calls.where(
            (c) => c.endsWith(PassAndPlayRepository.completePath),
          ),
          hasLength(1),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('the Pass & Play tab opens all three games', (tester) async {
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

    for (final (mode, opened) in [
      ('passTheBomb', 'bomb-start'),
      ('foreheadCharades', null),
      ('weebFeud', 'feud-start'),
    ]) {
      final card = find.byKey(Key('mode-$mode'));
      await tester.scrollUntilVisible(
        card,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(card, findsOneWidget);
      await tester.tap(card);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      if (opened != null) {
        expect(find.byKey(Key(opened)), findsOneWidget);
      } else {
        expect(find.text('Forehead Charades'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      appRouter.pop();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.textContaining('Coming Soon'), findsNothing);
  });
}
