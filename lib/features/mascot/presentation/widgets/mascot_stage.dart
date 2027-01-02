import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tilt_shine_card/tilt_shine_card.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_icon_tile.dart';
import '../../domain/mascot_models.dart';
import '../painting/hood_art.dart';
import 'mascot_avatar.dart';
import 'mascot_reactions.dart';
import 'rarity_style.dart';

/// The live preview: the mascot floating over a rarity-tinted spotlight, the
/// coin balance, and a reset button while something is being tried on.
class MascotStage extends StatefulWidget {
  const MascotStage({
    super.key,
    required this.loadout,
    required this.rarity,
    required this.coins,
    this.metadataByKey,
    this.onResetPreview,
    this.onToggleHood,
  });

  final MascotLoadout loadout;
  final MascotRarity rarity;
  final int coins;
  final Map<String, Map<String, dynamic>>? metadataByKey;

  /// Null when nothing is being tried on.
  final VoidCallback? onResetPreview;

  /// Puts the hood up or down. Null when the catalog has no such item yet.
  final VoidCallback? onToggleHood;

  @override
  State<MascotStage> createState() => _MascotStageState();
}

class _MascotStageState extends State<MascotStage>
    with SingleTickerProviderStateMixin, MascotReactions {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _breath
        ..stop()
        ..value = 0;
    } else if (!_breath.isAnimating) {
      _breath.repeat();
    }
  }

  /// A new item is shown with the face that was chosen, not a passing one.
  @override
  void didUpdateWidget(MascotStage old) {
    super.didUpdateWidget(old);
    if (old.loadout != widget.loadout) clearReaction();
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final tint = widget.rarity.color(t);

    return LayoutBuilder(
      builder: (context, box) {
        // The sides are kept clear for the coin badge and reset button.
        final room = math.min(box.maxHeight - 24, box.maxWidth - 180);
        final size = room.clamp(64.0, 180.0);
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 0.65,
                    colors: [
                      tint.withValues(alpha: 0.6),
                      tint.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _breath,
              builder: (context, child) {
                final wave = math.sin(2 * math.pi * _breath.value);
                return Transform.translate(
                  offset: Offset(0, -4 * wave),
                  child: Transform.scale(scale: 1 + 0.012 * wave, child: child),
                );
              },
              child: Semantics(
                button: true,
                label: 'Your mascot. Tap for a reaction',
                excludeSemantics: true,
                onTap: react,
                child: GestureDetector(
                  key: const Key('wardrobe-stage-tap'),
                  behavior: HitTestBehavior.opaque,
                  onTap: react,
                  child: _ParallaxMascot(
                    loadout: reacting(widget.loadout),
                    size: size,
                    metadataByKey: widget.metadataByKey,
                  ),
                ),
              ),
            ),
            if (widget.onToggleHood != null)
              Positioned(
                top: 0,
                left: t.gutter,
                child: _HoodToggle(
                  down:
                      HoodStyle.of(widget.loadout[MascotSlot.hood]) ==
                      HoodStyle.off,
                  onTap: widget.onToggleHood!,
                ),
              ),
            Positioned(
              top: 0,
              right: t.gutter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _CoinBadge(coins: widget.coins),
                  if (widget.onResetPreview != null) ...[
                    const SizedBox(height: 8),
                    ArcadeIconTile(
                      key: const Key('wardrobe-reset-preview'),
                      icon: Icons.restart_alt_rounded,
                      label: 'Reset preview',
                      accent: t.surface,
                      onTap: widget.onResetPreview,
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A short cut to the hood, since full hair only shows with it down.
class _HoodToggle extends StatelessWidget {
  const _HoodToggle({required this.down, required this.onTap});

  final bool down;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ArcadeIconTile(
    key: const Key('wardrobe-hood-toggle'),
    icon: down ? Icons.face_rounded : Icons.face_retouching_off_rounded,
    label: down ? 'Put the hood up' : 'Take the hood down',
    accent: down ? context.arcade.chronoDrop : context.arcade.surface,
    onTap: onTap,
  );
}

class _CoinBadge extends StatelessWidget {
  const _CoinBadge({required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      label: '$coins coins',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: t.dailyDrop,
          borderRadius: t.pillRadius,
          border: t.outline,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.monetization_on_rounded, size: 18, color: t.ink),
            const SizedBox(width: 4),
            Text(
              '$coins',
              key: const Key('wardrobe-coins'),
              style: context.arcadeText.labelLarge!.tabular,
            ),
          ],
        ),
      ),
    );
  }
}

/// The stage mascot on three tilt planes: background behind, mascot and
/// cosmetics in the middle, frame on top.
class _ParallaxMascot extends StatelessWidget {
  const _ParallaxMascot({
    required this.loadout,
    required this.size,
    required this.metadataByKey,
  });

  final MascotLoadout loadout;
  final double size;
  final Map<String, Map<String, dynamic>>? metadataByKey;

  Widget _part(MascotPart part, [Key? key]) => MascotAvatar(
    key: key,
    loadout: loadout,
    size: size,
    metadataByKey: metadataByKey,
    parts: {part},
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: TiltShineCard(
        tilt: const TiltConfig(maxAngle: 12, hoverScale: 1),
        shine: ShineConfig.none,
        clipBehavior: Clip.none,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            TiltParallax(
              depth: -5,
              scale: 1.04,
              child: _part(MascotPart.background),
            ),
            TiltParallax(
              depth: 7,
              child: _part(MascotPart.body, const Key('wardrobe-stage-avatar')),
            ),
            TiltParallax(depth: 12, child: _part(MascotPart.frame)),
          ],
        ),
      ),
    );
  }
}
