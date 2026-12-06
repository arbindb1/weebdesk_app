import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../domain/passport_stats.dart';
import 'grade_badge.dart';
import 'perk_bars.dart';
import 'twin_photo.dart';

/// Unlocked on-screen license: twin photo, name, grade, roast, perk bars.
class GuildLicenseCard extends StatelessWidget {
  const GuildLicenseCard({super.key, required this.stats});

  final PassportStats stats;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final twin = stats.twin;

    return ArcadeTile(
      key: const Key('guild-license-card'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'ANIME GUILD LICENSE',
                    style: text.titleLarge!.copyWith(letterSpacing: 1),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const MascotAvatar(mood: MascotMood.celebrate, size: 40),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TwinPhoto(twin: twin, width: 96, height: 128),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOU PLAY LIKE:',
                      style: text.labelSmall!.copyWith(letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      twin.name.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleLarge,
                    ),
                    Text(
                      twin.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    GradeBadge(grade: stats.grade),
                    const SizedBox(height: 6),
                    Text(
                      '${stats.displayName}  #${stats.guestCode}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall!.tabular,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(twin.roast, style: text.bodySmall!.copyWith(color: t.ink)),
          const SizedBox(height: 12),
          PerkBars(perks: stats.perks),
        ],
      ),
    );
  }
}
