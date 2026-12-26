import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/guild_card_tier_theme.dart';
import '../../domain/guild_license_snapshot.dart';
import 'license_front.dart';

/// Back: win rate, level progress and the rest of the player's record.
class LicenseBack extends StatelessWidget {
  const LicenseBack({super.key, required this.snapshot, this.theme});

  final GuildLicenseSnapshot snapshot;
  final GuildCardTierTheme? theme;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    final tier = theme ?? GuildCardTierTheme.fromLevel(snapshot.level);
    final left = tier.levelsUntilNextUpgrade(snapshot.level);
    final next = left == null
        ? 'Max prestige'
        : '$left ${left == 1 ? 'level' : 'levels'} to ${tier.nextTierName}';

    return LicenseFace(
      theme: tier,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'GUILD RECORD',
            style: text.titleMedium!.copyWith(letterSpacing: 1),
          ),
          const SizedBox(height: 10),
          _StatBar(label: 'Win rate', value: snapshot.winRatePercent),
          const SizedBox(height: 6),
          _StatBar(
            label: 'Level',
            value: (snapshot.xpProgress * 100).round().clamp(0, 100),
          ),
          const SizedBox(height: 12),
          _Line('ELO rating', '${snapshot.eloRating}'),
          if (snapshot.eloBracketName.isNotEmpty)
            _Line('Bracket', snapshot.eloBracketName),
          if (snapshot.peakElo > 0) _Line('Peak ELO', '${snapshot.peakElo}'),
          _Line('Games played', '${snapshot.gamesPlayed}'),
          _Line('Games won', '${snapshot.gamesWon}'),
          _Line('Current streak', '${snapshot.currentStreak}'),
          _Line('Total XP', '${snapshot.xp}'),
          const Spacer(),
          Text('FINISH', style: text.labelSmall!.copyWith(letterSpacing: 1)),
          Text(tier.finishName, style: text.titleMedium),
          Text(next, style: text.bodySmall),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: text.labelMedium)),
          Text(value, style: text.titleMedium!.tabular),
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
            width: 38,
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
