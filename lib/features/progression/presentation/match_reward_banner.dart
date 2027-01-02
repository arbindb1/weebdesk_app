import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_tile.dart';
import '../domain/player_progression.dart';

/// Compact post-match reward card: XP, coins, streak bonus, level bar and
/// a LEVEL UP / RANK UP highlight.
class MatchRewardBanner extends StatefulWidget {
  const MatchRewardBanner({
    super.key,
    required this.award,
    required this.progression,
  });

  final MatchAward award;
  final PlayerProgression progression;

  @override
  State<MatchRewardBanner> createState() => _MatchRewardBannerState();
}

class _MatchRewardBannerState extends State<MatchRewardBanner> {
  @override
  void initState() {
    super.initState();
    if (widget.award.leveledUp || widget.award.rankedUp) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final a = widget.award;
    final p = widget.progression;
    final up = a.leveledUp || a.rankedUp;

    return ArcadeTile(
      key: const Key('match-reward-banner'),
      filled: up,
      accent: t.dailyDrop,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (up)
            Text(
              [
                if (a.leveledUp) 'LEVEL UP! (Lv. ${a.newLevel})',
                if (a.rankedUp) 'RANK UP! (${a.newRank})',
              ].join('  ·  '),
              key: const Key('match-reward-levelup'),
              textAlign: TextAlign.center,
              style: text.titleLarge,
            ),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              _Pill('+${a.xp} XP', Icons.bolt_rounded, t.dailyDrop),
              _Pill(
                '+${a.coins} Coins',
                Icons.monetization_on_rounded,
                t.arena,
              ),
              if (a.streakBonusXp > 0)
                _Pill(
                  'Streak +${a.streakBonusXp} XP',
                  Icons.local_fire_department_rounded,
                  t.redFlag,
                ),
            ],
          ),
          if (a.reduced)
            Text(
              'Daily full rewards used up for this game. Try another one!',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          Row(
            spacing: 8,
            children: [
              Text('LV ${p.level}', style: text.labelMedium!.tabular),
              Expanded(child: _XpBar(progress: p.progress)),
              Text(
                '${p.currentLevelXp} / ${p.nextLevelXp}',
                style: text.labelSmall!.tabular,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        border: t.outline,
        borderRadius: t.pillRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(icon, size: 16, color: t.ink),
          Text(label, style: context.arcadeText.labelLarge!.tabular),
        ],
      ),
    );
  }
}

class _XpBar extends StatelessWidget {
  const _XpBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return ClipRRect(
      borderRadius: t.pillRadius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          border: t.outline,
          borderRadius: t.pillRadius,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: progress),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            minHeight: 12,
            color: t.redFlag,
            backgroundColor: t.surface,
          ),
        ),
      ),
    );
  }
}
