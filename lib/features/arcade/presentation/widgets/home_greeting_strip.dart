import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../../mascot/domain/mascot_models.dart';
import '../../../mascot/presentation/widgets/mascot_avatar.dart' as dressed;
import '../../../mascot/presentation/widgets/animated_mascot.dart';
import '../../../mascot/presentation/widgets/mascot_reactions.dart';
import 'sfx_mute_button.dart';
import 'streak_pill.dart';

/// Mascot with the streak badge, passport pill and mute toggle. Wraps
/// onto a second line when the screen or text scale leaves no room.
class HomeGreetingStrip extends StatelessWidget {
  const HomeGreetingStrip({
    super.key,
    required this.loadout,
    required this.streak,
    this.longestStreak = 0,
    this.streakFreezes = 0,
    required this.progress,
    required this.total,
    required this.unlocked,
    required this.onPassportTap,
  });

  final MascotLoadout loadout;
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
        _TappableMascot(loadout: loadout),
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

/// Koma in the player's own outfit: tap for a hop and a face, then back to
/// idle.
class _TappableMascot extends StatefulWidget {
  const _TappableMascot({required this.loadout});

  final MascotLoadout loadout;

  @override
  State<_TappableMascot> createState() => _TappableMascotState();
}

class _TappableMascotState extends State<_TappableMascot> with MascotReactions {
  static const double _size = 56;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Koma the mascot',
      excludeSemantics: true,
      onTap: react,
      child: GestureDetector(
        key: const Key('home-mascot'),
        behavior: HitTestBehavior.opaque,
        onTap: react,
        child: MascotAvatar(
          mood: isReacting && widget.loadout[MascotSlot.move] == null
              ? MascotMood.celebrate
              : MascotMood.idle,
          size: _size,
          // The round sticker ring already frames it.
          picture: Stack(
            fit: StackFit.expand,
            children: [
              dressed.MascotAvatar(
                loadout: widget.loadout,
                size: _size,
                circular: true,
                parts: const {dressed.MascotPart.background},
              ),
              AnimatedMascot(
                loadout: reacting(widget.loadout),
                size: _size,
                plays: plays,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
