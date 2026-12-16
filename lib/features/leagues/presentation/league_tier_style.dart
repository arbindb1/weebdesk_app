import 'package:flutter/material.dart';

import '../../../app/theme/arcade_theme.dart';

/// Short division names, indexed by `level - 1`.
const List<String> leagueTierNames = [
  'Bronze',
  'Silver',
  'Gold',
  'Platinum',
  'Diamond',
  'Monarch',
];

String leagueTierName(int level) => leagueTierNames[level.clamp(1, 6) - 1];

/// Shield emblem in the division's color. [locked] greys it and adds a lock.
class LeagueEmblem extends StatelessWidget {
  const LeagueEmblem({
    super.key,
    required this.level,
    this.size = 36,
    this.locked = false,
  });

  final int level;
  final double size;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      label: '${leagueTierName(level)} division${locked ? ', locked' : ''}',
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.shield_rounded,
              size: size,
              color: locked ? t.divider : t.leagueTier(level),
            ),
            Icon(
              Icons.shield_outlined,
              size: size,
              color: locked ? t.inkMuted : t.ink,
            ),
            Icon(
              locked
                  ? Icons.lock_rounded
                  : (level == 6
                        ? Icons.workspace_premium_rounded
                        : Icons.star_rounded),
              size: size * 0.38,
              color: locked ? t.inkMuted : t.ink,
            ),
          ],
        ),
      ),
    );
  }
}
