import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../arcade/presentation/arcade_mode_style.dart';
import '../../domain/guild_card_tier_theme.dart';
import '../../domain/guild_profile.dart';
import '../../domain/passport_stats.dart';
import 'license_front.dart';

/// Back: playstyle bars, achievement stamps and the recent highlight.
class LicenseBack extends StatelessWidget {
  const LicenseBack({
    super.key,
    required this.stats,
    required this.profile,
    this.theme,
  });

  final PassportStats stats;
  final GuildProfile profile;
  final GuildCardTierTheme? theme;

  static List<GuildAchievement> achievements(PassportStats stats) => [
    for (final mode in ArcadeMode.core)
      GuildAchievement(
        mode.icon,
        mode.label,
        earned: stats.stampedModes.contains(mode),
      ),
    GuildAchievement(
      Icons.local_fire_department_rounded,
      '7-day streak',
      earned: stats.bestStreak >= 7,
    ),
    GuildAchievement(
      Icons.workspace_premium_rounded,
      '30-day legend',
      earned: stats.bestStreak >= 30,
    ),
    GuildAchievement(
      Icons.auto_awesome_rounded,
      'Twin revealed',
      earned: stats.revealed,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;

    return LicenseFace(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'PLAYSTYLE',
            style: text.titleMedium!.copyWith(letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          for (final (label, value) in profile.statBars)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _StatBar(label: label, value: value),
            ),
          const SizedBox(height: 6),
          Text(
            'STAMPS & BADGES',
            style: text.titleMedium!.copyWith(letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          Expanded(child: _StampGrid(items: achievements(stats))),
          const SizedBox(height: 8),
          Text(
            'RECENT HIGHLIGHT',
            style: text.labelSmall!.copyWith(letterSpacing: 1),
          ),
          Text(
            profile.highlight,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Semantics(
      label: '$label $value out of 100',
      excludeSemantics: true,
      child: Row(
        children: [
          SizedBox(
            width: 84,
            child: Text(label, maxLines: 1, style: text.labelMedium),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: t.pillRadius,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: t.outline,
                  borderRadius: t.pillRadius,
                ),
                child: LinearProgressIndicator(
                  value: value / 100,
                  minHeight: 12,
                  color: t.aniGrid,
                  backgroundColor: t.surface,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '$value',
              textAlign: TextAlign.end,
              style: text.labelMedium!.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _StampGrid extends StatelessWidget {
  const _StampGrid({required this.items});

  final List<GuildAchievement> items;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          Semantics(
            label: '${item.label}, ${item.earned ? 'earned' : 'locked'}',
            excludeSemantics: true,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: item.earned ? t.dailyDrop : t.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: item.earned ? t.ink : t.divider,
                  width: t.borderWidth,
                ),
              ),
              child: Icon(
                item.earned ? item.icon : Icons.lock_outline_rounded,
                size: 18,
                color: item.earned ? t.ink : t.inkMuted,
              ),
            ),
          ),
      ],
    );
  }
}
