import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/guess_who_models.dart';

/// Preset trait chips plus the final-guess toggle. No typing.
class GwActionTray extends StatelessWidget {
  const GwActionTray({
    super.key,
    required this.asked,
    required this.myTurn,
    required this.guessMode,
    required this.onAsk,
    required this.onToggleGuess,
  });

  final Set<String> asked;
  final bool myTurn;
  final bool guessMode;
  final ValueChanged<GwTrait> onAsk;
  final VoidCallback onToggleGuess;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final left = [
      for (final tr in GwTrait.values)
        if (!asked.contains(tr.key)) tr,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 48,
          child: guessMode
              ? Center(
                  child: Text(
                    'TAP A SUSPECT TO LOCK IN YOUR GUESS',
                    maxLines: 1,
                    style: context.arcadeText.labelMedium!.copyWith(
                      letterSpacing: 0.4,
                    ),
                  ),
                )
              : left.isEmpty
              ? Center(
                  child: Text(
                    'No questions left. Make your guess!',
                    style: context.arcadeText.titleSmall,
                  ),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: left.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => _Chip(
                    trait: left[i],
                    onTap: myTurn ? () => onAsk(left[i]) : null,
                  ),
                ),
        ),
        const SizedBox(height: 6),
        ArcadeButton(
          label: guessMode ? 'CANCEL GUESS' : 'MAKE FINAL GUESS',
          icon: guessMode ? Icons.close_rounded : Icons.gps_fixed_rounded,
          accent: t.redFlag,
          onPressed: myTurn ? onToggleGuess : null,
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.trait, required this.onTap});

  final GwTrait trait;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return ArcadePressable(
      semanticLabel: trait.question,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: t.pillRadius,
          border: t.outline,
        ),
        child: Text(
          trait.question,
          maxLines: 1,
          style: context.arcadeText.labelLarge!.copyWith(fontSize: 13),
        ),
      ),
    );
  }
}
