import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Live daily streak badge: white pill, ink outline, hard shadow.
class StreakPill extends StatelessWidget {
  const StreakPill({super.key, required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final active = streak > 0;

    return Semantics(
      label: '$streak day streak',
      excludeSemantics: true,
      child: Container(
        key: const Key('streak-pill'),
        margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(999),
          border: t.outline,
          boxShadow: t.hardShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_fire_department_rounded,
              size: 22,
              color: active ? t.arena : t.inkMuted,
            ),
            const SizedBox(width: 4),
            Text(
              '$streak DAY${streak == 1 ? '' : 'S'}',
              style: context.arcadeText.labelLarge!.tabular,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
