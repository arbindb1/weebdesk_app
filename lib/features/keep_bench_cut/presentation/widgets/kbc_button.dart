import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Outlined, hard-shadowed button with a haptic tick.
class KbcButton extends StatelessWidget {
  const KbcButton({
    super.key,
    required this.label,
    required this.icon,
    required this.fill,
    required this.onTap,
    this.selected = false,
    this.filled = false,
    this.semanticLabel,
  });

  final String label;
  final IconData icon;
  final Color fill;

  /// Null disables the button.
  final VoidCallback? onTap;
  final bool selected;

  /// Shows [fill] without the pressed-in selected look.
  final bool filled;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final radius = BorderRadius.circular(t.radius / 2);
    const depth = 3.0;

    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1,
        child: Padding(
          padding: const EdgeInsets.only(right: depth, bottom: depth),
          // A selected button sits pressed into its shadow.
          child: Transform.translate(
            offset: selected ? const Offset(depth, depth) : Offset.zero,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: selected
                    ? null
                    : [
                        BoxShadow(
                          color: t.ink,
                          offset: const Offset(depth, depth),
                        ),
                      ],
              ),
              child: Material(
                color: selected || filled ? fill : t.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: radius,
                  side: BorderSide(color: t.ink, width: t.borderWidth),
                ),
                child: InkWell(
                  borderRadius: radius,
                  onTap: onTap == null
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          onTap!();
                        },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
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
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
