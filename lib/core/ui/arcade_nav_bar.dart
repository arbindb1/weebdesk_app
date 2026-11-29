import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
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

/// Bottom nav: ink top rule, yellow pill behind the active icon.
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

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.canvas,
        border: Border(
          top: BorderSide(color: t.ink, width: t.borderWidth),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: items[i],
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ArcadeNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final color = selected ? t.ink : t.inkMuted;
    return ArcadePressable(
      semanticLabel: item.label,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 64,
            height: 34,
            decoration: BoxDecoration(
              color: selected ? t.dailyDrop : Colors.transparent,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              selected ? item.activeIcon : item.icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.label.toUpperCase(),
            style: context.arcadeText.labelMedium!.copyWith(
              color: color,
              letterSpacing: 0.6,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
