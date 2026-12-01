import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Outlined tappable block with haptics. A null [onTap] dims it.
class SquadTapTarget extends StatelessWidget {
  const SquadTapTarget({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.fill,
    this.selected,
    this.padding = const EdgeInsets.all(4),
  });

  /// Semantics label.
  final String label;
  final VoidCallback? onTap;
  final Widget child;
  final Color? fill;
  final bool? selected;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final tap = onTap;
    return Semantics(
      button: true,
      enabled: tap != null,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: tap,
      child: Opacity(
        opacity: tap == null ? 0.4 : 1,
        child: InkWell(
          borderRadius: t.borderRadius,
          onTap: tap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  tap();
                },
          child: Ink(
            padding: padding,
            decoration: BoxDecoration(
              color: fill ?? t.surface,
              border: t.outline,
              borderRadius: t.borderRadius,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40, minWidth: 40),
              child: Center(widthFactor: 1, heightFactor: 1, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
