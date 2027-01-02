import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../../../core/ui/arcade_sheet.dart';

/// Live daily streak badge: white pill, ink outline, hard shadow. Tap for the
/// rules that move it.
class StreakPill extends StatelessWidget {
  const StreakPill({
    super.key,
    required this.streak,
    this.longest = 0,
    this.freezes = 0,
  });

  /// The server's `current_streak`.
  final int streak;
  final int longest;
  final int freezes;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final active = streak > 0;

    return ArcadePressable(
      semanticLabel: '$streak day streak. How streaks work',
      onTap: () => showArcadeSheet<void>(
        context,
        _StreakRules(streak: streak, longest: longest, freezes: freezes),
      ),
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
            const SizedBox(width: 4),
            Icon(Icons.info_outline_rounded, size: 16, color: t.inkMuted),
          ],
        ),
      ),
    );
  }
}

/// Mirrors the server: one recorded play per UTC day keeps the streak alive.
class _StreakRules extends StatelessWidget {
  const _StreakRules({
    required this.streak,
    required this.longest,
    required this.freezes,
  });

  final int streak;
  final int longest;
  final int freezes;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    return Column(
      key: const Key('streak-rules'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text('Your streak: $streak · Best $longest', style: text.titleLarge),
        Text(
          'Finish at least one game below each day to add a day. Days reset at '
          '00:00 UTC. Games finished offline count on the day they are sent.',
          style: text.bodyMedium,
        ),
        Text('❄️ STREAK FREEZES: $freezes / 2', style: text.labelSmall),
        Text(
          'Every 7 days in a row earns a freeze. If you miss a day, one is '
          'used up and your streak survives. Without one it starts again at 1.',
          style: text.bodyMedium,
        ),
        Text('COUNTS', style: text.labelSmall),
        Text(
          'Poster Snipe, 4-Button Blitz, Blind Rank 5, Guild Gatekeeper, '
          'Would You Rather, Keep Bench Cut, Squad Auction, Guess Who, online '
          'Imposter, Pass the Bomb, Forehead Charades and online matches.',
          style: text.bodyMedium,
        ),
        Text('DOES NOT COUNT', style: text.labelSmall),
        Text(
          'Tier List and Imposter on one phone.',
          style: text.bodyMedium,
        ),
      ],
    );
  }
}
