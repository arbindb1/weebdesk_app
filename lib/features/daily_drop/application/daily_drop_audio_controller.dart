import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/clip_player.dart';
import '../domain/daily_drop_puzzle.dart';

enum ClipLoad { loading, ready, error }

@immutable
class DailyDropAudioState {
  const DailyDropAudioState({required this.loads, this.playingIndex});

  final List<ClipLoad> loads;

  /// Clip currently audible, if any.
  final int? playingIndex;

  bool isReady(int index) =>
      index < loads.length && loads[index] == ClipLoad.ready;

  DailyDropAudioState copyWith({
    List<ClipLoad>? loads,
    int? Function()? playing,
  }) => DailyDropAudioState(
    loads: loads ?? this.loads,
    playingIndex: playing == null ? playingIndex : playing(),
  );
}

/// Owns one player per clip (1s, 2s, 4s), pre-buffered when the puzzle opens.
/// Disposed with the screen; pauses when the app leaves the foreground.
class DailyDropAudioController
    extends AutoDisposeFamilyNotifier<DailyDropAudioState, DailyDropPuzzle> {
  final List<ClipPlayer> _players = [];
  final List<StreamSubscription<bool>> _subs = [];
  bool _disposed = false;

  @override
  DailyDropAudioState build(DailyDropPuzzle puzzle) {
    // read, not watch: players are built once per puzzle, never rebuilt.
    final create = ref.read(clipPlayerFactoryProvider);
    final lifecycle = AppLifecycleListener(
      onStateChange: (s) {
        if (s != AppLifecycleState.resumed) pauseAll();
      },
    );

    ref.onDispose(() {
      _disposed = true;
      lifecycle.dispose();
      for (final sub in _subs) {
        sub.cancel();
      }
      for (final player in _players) {
        player.dispose();
      }
      _subs.clear();
      _players.clear();
    });

    for (final (i, _) in puzzle.clips.indexed) {
      final player = create();
      _players.add(player);
      _subs.add(
        player.audibleStream.listen((audible) => _onAudible(i, audible)),
      );
    }
    for (var i = 0; i < puzzle.clips.length; i++) {
      unawaited(_load(i));
    }
    return DailyDropAudioState(
      loads: List.filled(puzzle.clips.length, ClipLoad.loading),
    );
  }

  Future<void> _load(int index) async {
    var result = ClipLoad.ready;
    try {
      final clip = arg.clips[index];
      await _players[index].load(
        clip.url,
        end: Duration(milliseconds: clip.durationMs),
      );
    } catch (_) {
      result = ClipLoad.error;
    }
    // A load can finish after the screen closed.
    if (_disposed) return;
    final loads = [...state.loads]..[index] = result;
    state = state.copyWith(loads: loads);
  }

  void _onAudible(int index, bool audible) {
    if (_disposed) return;
    if (audible) {
      state = state.copyWith(playing: () => index);
    } else if (state.playingIndex == index) {
      state = state.copyWith(playing: () => null);
    }
  }

  /// Plays [index] from the start; only one clip is audible at a time.
  void play(int index) {
    if (_disposed || !state.isReady(index)) return;
    for (final (i, player) in _players.indexed) {
      if (i != index) unawaited(player.pause());
    }
    _players[index].replay();
    state = state.copyWith(playing: () => index);
  }

  Future<void> retry(int index) async {
    if (_disposed || state.loads[index] != ClipLoad.error) return;
    final loads = [...state.loads]..[index] = ClipLoad.loading;
    state = state.copyWith(loads: loads);
    await _load(index);
  }

  Future<void> pauseAll() async {
    if (_disposed) return;
    await Future.wait([for (final p in _players) p.pause()]);
  }
}

final dailyDropAudioProvider = NotifierProvider.autoDispose
    .family<DailyDropAudioController, DailyDropAudioState, DailyDropPuzzle>(
      DailyDropAudioController.new,
    );
