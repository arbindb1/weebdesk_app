import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// Ink badge with white uppercase text, e.g. the "DAILY CHALLENGE" tag.
class ArcadeChipLabel extends StatelessWidget {
  const ArcadeChipLabel(this.label, {super.key, this.trailing});

  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: t.ink,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label.toUpperCase(),
              style: context.arcadeText.labelMedium!.copyWith(
                color: t.surface,
                letterSpacing: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}
