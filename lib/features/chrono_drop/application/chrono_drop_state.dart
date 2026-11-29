import 'package:flutter/foundation.dart';

import '../domain/chrono_anime.dart';
import '../domain/chrono_timeline.dart';

enum ChronoPhase { loading, guessing, revealed, over }

@immutable
class ChronoDropState {
  const ChronoDropState({
    this.phase = ChronoPhase.loading,
    this.timeline,
    this.dealt,
    this.correct,
    this.streak = 0,
    this.startingBest = 0,
    this.isOffline = false,
  });

  /// From this streak on, the player picks an exact gap.
  static const int gapStreak = 3;

  final ChronoPhase phase;

  /// Null only before the first batch arrives.
  final ChronoTimeline? timeline;

  /// The card waiting to be placed, or the one that ended the run.
  final ChronoAnime? dealt;

  /// Result of the guess on [dealt]; null while it is unanswered.
  final bool? correct;
  final int streak;

  /// Personal best when this run began.
  final int startingBest;
  final bool isOffline;

  bool get usesGaps => streak >= gapStreak;

  bool get isNewBest => streak > startingBest;

  int get best => isNewBest ? streak : startingBest;

  /// The run ended because no unseen card was left, not on a miss.
  bool get clearedDeck => phase == ChronoPhase.over && dealt == null;

  /// [dealt] and [correct] are replaced, not merged.
  ChronoDropState next({
    required ChronoPhase phase,
    ChronoTimeline? timeline,
    ChronoAnime? dealt,
    bool? correct,
    int? streak,
    bool? isOffline,
  }) {
    return ChronoDropState(
      phase: phase,
      timeline: timeline ?? this.timeline,
      dealt: dealt,
      correct: correct,
      streak: streak ?? this.streak,
      startingBest: startingBest,
      isOffline: isOffline ?? this.isOffline,
    );
  }
}
