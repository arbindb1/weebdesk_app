import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Chunky outlined block with a hard shadow that sinks while pressed.
class BlitzPressable extends StatefulWidget {
  const BlitzPressable({
    super.key,
    required this.color,
    required this.child,
    this.onTap,
    this.minHeight = 52,
    this.semanticLabel,
  });

  final Color color;
  final Widget child;
  final VoidCallback? onTap;
  final double minHeight;
  final String? semanticLabel;

  @override
  State<BlitzPressable> createState() => _BlitzPressableState();
}

class _BlitzPressableState extends State<BlitzPressable> {
  bool _down = false;

  void _setDown(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final enabled = widget.onTap != null;
    final sunk = _down && enabled;
    final depth = sunk ? t.offset / 3 : t.offset / 2;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _setDown(true) : null,
        onTapUp: enabled ? (_) => _setDown(false) : null,
        onTapCancel: () => _setDown(false),
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          constraints: BoxConstraints(minHeight: widget.minHeight),
          transform: Matrix4.translationValues(
            t.offset / 2 - depth,
            t.offset / 2 - depth,
            0,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: t.borderRadius,
            border: t.outline,
            boxShadow: [BoxShadow(color: t.ink, offset: Offset(depth, depth))],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
