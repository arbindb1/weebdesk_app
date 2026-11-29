import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/red_flag_controller.dart';
import 'widgets/trope_card.dart';

class RedFlagScannerScreen extends ConsumerWidget {
  const RedFlagScannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(redFlagControllerProvider);
    final controller = ref.read(redFlagControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Red Flag Scanner')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: state.isFinished
              ? _ResultView(score: state.score, total: state.prompts.length, onRestart: controller.restart)
              : _PromptView(state: state, onAnswer: controller.answer),
        ),
      ),
    );
  }
}

class _PromptView extends StatelessWidget {
  const _PromptView({required this.state, required this.onAnswer});

  final RedFlagState state;
  final void Function(bool guessedRedFlag) onAnswer;

  @override
  Widget build(BuildContext context) {
    final prompt = state.currentPrompt!;
    return Column(
      children: [
        Text('Prompt ${state.currentIndex + 1} / ${state.prompts.length}'),
        const SizedBox(height: 16),
        Expanded(child: Center(child: TropeCard(prompt: prompt))),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonal(
                onPressed: () => onAnswer(false),
                child: const Text('Not a Red Flag'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => onAnswer(true),
                child: const Text('Red Flag'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.score,
    required this.total,
    required this.onRestart,
  });

  final int score;
  final int total;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'You scored $score / $total',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRestart, child: const Text('Play Again')),
        ],
      ),
    );
  }
}
