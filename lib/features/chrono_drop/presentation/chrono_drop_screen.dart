import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/fx/arcade_fx.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../application/chrono_drop_controller.dart';
import '../application/chrono_drop_state.dart';
import 'widgets/chrono_game_over_view.dart';
import 'widgets/chrono_play_view.dart';

class ChronoDropScreen extends ConsumerWidget {
  const ChronoDropScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final run = ref.watch(chronoDropControllerProvider);
    final controller = ref.read(chronoDropControllerProvider.notifier);

    ref.listen(chronoDropControllerProvider, (previous, next) {
      if (previous?.phase != ChronoPhase.guessing ||
          next.phase != ChronoPhase.revealed) {
        return;
      }
      if (next.correct!) {
        ArcadeFx.hit(context, label: 'Nailed it!');
      } else {
        ArcadeFx.miss(context, label: 'Nope!');
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArcadeScreenHeader(
              eyebrow: 'Mode 07 · Timeline',
              title: 'ChronoDrop',
              accent: t.chronoDrop,
            ),
            Expanded(
              child: switch (run.phase) {
                ChronoPhase.over => ChronoGameOverView(
                  run: run,
                  onReplay: controller.replay,
                ),
                _ when run.timeline == null => Center(
                  child: CircularProgressIndicator(color: t.ink),
                ),
                _ => ChronoPlayView(
                  run: run,
                  onSide: controller.guessSide,
                  onGap: controller.guessGap,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
