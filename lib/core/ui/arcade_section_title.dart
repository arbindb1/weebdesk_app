import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// Uppercase section label followed by a thin rule, e.g. "QUICK PLAY ———".
class ArcadeSectionTitle extends StatelessWidget {
  const ArcadeSectionTitle(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      header: true,
      child: Row(
        children: [
          Flexible(
            child: Text(
              label.toUpperCase(),
              style: context.arcadeText.headlineSmall!.copyWith(
                letterSpacing: 0.8,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: Container(height: 2, color: t.divider)),
        ],
      ),
    );
  }
}
