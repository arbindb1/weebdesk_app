import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_chip_label.dart';

/// Manga panel with the lot number and its cryptic clue, nothing else.
class MysteryCard extends StatelessWidget {
  const MysteryCard({
    super.key,
    required this.lotNumber,
    required this.lotCount,
    required this.clue,
  });

  final int lotNumber;
  final int lotCount;
  final String clue;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.surface,
        border: t.outline,
        borderRadius: t.borderRadius,
        boxShadow: t.hardShadow,
      ),
      // Scrolls when a short screen cannot fit a long clue.
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              ArcadeChipLabel('Lot #$lotNumber/$lotCount'),
              Text(
                '“$clue”',
                textAlign: TextAlign.center,
                style: context.arcadeText.headlineSmall!.copyWith(height: 1.25),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
