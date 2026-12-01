import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../application/blitz_controller.dart';
import '../application/blitz_state.dart';
import 'widgets/blitz_game_over.dart';
import 'widgets/blitz_play_view.dart';

/// Route `/arcade/blitz`. Zero typing: every answer is a tap.
class AnimeBlitzScreen extends ConsumerWidget {
  const AnimeBlitzScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final phase = ref.watch(blitzControllerProvider.select((s) => s.phase));

    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 4, t.gutter, t.gutter),
          child: switch (phase) {
            BlitzPhase.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            BlitzPhase.over => const BlitzGameOver(),
            BlitzPhase.playing || BlitzPhase.reveal => const BlitzPlayView(),
          },
        ),
      ),
    );
  }
}
