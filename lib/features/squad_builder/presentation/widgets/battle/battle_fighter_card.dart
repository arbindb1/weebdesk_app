import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../domain/auction_models.dart';
import 'crossed_out.dart';
import 'fighter_photo.dart';

enum FighterResult { pending, won, lost }

/// Manga panel: photo, name plate, power pill. Winners zoom and glow; losers
/// shrink, turn gray, and get crossed out.
class BattleFighterCard extends StatefulWidget {
  const BattleFighterCard({
    super.key,
    required this.character,
    required this.accent,
    this.result = FighterResult.pending,
  });

  final AuctionCharacter character;

  /// Name plate fill, identifying the side.
  final Color accent;
  final FighterResult result;

  static const double winScale = 1.06;
  static const double loseScale = 0.92;
  static const Duration slashDuration = Duration(milliseconds: 300);

  @override
  State<BattleFighterCard> createState() => _BattleFighterCardState();
}

class _BattleFighterCardState extends State<BattleFighterCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slash = AnimationController(
    vsync: this,
    duration: BattleFighterCard.slashDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(BattleFighterCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result != widget.result) _sync();
  }

  void _sync() {
    if (widget.result != FighterResult.lost) {
      _slash.value = 0;
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _slash.value = 1;
    } else {
      _slash.forward();
    }
  }

  @override
  void dispose() {
    _slash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final character = widget.character;
    final won = widget.result == FighterResult.won;
    final lost = widget.result == FighterResult.lost;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);
    final photoRadius = BorderRadius.circular(t.radius / 2);
    final photo = FighterPhoto(character: character);

    final panel = AnimatedContainer(
      duration: duration,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: won ? t.dailyDrop : t.surface,
        border: t.outline,
        borderRadius: t.borderRadius,
        // The soft gold glow is the winner's spotlight.
        boxShadow: won
            ? [BoxShadow(color: t.dailyDrop, blurRadius: 24, spreadRadius: 4)]
            : t.hardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Expanded(
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(borderRadius: photoRadius),
              foregroundDecoration: BoxDecoration(
                border: t.outline,
                borderRadius: photoRadius,
              ),
              child: lost ? CrossedOut(progress: _slash, child: photo) : photo,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: widget.accent,
              border: t.outline,
              borderRadius: photoRadius,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(character.name, style: text.titleLarge),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
              decoration: BoxDecoration(
                color: t.surface,
                border: t.outline,
                borderRadius: t.pillRadius,
              ),
              child: Text(
                'PWR ${character.powerLevel}',
                style: text.titleSmall!.tabular,
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      label:
          '${character.name}, power ${character.powerLevel}'
          '${won ? ', winner' : ''}${lost ? ', defeated' : ''}',
      excludeSemantics: true,
      child: AnimatedScale(
        scale: won
            ? BattleFighterCard.winScale
            : lost
            ? BattleFighterCard.loseScale
            : 1,
        duration: duration,
        curve: Curves.easeOutBack,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            panel,
            if (won)
              Positioned(
                top: -8,
                right: -4,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: duration,
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: const _WinBadge(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WinBadge extends StatelessWidget {
  const _WinBadge();

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: t.hintExact,
        border: t.outline,
        borderRadius: t.pillRadius,
        boxShadow: t.hardShadow,
      ),
      child: Text('WIN', style: context.arcadeText.titleLarge),
    );
  }
}
