import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/mal_clash_controller.dart';
import 'widgets/stat_compare_card.dart';

class MalClashScreen extends ConsumerWidget {
  const MalClashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(malClashControllerProvider);
    final controller = ref.read(malClashControllerProvider.notifier);
    final pair = state.pair;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MAL Clash'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('Round ${state.roundsPlayed}')),
          ),
        ],
      ),
      body: SafeArea(
        child: state.isLoading || pair == null
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Which anime has the higher score?'),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: StatCompareCard(
                              anime: pair.$1,
                              isWinner: pair.$1.score >= pair.$2.score,
                              isRevealed: state.winnerId != null,
                              onTap: () => controller.pickWinner(pair.$1.id),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCompareCard(
                              anime: pair.$2,
                              isWinner: pair.$2.score >= pair.$1.score,
                              isRevealed: state.winnerId != null,
                              onTap: () => controller.pickWinner(pair.$2.id),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: state.winnerId == null
                          ? null
                          : controller.nextRound,
                      child: const Text('Next Clash'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
