import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
import 'arcade_pressable.dart';

enum ArcadeButtonVariant { filled, outline }

/// Primary action. Filled = accent fill; outline = white fill.
/// Both use ink text, ink outline, and a hard ink offset shadow.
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
    // Disabled (not loading): flat grey slab pushed into its shadow slot.
    final disabled = onPressed == null && !loading;
    final foreground = disabled ? t.inkMuted : t.ink;
    final style = context.arcadeText.titleLarge!.copyWith(
      letterSpacing: 0.6,
      color: foreground,
    );
    final fill = disabled ? t.divider : (filled ? accent : t.surface);

    return ArcadePressable(
      semanticLabel: label,
      onTap: loading ? null : onPressed,
      dimWhenDisabled: false,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        margin: disabled
            ? EdgeInsets.only(left: t.offset, top: t.offset)
            : EdgeInsets.only(right: t.offset, bottom: t.offset),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: t.borderRadius,
          border: Border.all(color: foreground, width: t.borderWidth),
          boxShadow: disabled ? null : t.hardShadow,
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
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: t.ink,
                    ),
                  )
                else if (icon != null)
                  Icon(icon, size: 22, color: foreground),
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
