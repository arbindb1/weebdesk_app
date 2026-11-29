import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
import 'arcade_pressable.dart';

/// Raised tile with a 1.5px accent border and a flat offset block for depth.
/// Becomes pressable when [onTap] is set.
class ArcadeTile extends StatelessWidget {
  const ArcadeTile({
    super.key,
    required this.child,
    required this.accent,
    this.semanticLabel,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.enabled = true,
  });

  final Widget child;
  final Color accent;
  final String? semanticLabel;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// When false, renders as a disabled pressable (40% opacity, no feedback).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final surface = Container(
      decoration: BoxDecoration(
        color: t.inkRaised,
        borderRadius: t.borderRadius,
        border: Border.all(color: accent, width: t.borderWidth),
        boxShadow: [
          BoxShadow(color: accent.withValues(alpha: 0.35), offset: Offset(t.offset, t.offset)),
        ],
      ),
      padding: padding,
      child: child,
    );

    if (onTap == null && enabled) return surface;

    return ArcadePressable(
      semanticLabel: semanticLabel ?? '',
      onTap: enabled ? onTap : null,
      child: surface,
    );
  }
}
