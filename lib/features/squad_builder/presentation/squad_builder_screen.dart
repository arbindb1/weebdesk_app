import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../application/squad_builder_controller.dart';
import '../domain/squad_scenario.dart';
import 'widgets/squad_price_row.dart';
import 'widgets/squad_result_view.dart';
import 'widgets/squad_tap_target.dart';
import 'widgets/squad_top_bar.dart';

class SquadBuilderScreen extends ConsumerWidget {
  const SquadBuilderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(squadBuilderProvider.select((s) => s.isLocked), (_, locked) {
      if (locked) HapticFeedback.mediumImpact();
    });
    final locked = ref.watch(squadBuilderProvider.select((s) => s.isLocked));

    return Scaffold(
      body: SafeArea(
        child: locked ? const SquadResultView() : const _PickView(),
      ),
    );
  }
}

class _PickView extends ConsumerWidget {
  const _PickView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final state = ref.watch(squadBuilderProvider);
    final controller = ref.read(squadBuilderProvider.notifier);

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SquadTopBar(title: state.scenario.title, spent: state.spent),
          const SizedBox(height: 8),
          // Scrolls only when the five rows do not fit.
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final price in SquadScenario.prices)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: SquadPriceRow(
                        price: price,
                        state: state,
                        onToggle: controller.toggle,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SquadTapTarget(
            label: 'Lock Squad',
            fill: t.arena,
            onTap: state.picks.isEmpty ? null : controller.lock,
            child: Text(
              'LOCK SQUAD (${state.picks.length}/$kSquadSize)',
              style: context.arcadeText.labelLarge!.tabular,
            ),
          ),
        ],
      ),
    );
  }
}
