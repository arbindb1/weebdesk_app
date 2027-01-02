import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/audio/arcade_sfx_service.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../../../core/ui/mascot_avatar.dart';
import 'sfx_mute_button.dart';
import 'streak_pill.dart';

/// Mascot with the streak badge, passport pill and mute toggle. Wraps
/// onto a second line when the screen or text scale leaves no room.
class HomeGreetingStrip extends StatelessWidget {
  const HomeGreetingStrip({
    super.key,
    required this.streak,
    this.longestStreak = 0,
    this.streakFreezes = 0,
    required this.progress,
    required this.total,
    required this.unlocked,
    required this.onPassportTap,
  });

  final int streak;
  final int longestStreak;
  final int streakFreezes;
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
        const _TappableMascot(),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            StreakPill(
              streak: streak,
              longest: longestStreak,
              freezes: streakFreezes,
            ),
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

/// Koma: tap for a short celebrate bounce, then back to idle.
class _TappableMascot extends StatefulWidget {
  const _TappableMascot();

  @override
  State<_TappableMascot> createState() => _TappableMascotState();
}

class _TappableMascotState extends State<_TappableMascot> {
  static const _bounce = Duration(milliseconds: 700);
  Timer? _timer;
  bool _celebrating = false;

  void _onTap() {
    playArcadeSfx(context, ArcadeSound.tap);
    HapticFeedback.lightImpact();
    _timer?.cancel();
    setState(() => _celebrating = true);
    _timer = Timer(_bounce, () {
      if (mounted) setState(() => _celebrating = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Koma the mascot',
      excludeSemantics: true,
      onTap: _onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: MascotAvatar(
          mood: _celebrating ? MascotMood.celebrate : MascotMood.idle,
        ),
      ),
    );
  }
}
