import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../data/chrono_drop_repository.dart';
import '../domain/chrono_anime.dart';
import '../domain/chrono_timeline.dart';
import 'chrono_drop_state.dart';

/// One run: drop cards until the first miss.
class ChronoDropController extends AutoDisposeNotifier<ChronoDropState> {
  /// How long the revealed year stays up before moving on.
  static const Duration revealHold = Duration(milliseconds: 1600);

  final List<ChronoAnime> _queue = [];

  /// Titles already dealt this run, so refills never repeat a card, even
  /// when an offline refill follows an online batch.
  final Set<String> _seen = {};
  Timer? _advance;
  bool _offline = false;

  /// Bumped on restart and dispose so late batches are dropped.
  int _run = 0;

  @override
  ChronoDropState build() {
    ref.onDispose(() {
      _run++;
      _advance?.cancel();
    });
    Future.microtask(_start);
    return const ChronoDropState();
  }

  void replay() => _start();

  Future<void> _start() async {
    final run = ++_run;
    _advance?.cancel();
    _queue.clear();
    _seen.clear();
    _offline = false;
    state = ChronoDropState(
      startingBest: ref
          .read(arcadeStateControllerProvider)
          .bonus(ArcadeMode.chronoDrop.name)
          .highScore,
    );
    await _refill(run);
    if (run != _run) return;
    state = state.next(
      phase: ChronoPhase.loading,
      timeline: ChronoTimeline.start(_queue.removeAt(0)),
      isOffline: _offline,
    );
    await _deal();
  }

  Future<void> _refill(int run) async {
    final batch = await ref.read(chronoDropRepositoryProvider).fetchBatch();
    if (run != _run) return;
    _offline = _offline || batch.isOffline;
    for (final anime in batch.items) {
      if (_seen.add(anime.title.toLowerCase())) _queue.add(anime);
    }
  }

  Future<void> _deal() async {
    final run = _run;
    if (_queue.isEmpty) {
      state = state.next(phase: ChronoPhase.loading);
      await _refill(run);
      if (run != _run) return;
    }
    if (_queue.isEmpty) {
      _finish();
      return;
    }
    state = state.next(
      phase: ChronoPhase.guessing,
      dealt: _queue.removeAt(0),
      isOffline: _offline,
    );
  }

  void guessSide(ChronoSide side) {
    if (state.usesGaps) return;
    _resolve((timeline, card) => timeline.fitsSide(card, side));
  }

  void guessGap(int gap) {
    if (!state.usesGaps) return;
    _resolve((timeline, card) => timeline.fitsGap(card, gap));
  }

  void _resolve(bool Function(ChronoTimeline, ChronoAnime) judge) {
    final timeline = state.timeline;
    final card = state.dealt;
    if (state.phase != ChronoPhase.guessing ||
        timeline == null ||
        card == null) {
      return;
    }
    final correct = judge(timeline, card);
    state = state.next(
      phase: ChronoPhase.revealed,
      dealt: card,
      correct: correct,
    );
    _advance = Timer(revealHold, () {
      if (!correct) {
        _finish();
        return;
      }
      state = state.next(
        phase: ChronoPhase.loading,
        timeline: timeline.insert(card),
        streak: state.streak + 1,
      );
      _deal();
    });
  }

  /// Ends the run and records the streak; `highScore` keeps the best one.
  void _finish() {
    state = state.next(
      phase: ChronoPhase.over,
      dealt: state.dealt,
      correct: state.correct,
    );
    unawaited(
      ref
          .read(arcadeStateControllerProvider.notifier)
          .recordBonusRun(ArcadeMode.chronoDrop.name, score: state.streak),
    );
  }
}

final chronoDropControllerProvider =
    NotifierProvider.autoDispose<ChronoDropController, ChronoDropState>(
      ChronoDropController.new,
    );
