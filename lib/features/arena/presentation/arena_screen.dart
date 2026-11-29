import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/fx/arcade_fx.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../application/arena_controller.dart';
import '../application/arena_run_state.dart';
import 'widgets/arena_load_error.dart';
import 'widgets/champion_view.dart';
import 'widgets/matchup_view.dart';

class ArenaScreen extends ConsumerWidget {
  const ArenaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final run = ref.watch(arenaControllerProvider);
    final controller = ref.read(arenaControllerProvider.notifier);

    ref.listen(arenaControllerProvider, (previous, next) {
      if (previous?.phase == next.phase) return;
      if (next.phase == ArenaPhase.advancing) {
        ArcadeFx.hit(context, label: 'Advances!');
      } else if (next.phase == ArenaPhase.champion) {
        ArcadeFx.celebrate(context, label: 'Champion!');
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArcadeScreenHeader(
              eyebrow: 'Mode 03 · Knockout',
              title: '1v1 Arena',
              accent: t.arena,
            ),
            Expanded(
              child: switch (run.phase) {
                ArenaPhase.loading => Center(
                  child: CircularProgressIndicator(color: t.arena),
                ),
                ArenaPhase.loadFailed => ArenaLoadError(
                  message: run.error!,
                  onRetry: controller.retry,
                ),
                ArenaPhase.champion => ChampionView(
                  run: run,
                  onRestart: controller.restart,
                ),
                _ => MatchupView(run: run, onPick: controller.pick),
              },
            ),
          ],
        ),
      ),
    );
  }
}
