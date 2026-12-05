import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';

/// Compact outlined, hard-shadowed action button.
class KbcButton extends StatelessWidget {
  const KbcButton({
    super.key,
    required this.label,
    required this.icon,
    required this.fill,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color fill;

  /// Null disables the button.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return ArcadePressable(
      semanticLabel: label,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: fill,
          border: t.outline,
          borderRadius: BorderRadius.circular(t.radius / 2),
          boxShadow: t.hardShadow,
        ),
        child: Center(
          heightFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: t.ink),
                const SizedBox(width: 4),
                Text(
                  label.toUpperCase(),
                  style: context.arcadeText.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
