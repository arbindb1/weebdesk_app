import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/mascot_avatar.dart';

/// Hearts, mascot, score and combo pills, plus the 60s countdown bar.
class GatekeeperHud extends StatelessWidget {
  const GatekeeperHud({
    super.key,
    required this.timeLeft,
    required this.lives,
    required this.score,
    required this.multiplier,
    required this.panic,
  });

  /// 1.0 -> 0.0 across the shift.
  final Animation<double> timeLeft;
  final int lives;
  final int score;
  final int multiplier;
  final bool panic;

  static const int totalSeconds = 60;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _Hearts(lives: lives),
            const Spacer(),
            MascotAvatar(
              size: 36,
              mood: panic ? MascotMood.panic : MascotMood.idle,
            ),
            const Spacer(),
            _ScorePill(score: score, multiplier: multiplier),
          ],
        ),
        const SizedBox(height: 8),
        _TimerBar(timeLeft: timeLeft),
      ],
    );
  }
}

class _Hearts extends StatelessWidget {
  const _Hearts({required this.lives});

  final int lives;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      label: '$lives lives left',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(right: 2),
              child: Icon(
                i < lives ? Icons.favorite : Icons.favorite_border,
                size: 24,
                color: i < lives ? t.slashRed : t.inkMuted,
              ),
            ),
        ],
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.score, required this.multiplier});

  final int score;
  final int multiplier;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (multiplier > 1)
          Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: t.dailyDrop,
              borderRadius: t.pillRadius,
              border: t.outline,
            ),
            child: Text(
              'x$multiplier',
              style: text.labelMedium!.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: t.pillRadius,
            border: t.outline,
          ),
          child: Text('$score', style: text.titleLarge!.tabular),
        ),
      ],
    );
  }
}

class _TimerBar extends StatelessWidget {
  const _TimerBar({required this.timeLeft});

  final Animation<double> timeLeft;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return AnimatedBuilder(
      animation: timeLeft,
      builder: (context, _) {
        final v = timeLeft.value.clamp(0.0, 1.0);
        final seconds = (v * GatekeeperHud.totalSeconds).ceil();
        final urgent = seconds <= 10;
        return Row(
          children: [
            Expanded(
              child: Container(
                height: 14,
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: t.pillRadius,
                  border: t.outline,
                ),
                child: ClipRRect(
                  borderRadius: t.pillRadius,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: v,
                      heightFactor: 1,
                      child: ColoredBox(color: urgent ? t.redFlag : t.aniGrid),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 44,
              child: Text(
                '${seconds}s',
                textAlign: TextAlign.right,
                style: context.arcadeText.labelLarge!.tabular,
              ),
            ),
          ],
        );
      },
    );
  }
}
