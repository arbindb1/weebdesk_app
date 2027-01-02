import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/seal_game.dart';

extension SealStyle on Seal {
  IconData get icon => switch (this) {
    Seal.fire => Icons.local_fire_department_rounded,
    Seal.water => Icons.water_drop_rounded,
    Seal.wind => Icons.air_rounded,
    Seal.earth => Icons.landscape_rounded,
    Seal.bolt => Icons.bolt_rounded,
    Seal.moon => Icons.nightlight_round,
  };

  Color color(ArcadeTokens t) => switch (this) {
    Seal.fire => t.redFlag,
    Seal.water => t.groupBlue,
    Seal.wind => t.groupGreen,
    Seal.earth => t.emojiPlot,
    Seal.bolt => t.groupYellow,
    Seal.moon => t.groupPurple,
  };
}

/// A round stone with one seal on it. A null [seal] is an empty slot.
class SealStone extends StatelessWidget {
  const SealStone({
    super.key,
    required this.seal,
    required this.size,
    this.veiled = false,
  });

  final Seal? seal;
  final double size;

  /// Hides the colour; the symbol stays.
  final bool veiled;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final seal = this.seal;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: seal == null
            ? t.canvas
            : veiled
            ? t.divider
            : seal.color(t),
        border: Border.all(
          color: seal == null ? t.inkMuted : t.ink,
          width: size > 40 ? t.borderWidth : 1.5,
        ),
      ),
      child: seal == null
          ? null
          : Icon(seal.icon, size: size * 0.6, color: t.ink),
    );
  }
}

/// The six casting buttons.
class SealPads extends StatelessWidget {
  const SealPads({
    super.key,
    required this.onTap,
    required this.height,
    this.veiled = false,
  });

  /// Null while the chain is being shown or settled.
  final ValueChanged<Seal>? onTap;
  final double height;
  final bool veiled;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    Widget pad(Seal seal) => Expanded(
      child: ArcadePressable(
        key: Key('seal-${seal.name}'),
        semanticLabel: '${seal.label} seal',
        onTap: onTap == null ? null : () => onTap!(seal),
        child: Container(
          height: height,
          margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
          decoration: BoxDecoration(
            color: veiled ? t.divider : seal.color(t),
            borderRadius: BorderRadius.circular(18),
            border: t.outline,
            boxShadow: t.hardShadow,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(seal.icon, size: 32, color: t.ink),
                  Text(
                    seal.label,
                    style: context.arcadeText.labelMedium!.copyWith(
                      color: t.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        for (var row = 0; row < 2; row++)
          Row(
            spacing: 6,
            children: [
              for (final s in Seal.values.skip(row * 3).take(3)) pad(s),
            ],
          ),
      ],
    );
  }
}
