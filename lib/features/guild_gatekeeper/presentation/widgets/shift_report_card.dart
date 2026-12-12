import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/ui/mascot_avatar.dart';

class ShiftStats {
  const ShiftStats({
    required this.cleared,
    required this.accuracy,
    required this.score,
    required this.best,
    required this.survived,
  });

  final int cleared;
  final int accuracy;
  final int score;
  final int best;

  /// False when the hearts ran out before the clock.
  final bool survived;

  String get rank {
    if (cleared >= 25 && accuracy >= 85) return 'Guildmaster Gatekeeper';
    if (cleared >= 15 && accuracy >= 75) return 'Sharp-Eyed Inspector';
    if (cleared >= 8) return 'Desk Clerk';
    return 'Rookie Stamper';
  }
}

/// 9:16 "Guild Gatekeeper Shift Report" (drawn inside [ShareCardFrame]).
class ShiftReportCard extends StatelessWidget {
  const ShiftReportCard({super.key, required this.stats});

  final ShiftStats stats;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Padding(
      padding: ShareCardFrame.contentPadding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'GUILD GATEKEEPER',
            style: text.labelLarge!.copyWith(letterSpacing: 3),
          ),
          Text('Shift Report', style: text.headlineLarge),
          const SizedBox(height: 14),
          MascotAvatar(
            size: 72,
            mood: stats.survived ? MascotMood.celebrate : MascotMood.panic,
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: t.aniGrid,
              borderRadius: BorderRadius.circular(14),
              border: t.outline,
              boxShadow: t.hardShadow,
            ),
            child: Column(
              children: [
                Text('${stats.score}', style: text.displayMedium!.tabular),
                Text('POINTS', style: text.labelMedium),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 8,
            children: [
              _Stat(label: 'CLEARED', value: '${stats.cleared}'),
              _Stat(label: 'ACCURACY', value: '${stats.accuracy}%'),
              _Stat(label: 'BEST', value: '${stats.best}'),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            stats.rank,
            textAlign: TextAlign.center,
            style: text.titleLarge,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(12),
          border: t.outline,
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: text.titleLarge!.tabular),
            ),
            Text(label, style: text.labelSmall!.copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
