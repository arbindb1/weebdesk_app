import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../application/blitz_controller.dart';

/// Drains over 10s. Rebuilds alone on each 100ms tick.
class BlitzTimerBar extends ConsumerWidget {
  const BlitzTimerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final fraction = ref.watch(
      blitzControllerProvider.select((s) => s.timeFraction),
    );
    // Green until ~6s, amber by 3s, coral at the buzzer.
    final Color color;
    if (fraction > 0.6) {
      color = t.hintExact;
    } else if (fraction > 0.3) {
      color = Color.lerp(t.connections, t.hintExact, (fraction - 0.3) / 0.3)!;
    } else {
      color = Color.lerp(t.redFlag, t.connections, fraction / 0.3)!;
    }

    return Semantics(
      label: 'Time left',
      value: '${(fraction * 10).ceil()} seconds',
      child: Container(
        height: 16,
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: t.ink, width: t.borderWidth - 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedFractionallySizedBox(
              duration: BlitzController.tick,
              widthFactor: fraction,
              heightFactor: 1,
              child: ColoredBox(color: color),
            ),
          ),
        ),
      ),
    );
  }
}
