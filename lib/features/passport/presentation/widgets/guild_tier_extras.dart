import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/guild_card_tier_theme.dart';
import '../../domain/guild_profile.dart';

/// Compact "N levels to X-Rank" cue shown under the license.
class TierUpgradeCue extends StatelessWidget {
  const TierUpgradeCue({super.key, required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final theme = GuildCardTierTheme.fromLevel(level);
    final left = theme.levelsUntilNextUpgrade(level);
    final label = left == null
        ? 'Max Prestige Unlocked • ${theme.finishName}'
        : '$left ${left == 1 ? 'level' : 'levels'} to ${theme.nextTierName} '
              '• Unlocks ${theme.nextFinishName} finish';
    return Container(
      key: const Key('guild-upgrade-cue'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(10),
        border: t.outline,
      ),
      child: Row(
        children: [
          Icon(
            left == null ? Icons.workspace_premium_rounded : Icons.upgrade,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.arcadeText.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Debug-only chip bar to preview every finish. Callers gate on kDebugMode.
class TierDebugBar extends StatelessWidget {
  const TierDebugBar({super.key, required this.selected, required this.onPick});

  final GuildRank selected;
  final ValueChanged<GuildRank?> onPick;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const Key('guild-tier-debug-bar'),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final r in GuildRank.values)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(r == GuildRank.monarch ? 'Monarch' : r.letter),
                selected: r == selected,
                onSelected: (_) => onPick(r),
              ),
            ),
        ],
      ),
    );
  }
}
