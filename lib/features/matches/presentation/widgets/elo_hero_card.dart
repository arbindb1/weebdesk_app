import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/match_models.dart';
import '../match_style.dart';

/// Bracket emblem, Elo, peak, progress to the next bracket and 3 stat pills.
class EloHeroCard extends StatelessWidget {
  const EloHeroCard({super.key, required this.summary});

  final MatchStatsSummary summary;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final bracket = summary.eloBracket;
    final next = bracket.nextElo;

    return ArcadeTile(
      key: const Key('elo-hero'),
      filled: true,
      accent: t.dailyDrop,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Emblem(bracket: bracket),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bracket.name,
                      style: text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${summary.eloRating}',
                      style: text.displaySmall!.tabular,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('PEAK', style: text.labelSmall),
                  Text(
                    '${summary.peakElo}',
                    key: const Key('elo-peak'),
                    style: text.titleMedium!.tabular,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: t.pillRadius,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: t.outline,
                borderRadius: t.pillRadius,
              ),
              child: LinearProgressIndicator(
                value: bracket.progressFor(summary.eloRating),
                minHeight: 10,
                color: t.ink,
                backgroundColor: t.surface,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            next == null
                ? 'Max rank reached'
                : '${next - summary.eloRating} Elo to next bracket ($next)',
            style: text.labelSmall,
          ),
          const SizedBox(height: 10),
          Row(
            spacing: 8,
            children: [
              _Pill(
                icon: Icons.sports_esports_rounded,
                value: '${summary.totalMatches}',
                label: 'Matches',
              ),
              _Pill(
                icon: Icons.percent_rounded,
                value: percent(summary.overallWinRate),
                label: 'Win rate',
              ),
              _Pill(
                icon: Icons.military_tech_rounded,
                value: '${summary.rankedWins}/${summary.rankedLosses}',
                label: 'Ranked W/L',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Emblem extends StatelessWidget {
  const _Emblem({required this.bracket});

  final EloBracket bracket;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: t.surface,
        shape: BoxShape.circle,
        border: t.outline,
      ),
      child: Icon(
        bracket.isMax ? Icons.workspace_premium_rounded : Icons.shield_rounded,
        color: t.ink,
        size: 28,
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Expanded(
      child: Semantics(
        label: '$label $value',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: t.borderRadius,
            border: t.outline,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: t.ink),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, style: text.titleMedium!.tabular),
              ),
              Text(label, style: text.labelSmall, maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }
}
