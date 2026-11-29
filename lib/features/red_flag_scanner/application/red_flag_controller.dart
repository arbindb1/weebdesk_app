import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/red_flag_repository.dart';
import '../domain/trope_prompt.dart';

class RedFlagState {
  const RedFlagState({
    required this.prompts,
    required this.currentIndex,
    required this.score,
    required this.lastAnswerCorrect,
  });

  final List<TropePrompt> prompts;
  final int currentIndex;
  final int score;
  final bool? lastAnswerCorrect;

  TropePrompt? get currentPrompt =>
      currentIndex < prompts.length ? prompts[currentIndex] : null;

  bool get isFinished => currentIndex >= prompts.length;

  RedFlagState copyWith({
    int? currentIndex,
    int? score,
    bool? lastAnswerCorrect,
  }) {
    return RedFlagState(
      prompts: prompts,
      currentIndex: currentIndex ?? this.currentIndex,
      score: score ?? this.score,
      lastAnswerCorrect: lastAnswerCorrect,
    );
  }
}

class RedFlagController extends Notifier<RedFlagState> {
  @override
  RedFlagState build() {
    final prompts = ref.read(redFlagRepositoryProvider).fetchPrompts();
    return RedFlagState(
      prompts: prompts,
      currentIndex: 0,
      score: 0,
      lastAnswerCorrect: null,
    );
  }

  void answer(bool guessedRedFlag) {
    final prompt = state.currentPrompt;
    if (prompt == null) return;

    final correct = guessedRedFlag == prompt.isRedFlag;
    state = state.copyWith(
      score: correct ? state.score + 1 : state.score,
      lastAnswerCorrect: correct,
      currentIndex: state.currentIndex + 1,
    );
  }

  void restart() {
    final prompts = ref.read(redFlagRepositoryProvider).fetchPrompts();
    state = RedFlagState(
      prompts: prompts,
      currentIndex: 0,
      score: 0,
      lastAnswerCorrect: null,
    );
  }
}

final redFlagControllerProvider =
    NotifierProvider<RedFlagController, RedFlagState>(RedFlagController.new);
