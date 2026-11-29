import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
import 'arcade_pressable.dart';

enum ArcadeButtonVariant { filled, outline }

/// Primary action. Filled = accent fill with ink text; outline = accent border.
class ArcadeButton extends StatelessWidget {
  const ArcadeButton({
    super.key,
    required this.label,
    required this.accent,
    this.onPressed,
    this.icon,
    this.variant = ArcadeButtonVariant.filled,
    this.loading = false,
  });

  final String label;
  final Color accent;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ArcadeButtonVariant variant;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final filled = variant == ArcadeButtonVariant.filled;
    final foreground = filled ? t.ink : accent;
    final style = context.arcadeText.labelLarge!.copyWith(color: foreground);

    return ArcadePressable(
      semanticLabel: label,
      onTap: loading ? null : onPressed,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: filled ? accent : t.ink,
          borderRadius: t.borderRadius,
          border: Border.all(color: accent, width: t.borderWidth),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (loading)
                  SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
                  )
                else if (icon != null)
                  Icon(icon, size: 20, color: foreground),
                if (loading || icon != null) const SizedBox(width: 8),
                Text(label.toUpperCase(), style: style, maxLines: 1),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
