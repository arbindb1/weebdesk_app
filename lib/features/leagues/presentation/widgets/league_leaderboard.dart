import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/league_models.dart';
import 'league_row.dart';

/// Below this many members the list invites more rivals.
const int _smallCohort = 6;

/// The cohort in standing order, with the zone cut lines drawn inline.
class LeagueLeaderboard extends StatelessWidget {
  const LeagueLeaderboard({super.key, required this.snapshot});

  final LeagueSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final zones = snapshot.zones;
    final promotion = snapshot.tier.level < 6
        ? zones.promotionCutoffRank
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in snapshot.leaderboard) ...[
          if (entry.rank == zones.demotionStartRank)
            _ZoneDivider(
              icon: Icons.arrow_downward_rounded,
              label: 'DEMOTION ZONE',
              color: t.redFlag,
            ),
          LeagueRow(key: ValueKey(entry.rank), entry: entry),
          if (entry.rank == promotion)
            _ZoneDivider(
              icon: Icons.arrow_upward_rounded,
              label: 'PROMOTION ZONE',
              color: t.blindRank,
            ),
        ],
        if (snapshot.leaderboard.length < _smallCohort) const _OpenSeats(),
      ],
    );
  }
}

class _ZoneDivider extends StatelessWidget {
  const _ZoneDivider({
    required this.icon,
    required this.label,
    required this.color,
  });

  // An icon, not a triangle character: the body font has no glyph for it.
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(height: 3, color: color),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: t.pillRadius,
                  border: t.outline,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 14, color: t.ink),
                    const SizedBox(width: 4),
                    Text(label, style: context.arcadeText.labelMedium),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OpenSeats extends StatelessWidget {
  const _OpenSeats();

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      margin: EdgeInsets.only(right: t.offset),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: t.borderRadius,
        border: Border.all(color: t.divider, width: t.borderWidth),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_add_alt_1_rounded, color: t.inkMuted),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Seats open. Rivals are on the way!',
              style: context.arcadeText.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
