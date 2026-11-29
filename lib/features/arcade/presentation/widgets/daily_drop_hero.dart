import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_chip_label.dart';
import '../../../../core/ui/arcade_tile.dart';
import 'mode_status_tag.dart';
import 'round_icon_badge.dart';

/// Big yellow "today's challenge" card for Daily Drop.
class DailyDropHero extends StatelessWidget {
  const DailyDropHero({
    super.key,
    required this.status,
    required this.stamped,
    required this.onTap,
  });

  final String status;
  final bool stamped;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return ArcadeTile(
      key: const Key('daily-drop-hero'),
      accent: t.dailyDrop,
      filled: true,
      semanticLabel: 'Daily Drop. $status',
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ArcadeChipLabel('Daily Drop'),
          const SizedBox(height: 16),
          Text(
            'NAME THAT OPENING',
            style: text.displaySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Guess the anime from a 1s, 2s, then 4s clip.',
                      style: text.bodyLarge,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    ModeStatusTag(label: status, stamped: stamped),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const RoundIconBadge(icon: Icons.arrow_forward_rounded, size: 56),
            ],
          ),
        ],
      ),
    );
  }
}
