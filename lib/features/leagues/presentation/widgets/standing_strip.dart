import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/league_models.dart';

/// Rank, weekly XP and zone at a glance.
class StandingStrip extends StatelessWidget {
  const StandingStrip({super.key, required this.standing});

  final LeagueStanding standing;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final (zoneIcon, zoneLabel, zoneFill) = switch (standing.zone) {
      LeagueZone.promotion => (
        Icons.arrow_upward_rounded,
        'Promotion',
        t.blindRank,
      ),
      LeagueZone.safe => (Icons.remove_rounded, 'Safe', t.divider),
      LeagueZone.demotion => (
        Icons.arrow_downward_rounded,
        'Demotion',
        t.redFlag,
      ),
    };

    return ArcadeTile(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: _Stat(
              icon: Icons.leaderboard_rounded,
              fill: t.dailyDrop,
              value: '#${standing.rank}',
              label: 'Rank',
            ),
          ),
          Expanded(
            child: _Stat(
              icon: Icons.bolt_rounded,
              fill: t.malClash,
              value: '${standing.weeklyXp} XP',
              label: 'This week',
            ),
          ),
          Expanded(
            child: _Stat(
              icon: zoneIcon,
              fill: zoneFill,
              value: zoneLabel,
              label: 'Zone',
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.fill,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color fill;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: t.outline,
            ),
            child: Icon(icon, size: 18, color: t.ink),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: text.titleMedium!.tabular),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: text.labelSmall),
          ),
        ],
      ),
    );
  }
}
