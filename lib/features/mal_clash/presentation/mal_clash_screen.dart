import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_button.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../../core/ui/arcade_sheet.dart';
import '../application/mal_clash_controller.dart';
import 'widgets/clash_split.dart';
import 'widgets/game_over_sheet.dart';
import 'widgets/stat_switcher.dart';
import 'widgets/streak_counter.dart';

class MalClashScreen extends ConsumerWidget {
  const MalClashScreen({super.key});

  Future<void> _showGameOver(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(malClashControllerProvider.notifier);
    final replay = await showArcadeSheet<bool>(
      context,
      GameOverSheet(run: ref.read(malClashControllerProvider)),
    );
    if (replay == true && context.mounted) controller.replay();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final run = ref.watch(malClashControllerProvider);
    final controller = ref.read(malClashControllerProvider.notifier);
    final best = ref.watch(
      arcadeStateControllerProvider.select((s) => s.malClash.highScore),
    );

    ref.listen(malClashControllerProvider, (previous, next) {
      if (previous?.phase == next.phase) return;
      if (next.phase == ClashPhase.revealed) {
        next.result!.correct
            ? HapticFeedback.mediumImpact()
            : HapticFeedback.heavyImpact();
      } else if (next.phase == ClashPhase.over) {
        _showGameOver(context, ref);
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArcadeScreenHeader(
              eyebrow: 'Mode 02 · Higher or lower',
              title: 'MAL Clash',
              accent: t.malClash,
              actions: [StreakCounter(streak: run.streak, best: best)],
            ),
            StatSwitcher(
              selected: run.stat,
              onSelected: controller.selectStat,
            ),
            Expanded(
              child: switch (run.phase) {
                ClashPhase.loading => Center(
                  child: CircularProgressIndicator(color: t.malClash),
                ),
                ClashPhase.loadFailed => _LoadError(
                  message: run.error!,
                  onRetry: controller.retry,
                ),
                _ => ClashSplit(
                  run: run,
                  onGuess: controller.guess,
                  onResults: () => _showGameOver(context, ref),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(t.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.arcadeText.bodyMedium,
            ),
            const SizedBox(height: 16),
            ArcadeButton(
              key: const Key('mal-clash-retry'),
              label: 'Retry',
              icon: Icons.refresh_rounded,
              accent: t.malClash,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
