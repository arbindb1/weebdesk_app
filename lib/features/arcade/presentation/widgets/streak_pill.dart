import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Live daily streak badge.
class StreakPill extends StatelessWidget {
  const StreakPill({super.key, required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final active = streak > 0;
    final color = active ? t.dailyDrop : t.paperMuted;

    return Semantics(
      label: '$streak day streak',
      excludeSemantics: true,
      child: Container(
        key: const Key('streak-pill'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? t.dailyDrop.withValues(alpha: 0.12) : t.inkRaised,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color, width: t.borderWidth),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_fire_department_rounded, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              '$streak DAY${streak == 1 ? '' : 'S'}',
              style: context.arcadeText.labelMedium!.copyWith(color: color).tabular,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
