import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/poster_puzzle.dart';

/// Tiny numbered pills, one per hint tier. Locked tiers stay dimmed.
class PosterHintSelector extends StatelessWidget {
  const PosterHintSelector({
    super.key,
    required this.unlocked,
    required this.selected,
    required this.onSelected,
  });

  final int unlocked;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < kPosterHintTiers.length; i++)
          _NumberPill(
            key: Key('poster-hint-pill-$i'),
            number: i + 1,
            locked: i >= unlocked,
            selected: i == selected,
            onTap: i < unlocked ? () => onSelected(i) : null,
          ),
      ],
    );
  }
}

/// Smaller than [ArcadePressable]'s 48px minimum, which would not fit five
/// across a 320px screen; the padding widens the touch area instead.
class _NumberPill extends StatelessWidget {
  const _NumberPill({
    super.key,
    required this.number,
    required this.locked,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final bool locked;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      button: true,
      enabled: !locked,
      selected: selected,
      label: locked ? 'Hint $number, locked' : 'Hint $number',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Opacity(
            opacity: locked ? 0.4 : 1,
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? t.ink : (locked ? t.divider : t.surface),
                borderRadius: t.pillRadius,
                border: Border.all(color: t.ink, width: 1.5),
              ),
              child: Text(
                '$number',
                textScaler: TextScaler.noScaling,
                style: context.arcadeText.titleSmall!.tabular.copyWith(
                  color: selected ? t.surface : t.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
