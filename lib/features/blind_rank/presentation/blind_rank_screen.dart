import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/fx/arcade_fx.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../application/blind_rank_controller.dart';
import 'widgets/blind_rank_play_view.dart';
import 'widgets/blind_rank_result_view.dart';
import 'widgets/kind_toggle.dart';

class BlindRankScreen extends ConsumerWidget {
  const BlindRankScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final run = ref.watch(blindRankControllerProvider);
    final controller = ref.read(blindRankControllerProvider.notifier);

    ref.listen(blindRankControllerProvider, (previous, next) {
      if (previous?.phase != BlindRankPhase.done &&
          next.phase == BlindRankPhase.done) {
        ArcadeFx.celebrate(context, label: 'Top 5 locked!');
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArcadeScreenHeader(
              eyebrow: 'Mode 06 · Blind ranking',
              title: 'Blind Rank 5',
              accent: t.blindRank,
            ),
            KindToggle(selected: run.kind, onSelected: controller.selectKind),
            Expanded(
              child: switch (run.phase) {
                BlindRankPhase.loading => Center(
                  child: CircularProgressIndicator(color: t.ink),
                ),
                BlindRankPhase.playing => BlindRankPlayView(
                  round: run.round!,
                  isOffline: run.isOffline,
                  onLock: (slot) {
                    if (!controller.lockIn(slot)) return;
                    HapticFeedback.mediumImpact();
                    final done =
                        ref.read(blindRankControllerProvider).phase ==
                        BlindRankPhase.done;
                    playArcadeSfx(
                      context,
                      done ? ArcadeSound.win : ArcadeSound.tap,
                    );
                  },
                ),
                BlindRankPhase.done => BlindRankResultView(
                  kind: run.kind,
                  ranking: run.round!.ranking,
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
