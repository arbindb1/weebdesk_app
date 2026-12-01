import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// Clean, minimal header: an optional accent pill badge (eyebrow) over a
/// rounded display title, with an optional trailing widget. Replaces `AppBar`.
class ArcadeHeader extends StatelessWidget {
  const ArcadeHeader({
    super.key,
    required this.title,
    required this.accent,
    this.eyebrow,
    this.trailing,
    this.hero = false,
  });

  final String title;
  final Color accent;
  final String? eyebrow;
  final Widget? trailing;

  /// Uses the hero display size instead of the headline size.
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    final titleStyle = hero ? text.displayLarge : text.headlineMedium;

    return Semantics(
      header: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (eyebrow != null) ...[
                  _PillBadge(label: eyebrow!, accent: accent),
                  const SizedBox(height: 8),
                ],
                Text(
                  title,
                  style: titleStyle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({required this.label, required this.accent});

  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: accent,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: t.borderWidth),
      ),
      child: Text(
        label.toUpperCase(),
        style: context.arcadeText.labelSmall!.copyWith(
          color: t.ink,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
