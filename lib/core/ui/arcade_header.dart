import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// Left-aligned editorial header: small accent eyebrow over an uppercase
/// display title, with an optional trailing widget. Replaces `AppBar`.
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

  /// Uses the 48pt hero size instead of the 32pt title size.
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
                  Text(
                    eyebrow!.toUpperCase(),
                    style: text.labelMedium!.copyWith(
                      color: context.arcade.inkMuted,
                      letterSpacing: 1.6,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  title.toUpperCase(),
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
