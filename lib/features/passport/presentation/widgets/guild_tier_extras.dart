import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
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

/// Card finishes. Tiers above [level] are locked: shown with their gate, and
/// they cannot be equipped.
class TierPicker extends StatelessWidget {
  const TierPicker({
    super.key,
    required this.level,
    required this.equipped,
    required this.onEquip,
  });

  final int level;
  final GuildRank equipped;
  final ValueChanged<GuildRank> onEquip;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('guild-tier-picker'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Text('CARD FINISH', style: context.arcadeText.labelSmall),
        for (final rank in GuildRank.values)
          _TierRow(
            key: Key('guild-tier-${rank.name}'),
            theme: GuildCardTierTheme.forRank(rank),
            unlocked: level >= GuildCardTierTheme.levelFor(rank),
            selected: rank == equipped,
            onTap: () => onEquip(rank),
          ),
      ],
    );
  }
}

class _TierRow extends StatelessWidget {
  const _TierRow({
    super.key,
    required this.theme,
    required this.unlocked,
    required this.selected,
    required this.onTap,
  });

  final GuildCardTierTheme theme;
  final bool unlocked;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final state = !unlocked
        ? 'Unlocks at Lv. ${theme.minLevel}'
        : selected
        ? 'Equipped'
        : 'Equip';

    return ArcadePressable(
      semanticLabel: '${theme.rank.label}, ${theme.finishName}, $state',
      onTap: unlocked && !selected ? onTap : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? t.dailyDrop : t.surface,
          borderRadius: t.borderRadius,
          border: t.outline,
        ),
        child: Row(
          spacing: 8,
          children: [
            Icon(
              !unlocked
                  ? Icons.lock_rounded
                  : selected
                  ? Icons.check_circle_rounded
                  : Icons.style_rounded,
              size: 18,
              color: unlocked ? t.ink : t.inkMuted,
            ),
            Expanded(
              flex: 3,
              child: Text(
                '${theme.rank.label} · ${theme.finishName}',
                style: text.labelLarge!.copyWith(
                  color: unlocked ? t.ink : t.inkMuted,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Flexible(
              flex: 2,
              child: Text(
                state,
                style: text.labelMedium,
                textAlign: TextAlign.end,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
