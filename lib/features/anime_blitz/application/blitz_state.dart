import 'package:flutter/foundation.dart';

import '../domain/blitz_question.dart';

enum BlitzPhase { loading, playing, reveal, over }

enum BlitzEnd { wrong, timeout, cleared }

@immutable
class BlitzState {
  const BlitzState({
    this.phase = BlitzPhase.loading,
    this.questions = const [],
    this.index = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.remaining = totalTime,
    this.limit = totalTime,
    this.selected,
    this.end,
    this.isNewBest = false,
    this.isAudioPlaying = false,
    this.isOffline = false,
  });

  static const Duration totalTime = Duration(seconds: 10);

  /// Time allowed per question: a run speeds up at 5 and again at 10 in a row.
  static Duration limitFor(int streak) => switch (streak) {
    >= 10 => const Duration(seconds: 6),
    >= 5 => const Duration(seconds: 8),
    _ => totalTime,
  };

  final BlitzPhase phase;
  final List<BlitzQuestion> questions;
  final int index;
  final int streak;
  final int bestStreak;
  final Duration remaining;

  /// What [remaining] started at for this question.
  final Duration limit;

  /// Tapped choice; null on timeout or before answering.
  final int? selected;
  final BlitzEnd? end;
  final bool isNewBest;
  final bool isAudioPlaying;
  final bool isOffline;

  BlitzQuestion? get current =>
      index < questions.length ? questions[index] : null;

  /// 1.0 at the start of a question, 0.0 at timeout.
  double get timeFraction =>
      (remaining.inMilliseconds / limit.inMilliseconds).clamp(0.0, 1.0);

  BlitzState copyWith({
    BlitzPhase? phase,
    int? index,
    int? streak,
    int? bestStreak,
    Duration? remaining,
    Duration? limit,
    int? selected,
    bool clearSelected = false,
    BlitzEnd? end,
    bool? isNewBest,
    bool? isAudioPlaying,
  }) {
    return BlitzState(
      phase: phase ?? this.phase,
      questions: questions,
      index: index ?? this.index,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      remaining: remaining ?? this.remaining,
      limit: limit ?? this.limit,
      selected: clearSelected ? null : (selected ?? this.selected),
      end: end ?? this.end,
      isNewBest: isNewBest ?? this.isNewBest,
      isAudioPlaying: isAudioPlaying ?? this.isAudioPlaying,
      isOffline: isOffline,
    );
  }
}
