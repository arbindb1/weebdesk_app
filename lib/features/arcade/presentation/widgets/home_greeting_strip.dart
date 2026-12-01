import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../../../core/ui/mascot_avatar.dart';
import 'sfx_mute_button.dart';
import 'streak_pill.dart';

/// Mascot greeting with the streak badge, passport pill and mute toggle. Wraps
/// onto a second line when the screen or text scale leaves no room.
class HomeGreetingStrip extends StatelessWidget {
  const HomeGreetingStrip({
    super.key,
    required this.streak,
    required this.progress,
    required this.total,
    required this.unlocked,
    required this.onPassportTap,
  });

  final int streak;
  final int progress;
  final int total;
  final bool unlocked;
  final VoidCallback onPassportTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MascotAvatar(mood: MascotMood.idle),
            const SizedBox(width: 8),
            Text('Yo! 👋', style: context.arcadeText.headlineMedium),
          ],
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            StreakPill(streak: streak),
            _PassportPill(
              label: '$progress/$total Passport',
              unlocked: unlocked,
              onTap: onPassportTap,
            ),
            const SfxMuteButton(),
          ],
        ),
      ],
    );
  }
}

class _PassportPill extends StatelessWidget {
  const _PassportPill({
    required this.label,
    required this.unlocked,
    required this.onTap,
  });

  final String label;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return ArcadePressable(
      semanticLabel: unlocked ? '$label, unlocked' : label,
      onTap: onTap,
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: unlocked ? t.blindRank : t.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: t.ink, width: 2),
          ),
          child: Text(
            '${unlocked ? '🏆' : '🎫'} $label',
            style: context.arcadeText.labelMedium!.tabular,
          ),
        ),
      ),
    );
  }
}
