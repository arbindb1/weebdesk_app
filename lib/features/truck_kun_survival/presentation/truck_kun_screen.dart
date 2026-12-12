import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../application/survival_controller.dart';
import '../data/survival_pool.dart';
import '../domain/survival_run.dart';
import 'widgets/boss_banner.dart';
import 'widgets/clash_panel.dart';
import 'widgets/decision_panel.dart';
import 'widgets/draft_card_tile.dart';
import 'widgets/loadout_tray.dart';
import 'widgets/survival_end_view.dart';

/// Truck-kun Survival: draft gear, clash the floor boss, push your luck.
class TruckKunScreen extends ConsumerWidget {
  const TruckKunScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final run = ref.watch(survivalControllerProvider);
    final ctrl = ref.read(survivalControllerProvider.notifier);
    final gutter = t.gutter;
    final over = run.phase == RunPhase.over;

    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ArcadeScreenHeader(
              title: 'Truck-kun Survival',
              eyebrow: over
                  ? 'RUN OVER'
                  : 'FLOOR ${run.floor}/${SurvivalPool.floors}',
              accent: t.arena,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!over) ...[
                      BossBanner(boss: run.boss, risking: run.risking),
                      const SizedBox(height: 12),
                      LoadoutTray(loadout: run.loadout, power: run.power),
                      const SizedBox(height: 16),
                    ],
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: KeyedSubtree(
                        key: ValueKey('${run.phase}-${run.floor}-${run.pot}'),
                        child: switch (run.phase) {
                          RunPhase.draft => _DraftStage(run: run, ctrl: ctrl),
                          RunPhase.clash => ClashPanel(
                            clash: run.clash!,
                            isFinalFloor: run.floor == SurvivalPool.floors,
                            onContinue: ctrl.continueAfterClash,
                          ),
                          RunPhase.decision => DecisionPanel(
                            pot: run.pot,
                            nextFloor: run.floor + 1,
                            odds: run.nextFloorOdds,
                            onCashOut: ctrl.cashOut,
                            onRisk: ctrl.risk,
                          ),
                          RunPhase.over => SurvivalEndView(
                            run: run,
                            accent: t.arena,
                            onRunItBack: ctrl.restart,
                          ),
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DraftStage extends StatelessWidget {
  const _DraftStage({required this.run, required this.ctrl});

  final SurvivalState run;
  final SurvivalController ctrl;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'DRAFT ONE CARD',
          textAlign: TextAlign.center,
          style: text.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          'Beat ${run.boss.threat} threat: loadout + roll (0-20).',
          textAlign: TextAlign.center,
          style: text.bodySmall,
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < run.offer.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: DraftCardTile(
                  key: ValueKey('${run.floor}-${run.offer[i].id}'),
                  card: run.offer[i],
                  index: i,
                  onPick: () => ctrl.pick(run.offer[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
