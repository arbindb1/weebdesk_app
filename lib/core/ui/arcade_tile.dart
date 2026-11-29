import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
import 'arcade_pressable.dart';

/// Chunky tile: ink outline, hard ink offset shadow, white or accent fill.
/// Becomes pressable when [onTap] is set.
class ArcadeTile extends StatelessWidget {
  const ArcadeTile({
    super.key,
    required this.child,
    this.accent,
    this.filled = false,
    this.semanticLabel,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.enabled = true,
  });

  final Widget child;

  /// Fill color when [filled]; otherwise unused (tile is white).
  final Color? accent;
  final bool filled;
  final String? semanticLabel;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// When false, renders as a disabled pressable (40% opacity, no feedback).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final surface = Container(
      margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
      decoration: BoxDecoration(
        color: filled && accent != null ? accent : t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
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
