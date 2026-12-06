import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/passport_stats.dart';
import 'core_stamp_strip.dart';
import 'grade_badge.dart';
import 'perk_bars.dart';
import 'twin_photo.dart';

/// 9:16 export: "My Anime Guild License". Fills the 360x640 [ShareCardFrame]
/// and keeps content inside the story-band padding.
class GuildShareCard extends StatelessWidget {
  const GuildShareCard({super.key, required this.stats});

  final PassportStats stats;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    final twin = stats.twin;

    return Padding(
      key: const Key('guild-share-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'MY ANIME GUILD LICENSE',
            textAlign: TextAlign.center,
            maxLines: 1,
            style: text.titleLarge!.copyWith(letterSpacing: 1),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: LayoutBuilder(
                  builder: (_, c) => TwinPhoto(
                    twin: twin,
                    width: c.maxWidth,
                    height: c.maxHeight,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'YOU PLAY LIKE: ${twin.name.toUpperCase()}',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.titleLarge,
          ),
          const SizedBox(height: 6),
          Center(child: GradeBadge(grade: stats.grade)),
          const SizedBox(height: 10),
          PerkBars(perks: stats.perks, dense: true),
          const SizedBox(height: 10),
          CoreStampStrip(stamped: stats.stampedModes, interactive: false),
          const SizedBox(height: 4),
          Text(
            '${stats.stampCount}/${stats.stampTotal} STAMPS',
            textAlign: TextAlign.center,
            style: text.labelMedium!.tabular,
          ),
        ],
      ),
    );
  }
}
