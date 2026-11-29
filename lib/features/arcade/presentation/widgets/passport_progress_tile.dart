import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';

/// `X/4 PASSPORT` progress with a segmented bar. Taps through to Passport.
class PassportProgressTile extends StatelessWidget {
  const PassportProgressTile({
    super.key,
    required this.progress,
    required this.total,
    required this.unlocked,
    required this.onTap,
  });

  final int progress;
  final int total;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final accent = t.dailyDrop;

    return ArcadeTile(
      key: const Key('passport-progress-tile'),
      accent: accent,
      semanticLabel: '$progress of $total passport stamps. Open passport',
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$progress/$total PASSPORT',
                  style: text.headlineMedium!.tabular,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                unlocked ? Icons.verified_rounded : Icons.arrow_forward_rounded,
                color: t.ink,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            unlocked
                ? 'Unlocked. Share your card.'
                : 'Clear modes to stamp your Otaku Passport.',
            style: text.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < progress ? accent : t.divider,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: t.ink),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
