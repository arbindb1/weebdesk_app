import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../../../core/storage/seen_questions_store.dart';
import '../../progression/application/progression_controller.dart';
import '../data/blitz_repository.dart';
import 'blitz_state.dart';

/// Owns the run, the question timer, and the OP clip player. Everything is torn
/// down in `ref.onDispose` when the screen leaves.
class BlitzController extends AutoDisposeNotifier<BlitzState> {
  static const Duration revealTime = Duration(milliseconds: 650);
  static const Duration tick = Duration(milliseconds: 100);
  static final String modeId = ArcadeMode.animeBlitz.name;

  late AudioPlayer _player;
  late AppLifecycleListener _lifecycle;
  StreamSubscription<PlayerState>? _playerSub;
  Timer? _ticker;
  Timer? _revealTimer;
  bool _disposed = false;
  bool _backgrounded = false;
  int _loadToken = 0;

  /// False while the run has only timed out: an untouched screen is not a play.
  bool _answered = false;

  @override
  BlitzState build() {
    _disposed = false;
    _player = AudioPlayer();
    _playerSub = _player.playerStateStream.listen(_onPlayerState);
    _lifecycle = AppLifecycleListener(
      onHide: _onBackground,
      onPause: _onBackground,
      onShow: _onForeground,
      onResume: _onForeground,
    );
    ref.onDispose(() {
      _disposed = true;
      _cancelTimers();
      _playerSub?.cancel();
      _lifecycle.dispose();
      unawaited(_player.stop().catchError((_) {}));
      unawaited(_player.dispose().catchError((_) {}));
    });
    Future.microtask(_load);
    return const BlitzState();
  }

  /// Fetches a fresh batch and starts over.
  Future<void> replay() => _load();

  /// Restarts the current OP clip from the top.
  Future<void> replayClip() async {
    if (state.phase != BlitzPhase.playing ||
        !(state.current?.isAudio ?? false)) {
      return;
    }
    try {
      await _player.seek(Duration.zero);
      unawaited(_player.play());
    } on Exception {
      // Clip unavailable; the question is still answerable by guessing.
    }
  }

  void answer(int choice) {
    if (state.phase != BlitzPhase.playing || _disposed) return;
    _answered = true;
    _resolve(choice);
  }

  // ---- Flow ----

  Future<void> _load() async {
    if (_disposed) return;
    final token = ++_loadToken;
    _answered = false;
    _cancelTimers();
    unawaited(_player.stop());
    state = const BlitzState();

    final batch = await ref.read(blitzRepositoryProvider).fetchBatch();
    if (_disposed || token != _loadToken) return;

    final best = ref
        .read(arcadeStateControllerProvider)
        .bonus(modeId)
        .highScore;
    state = BlitzState(
      phase: BlitzPhase.playing,
      questions: batch.questions,
      bestStreak: best,
      isOffline: batch.isOffline,
    );
    _startQuestion();
  }

  void _startQuestion() {
    final q = state.current;
    if (q == null) return _finish(BlitzEnd.cleared);
    if (!state.isOffline) {
      ref.read(seenQuestionsStoreProvider).record(SeenQuestionsStore.blitz, q.id);
    }
    state = state.copyWith(
      phase: BlitzPhase.playing,
      remaining: BlitzState.limitFor(state.streak),
      limit: BlitzState.limitFor(state.streak),
      clearSelected: true,
    );
    _startTicker();
    final url = q.audioUrl;
    if (url != null) {
      unawaited(_playClip(url));
    } else {
      unawaited(_player.stop());
    }
  }

  Future<void> _playClip(String url) async {
    try {
      await _player.setUrl(url);
      if (_disposed || _backgrounded || state.current?.audioUrl != url) return;
      unawaited(_player.play());
    } on Exception {
      // Load failed or was interrupted by the next question.
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    if (_backgrounded || state.phase != BlitzPhase.playing) return;
    _ticker = Timer.periodic(tick, (_) {
      final left = state.remaining - tick;
      if (left > Duration.zero) {
        state = state.copyWith(remaining: left);
      } else {
        state = state.copyWith(remaining: Duration.zero);
        _resolve(null);
      }
    });
  }

  void _resolve(int? choice) {
    _ticker?.cancel();
    unawaited(_player.pause());
    final q = state.current!;
    final correct = choice == q.correctIndex;

    // The sfx service already honours the global sfxMuted toggle.
    ref
        .read(arcadeSfxServiceProvider)
        .play(correct ? ArcadeSound.win : ArcadeSound.lose);
    if (correct) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.heavyImpact();
    }

    state = state.copyWith(
      phase: BlitzPhase.reveal,
      selected: choice,
      streak: correct ? state.streak + 1 : state.streak,
    );

    _revealTimer = Timer(revealTime, () {
      if (_disposed) return;
      if (!correct) {
        return _finish(choice == null ? BlitzEnd.timeout : BlitzEnd.wrong);
      }
      if (state.index + 1 >= state.questions.length) {
        return _finish(BlitzEnd.cleared);
      }
      state = state.copyWith(index: state.index + 1);
      _startQuestion();
    });
  }

  void _finish(BlitzEnd end) {
    _cancelTimers();
    unawaited(_player.stop());
    final streak = state.streak;
    state = state.copyWith(
      phase: BlitzPhase.over,
      end: end,
      bestStreak: max(streak, state.bestStreak),
      isNewBest: streak > state.bestStreak,
    );
    if (!_answered) return;
    unawaited(
      ref
          .read(arcadeStateControllerProvider.notifier)
          .recordBonusRun(modeId, score: streak),
    );
    unawaited(
      ref
          .read(progressionControllerProvider.notifier)
          .recordMatch(
            source: 'anime_blitz',
            won: end == BlitzEnd.cleared,
            score: min(streak * 100, 10000),
            roundsPlayed: (state.index + 1).clamp(1, 100),
          ),
    );
  }

  // ---- Lifecycle ----

  void _onBackground() {
    if (_disposed) return;
    _backgrounded = true;
    _ticker?.cancel();
    unawaited(_player.pause());
  }

  void _onForeground() {
    if (_disposed) return;
    _backgrounded = false;
    if (state.phase != BlitzPhase.playing) return;
    _startTicker();
    if (state.current?.isAudio ?? false) unawaited(_player.play());
  }

  void _onPlayerState(PlayerState s) {
    if (_disposed) return;
    final playing = s.playing && s.processingState != ProcessingState.completed;
    if (playing != state.isAudioPlaying) {
      state = state.copyWith(isAudioPlaying: playing);
    }
  }

  void _cancelTimers() {
    _ticker?.cancel();
    _revealTimer?.cancel();
    _ticker = null;
    _revealTimer = null;
  }
}

final blitzControllerProvider =
    NotifierProvider.autoDispose<BlitzController, BlitzState>(
      BlitzController.new,
    );
