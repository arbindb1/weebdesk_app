import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/passport_stats.dart';
import 'passport_stamp_row.dart';
import 'passport_stat_block.dart';

/// Combined Otaku Passport. Pure: renders [stats] only. Designed for the
/// 360x640 [ShareCardFrame]; wrap in one for preview or export.
class PassportCard extends StatelessWidget {
  const PassportCard({super.key, required this.stats});

  final PassportStats stats;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Padding(
      key: const Key('passport-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardMasthead(stats: stats),
          const Spacer(),
          Text(
            stats.displayName.toUpperCase(),
            style: text.displayLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
          const SizedBox(height: 4),
          Text(
            '#${stats.guestCode}  ·  ${stats.rankTitle.toUpperCase()}',
            style: text.labelMedium!.copyWith(color: t.dailyDrop, letterSpacing: 1.2).tabular,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 20),
          _StatGrid(stats: stats),
          const SizedBox(height: 20),
          PassportStampRow(earned: stats.stamps),
        ],
      ),
    );
  }
}

class _CardMasthead extends StatelessWidget {
  const _CardMasthead({required this.stats});

  final PassportStats stats;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final status = stats.unlocked
        ? 'UNLOCKED'
        : '${stats.stampCount}/${stats.stampTotal} STAMPS';

    return Row(
      children: [
        Expanded(
          child: Text(
            'OTAKU PASSPORT',
            style: text.titleLarge!.copyWith(letterSpacing: 1),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: stats.unlocked ? t.dailyDrop : t.ink,
            borderRadius: t.borderRadius,
            border: Border.all(color: t.dailyDrop, width: t.borderWidth),
          ),
          child: Text(
            status,
            style: text.labelMedium!
                .copyWith(color: stats.unlocked ? t.ink : t.dailyDrop)
                .tabular,
          ),
        ),
      ],
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats});

  final PassportStats stats;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    Widget cell(String label, String value, Color accent) => Expanded(
      child: PassportStatBlock(label: label, value: value, accent: accent),
    );

    return Column(
      children: [
        Row(
          children: [
            cell('Streak', '${stats.currentStreak} / best ${stats.bestStreak}', t.dailyDrop),
            const SizedBox(width: 12),
            cell('MAL Clash best', '${stats.malClashHighScore}', t.malClash),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            cell('Arena champ', stats.arenaChampion ?? '—', t.arena),
            const SizedBox(width: 12),
            cell('Red flag', stats.redFlagArchetype ?? '—', t.redFlag),
          ],
        ),
      ],
    );
  }
}
