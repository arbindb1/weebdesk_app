import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/fx/arcade_fx.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_error_card.dart';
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
        if (!next.result!.correct) {
          ArcadeFx.miss(context, label: 'Nope!');
        } else if (next.streak % 5 == 0) {
          ArcadeFx.celebrate(context, label: '${next.streak} in a row!');
        } else {
          ArcadeFx.hit(context, label: '+1');
        }
      } else if (next.phase == ClashPhase.over) {
        if (next.isNewBest) ArcadeFx.celebrate(context, label: 'New best!');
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
              actions: [
                // The run ended on a miss, so no streak is active.
                StreakCounter(
                  streak: run.phase == ClashPhase.over ? 0 : run.streak,
                  best: best,
                ),
              ],
            ),
            StatSwitcher(selected: run.stat, onSelected: controller.selectStat),
            Expanded(
              child: switch (run.phase) {
                ClashPhase.loading => Center(
                  child: CircularProgressIndicator(color: t.malClash),
                ),
                ClashPhase.loadFailed => ArcadeErrorView(
                  message: run.error!,
                  accent: t.malClash,
                  retryKey: const Key('mal-clash-retry'),
                  onRetry: controller.retry,
                ),
                _ => ClashSplit(
                  run: run,
                  onGuess: controller.guess,
                  onResults: () => _showGameOver(context, ref),
                  onReplay: controller.replay,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
