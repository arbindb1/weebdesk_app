import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
import '../audio/arcade_sfx_service.dart';
import 'arcade_pressable.dart';

class ArcadeNavItem {
  const ArcadeNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// Floating pill nav: the selected item stretches into a colored pill with its
/// label; the others collapse to icons.
class ArcadeNavBar extends StatelessWidget {
  const ArcadeNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<ArcadeNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Share of the bar taken by the selected item.
  static const double _selectedShare = 0.52;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final accents = [
      t.dailyDrop,
      t.chronoDrop,
      t.connections,
      t.blindRank,
    ];

    return ColoredBox(
      color: t.canvas,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 6, t.gutter, 0),
          // `heightFactor` keeps the bar from filling the screen height.
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: t.pillRadius,
                  border: t.outline,
                  boxShadow: t.hardShadow,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    // Idle items keep a 48pt hit area on narrow screens.
                    final selected = items.length > 1
                        ? min(
                            width * _selectedShare,
                            width - 48.0 * (items.length - 1),
                          )
                        : width;
                    final idle = items.length > 1
                        ? (width - selected) / (items.length - 1)
                        : 0.0;
                    return Row(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          _NavPill(
                            item: items[i],
                            width: i == currentIndex ? selected : idle,
                            accent: accents[i % accents.length],
                            selected: i == currentIndex,
                            onTap: () => onTap(i),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavPill extends StatelessWidget {
  const _NavPill({
    required this.item,
    required this.width,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final ArcadeNavItem item;
  final double width;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);

    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      width: width,
      height: 48,
      child: Semantics(
        selected: selected,
        child: ArcadePressable(
          semanticLabel: item.label,
          onTap: () {
            playArcadeSfx(context, ArcadeSound.tap);
            onTap();
          },
          child: AnimatedContainer(
            duration: duration,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: selected ? accent : accent.withValues(alpha: 0),
              borderRadius: t.pillRadius,
              border: Border.all(
                color: selected ? t.ink : t.ink.withValues(alpha: 0),
                width: t.borderWidth,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  selected ? item.activeIcon : item.icon,
                  color: selected ? t.ink : t.inkMuted,
                  size: 22,
                ),
                if (selected) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.label.toUpperCase(),
                        maxLines: 1,
                        style: context.arcadeText.labelMedium!.copyWith(
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
