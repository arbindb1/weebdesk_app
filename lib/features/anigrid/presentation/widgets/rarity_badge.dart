import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Small ink chip with white tabular text, e.g. "4.2%".
class RarityBadge extends StatelessWidget {
  const RarityBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: t.ink,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: context.arcadeText.labelMedium!
            .copyWith(color: t.surface, fontSize: 11)
            .tabular,
      ),
    );
  }
}
