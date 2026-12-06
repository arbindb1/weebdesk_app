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
            const SizedBox(width: 8),
            _StreakBadge(streak: s.streak),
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

/// `x2`, `x3`, then `ON FIRE` from a 5 streak. Hidden below 2.
class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final label = streak >= 5
        ? 'ON FIRE'
        : streak >= 3
        ? 'x3'
        : streak >= 2
        ? 'x2'
        : null;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, anim) =>
          ScaleTransition(scale: anim, child: child),
      child: label == null
          ? const SizedBox(key: ValueKey('none'))
          : Container(
              key: ValueKey(label),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: streak >= 5 ? t.arena : t.dailyDrop,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: t.ink, width: t.borderWidth - 1),
              ),
              child: Text(
                label,
                style: context.arcadeText.labelLarge!.copyWith(
                  letterSpacing: 0.5,
                ),
              ),
            ),
    );
  }
}
