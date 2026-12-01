import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/squad_scenario.dart';
import 'squad_tap_target.dart';

/// Back button, scenario title, and live budget pill.
class SquadTopBar extends StatelessWidget {
  const SquadTopBar({super.key, required this.title, required this.spent});

  final String title;
  final int spent;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Row(
      children: [
        SquadTapTarget(
          label: 'Back',
          onTap: () => Navigator.of(context).maybePop(),
          child: Icon(Icons.arrow_back, color: t.ink),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title.toUpperCase(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.arcadeText.titleLarge,
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: t.dailyDrop,
              border: t.outline,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '\$$spent / \$$kSquadBudget',
              style: context.arcadeText.labelLarge!.tabular,
            ),
          ),
        ),
      ],
    );
  }
}
