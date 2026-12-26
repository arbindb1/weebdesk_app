import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Compact selectable option. [soon] renders it greyed out and unselectable.
class ArenaChoiceChip extends StatelessWidget {
  const ArenaChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.accent,
    this.icon,
    this.soon = false,
    this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final IconData? icon;
  final bool soon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Semantics(
      button: true,
      selected: selected,
      enabled: !soon,
      label: soon ? '$label, coming soon' : label,
      child: GestureDetector(
        onTap: soon ? null : onTap,
        child: Opacity(
          opacity: soon ? 0.5 : 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? accent : t.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: t.ink, width: t.borderWidth),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                if (icon != null) Icon(icon, size: 16, color: t.ink),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge!.copyWith(color: t.ink),
                  ),
                ),
                if (soon)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: t.ink,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Soon',
                      style: text.labelSmall!.copyWith(
                        color: t.surface,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
