import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/dilemma.dart';
import 'wyr_chrome.dart';

/// 9:16 export card; rendered inside [ShareCardFrame].
class WyrShareCard extends StatelessWidget {
  const WyrShareCard({super.key, required this.dilemma, required this.choice});

  final Dilemma dilemma;
  final DilemmaChoice choice;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Padding(
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'WOULD YOU RATHER?',
            textAlign: TextAlign.center,
            style: context.arcadeText.headlineLarge,
          ),
          const SizedBox(height: 10),
          Center(child: CategoryPill(dilemma.displayCategory.label)),
          const SizedBox(height: 16),
          Expanded(
            child: _Option(
              text: dilemma.optionA,
              percent: dilemma.percentA,
              color: t.redFlag,
              isPicked: choice == DilemmaChoice.a,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(child: OrBadge()),
          ),
          Expanded(
            child: _Option(
              text: dilemma.optionB,
              percent: dilemma.percentB,
              color: t.malClash,
              isPicked: choice == DilemmaChoice.b,
            ),
          ),
          const SizedBox(height: 16),
          Center(child: VerdictPill(dilemma.verdictFor(choice))),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.text,
    required this.percent,
    required this.color,
    required this.isPicked,
  });

  final String text;
  final int percent;
  final Color color;
  final bool isPicked;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final styles = context.arcadeText;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$percent%', style: styles.displayLarge!.tabular),
          Text(
            text.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: styles.headlineSmall,
          ),
          if (isPicked) Text('✓ MY PICK', style: styles.labelLarge),
        ],
      ),
    );
  }
}
