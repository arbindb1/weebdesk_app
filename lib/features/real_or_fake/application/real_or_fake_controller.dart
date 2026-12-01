import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../data/title_seeds.dart';
import '../domain/light_novel_title.dart';

const Duration kRealOrFakeFlash = Duration(milliseconds: 600);

@immutable
class RealOrFakeState {
  const RealOrFakeState({
    required this.deck,
    required this.best,
    this.index = 0,
    this.streak = 0,
    this.correct,
    this.previous,
    this.over = false,
    this.isNewBest = false,
  });

  final List<LightNovelTitle> deck;
  final int best;
  final int index;
  final int streak;

  /// Verdict on [current] while it flashes; null while waiting for a guess.
  final bool? correct;

  /// Last title answered correctly, so its fact stays readable.
  final LightNovelTitle? previous;
  final bool over;
  final bool isNewBest;

  LightNovelTitle get current => deck[index];

  /// Every title in the deck was answered correctly.
  bool get cleared => over && streak == deck.length;
}

/// One run: guess until the first miss or the deck is cleared. The best run is
/// the mode's `bonusModes` high score.
class RealOrFakeController extends AutoDisposeNotifier<RealOrFakeState> {
  Timer? _advance;

  @override
  RealOrFakeState build() {
    ref.onDispose(() => _advance?.cancel());
    return _newRun(
      ref
          .read(arcadeStateControllerProvider)
          .bonus(ArcadeMode.realOrFake.name)
          .highScore,
    );
  }

  RealOrFakeState _newRun(int best) =>
      RealOrFakeState(deck: [...kTitleSeeds]..shuffle(Random()), best: best);

  /// Returns the verdict, or null when the tap is ignored.
  bool? guess({required bool real}) {
    final s = state;
    if (s.over || s.correct != null) return null;

    final correct = s.current.isReal == real;
    final streak = correct ? s.streak + 1 : s.streak;
    final newBest = streak > s.best;
    state = RealOrFakeState(
      deck: s.deck,
      index: s.index,
      streak: streak,
      best: newBest ? streak : s.best,
      correct: correct,
      previous: s.previous,
      isNewBest: s.isNewBest || newBest,
    );

    // Saved as soon as it is beaten, so leaving mid-run keeps it.
    final ended = !correct || streak == s.deck.length;
    if (newBest || ended) {
      unawaited(
        ref
            .read(arcadeStateControllerProvider.notifier)
            .recordBonusRun(ArcadeMode.realOrFake.name, score: streak),
      );
    }

    _advance = Timer(kRealOrFakeFlash, () => _next(ended: ended));
    return correct;
  }

  void _next({required bool ended}) {
    final s = state;
    state = RealOrFakeState(
      deck: s.deck,
      index: ended ? s.index : s.index + 1,
      streak: s.streak,
      best: s.best,
      previous: ended ? s.previous : s.current,
      over: ended,
      isNewBest: s.isNewBest,
    );
  }

  void replay() {
    _advance?.cancel();
    state = _newRun(state.best);
  }
}

final realOrFakeControllerProvider =
    NotifierProvider.autoDispose<RealOrFakeController, RealOrFakeState>(
      RealOrFakeController.new,
    );
