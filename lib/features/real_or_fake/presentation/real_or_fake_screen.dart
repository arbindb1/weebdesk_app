import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/real_or_fake_controller.dart';
import 'widgets/game_over_view.dart';
import 'widgets/play_view.dart';
import 'widgets/streak_bar.dart';

class RealOrFakeScreen extends ConsumerWidget {
  const RealOrFakeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final run = ref.watch(realOrFakeControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // A miss ends the streak; the final score stays in the result.
            StreakBar(
              streak: run.over && !run.cleared ? 0 : run.streak,
              best: run.best,
            ),
            Expanded(
              child: run.over ? GameOverView(run: run) : PlayView(run: run),
            ),
          ],
        ),
      ),
    );
  }
}
