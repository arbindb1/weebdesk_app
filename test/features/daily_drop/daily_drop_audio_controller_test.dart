import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/features/daily_drop/application/daily_drop_audio_controller.dart';
import 'package:weebdesk_app/features/daily_drop/data/clip_player.dart';

import 'daily_drop_fakes.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final puzzle = testPuzzle();

  ProviderContainer containerFor(FakePlayerFactory factory) {
    final c = ProviderContainer(
      overrides: [clipPlayerFactoryProvider.overrideWithValue(factory.call)],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('pre-buffers 1s, 2s, 4s in order, one player each', () async {
    final factory = FakePlayerFactory();
    final c = containerFor(factory);
    c.listen(dailyDropAudioProvider(puzzle), (_, _) {});
    await pumpEventQueue();

    expect(factory.players.map((p) => p.url), [
      'https://cdn.test/1s.mp3',
      'https://cdn.test/2s.mp3',
      'https://cdn.test/4s.mp3',
    ]);
    // Each player stops at its clip length, so one full theme can serve all.
    expect(factory.players.map((p) => p.end), const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ]);
    expect(
      c.read(dailyDropAudioProvider(puzzle)).loads,
      everyElement(ClipLoad.ready),
    );
  });

  test(
    'disposing the provider cancels streams and disposes every player',
    () async {
      final factory = FakePlayerFactory();
      final c = containerFor(factory);
      final sub = c.listen(dailyDropAudioProvider(puzzle), (_, _) {});
      await pumpEventQueue();
      expect(factory.players, hasLength(3));
      expect(factory.players.every((p) => p.hasListener), isTrue);

      sub.close();
      await c.pump(); // autoDispose runs once the last listener is gone.

      expect(factory.players.every((p) => p.disposed), isTrue);
      expect(factory.players.any((p) => p.hasListener), isFalse);
    },
  );

  test('a load that finishes after disposal is ignored', () async {
    final gate = Completer<void>();
    final factory = FakePlayerFactory(gate: gate);
    final c = containerFor(factory);
    final sub = c.listen(dailyDropAudioProvider(puzzle), (_, _) {});

    sub.close();
    await c.pump();
    gate.complete();
    await pumpEventQueue(); // Would throw if state were set after dispose.

    expect(factory.players.every((p) => p.disposed), isTrue);
  });

  test('playing one clip pauses the others', () async {
    final factory = FakePlayerFactory();
    final c = containerFor(factory);
    c.listen(dailyDropAudioProvider(puzzle), (_, _) {});
    await pumpEventQueue();

    c.read(dailyDropAudioProvider(puzzle).notifier).play(1);
    await pumpEventQueue();

    expect(factory.players[1].replays, 1);
    expect(factory.players[0].pauses, 1);
    expect(factory.players[2].pauses, 1);
    expect(c.read(dailyDropAudioProvider(puzzle)).playingIndex, 1);
  });

  test('load error offers retry and does not play', () async {
    final factory = FakePlayerFactory(failFirstLoad: true);
    final c = containerFor(factory);
    c.listen(dailyDropAudioProvider(puzzle), (_, _) {});
    await pumpEventQueue();
    final ctl = c.read(dailyDropAudioProvider(puzzle).notifier);

    expect(c.read(dailyDropAudioProvider(puzzle)).loads[0], ClipLoad.error);
    ctl.play(0);
    expect(factory.players[0].replays, 0);

    factory.players[0].failLoad = false;
    await ctl.retry(0);
    expect(c.read(dailyDropAudioProvider(puzzle)).loads[0], ClipLoad.ready);
  });

  test('pauses every player when the app is backgrounded', () async {
    final factory = FakePlayerFactory();
    final c = containerFor(factory);
    c.listen(dailyDropAudioProvider(puzzle), (_, _) {});
    await pumpEventQueue();

    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    addTearDown(() {
      for (final s in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        binding.handleAppLifecycleStateChanged(s);
      }
    });

    expect(factory.players.every((p) => p.pauses > 0), isTrue);
  });
}
