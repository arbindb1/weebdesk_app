import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../application/blitz_controller.dart';
import 'blitz_timer_bar.dart';

/// Back, streak, progress count, then the draining timer.
class BlitzTopBar extends ConsumerWidget {
  const BlitzTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final s = ref.watch(
      blitzControllerProvider.select(
        (s) => (streak: s.streak, index: s.index, total: s.questions.length),
      ),
    );
    final text = context.arcadeText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Back',
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/arcade'),
              icon: Icon(Icons.arrow_back_rounded, color: t.ink),
            ),
            Icon(Icons.local_fire_department_rounded, color: t.arena),
            const SizedBox(width: 4),
            Text('${s.streak}', style: text.titleLarge!.tabular),
            const Spacer(),
            Text('${s.index + 1}/${s.total}', style: text.labelLarge!.tabular),
            const SizedBox(width: 8),
          ],
        ),
        const SizedBox(height: 6),
        const BlitzTimerBar(),
      ],
    );
  }
}
