import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/dilemma.dart';
import 'dilemma_panel.dart';
import 'wyr_chrome.dart';

/// Top/bottom split. On reveal the divider slides toward the global result
/// and both percentages count up.
class DilemmaSplit extends StatelessWidget {
  const DilemmaSplit({
    super.key,
    required this.dilemma,
    required this.choice,
    required this.revealed,
    required this.onPick,
  });

  final Dilemma dilemma;
  final DilemmaChoice? choice;
  final bool revealed;
  final ValueChanged<DilemmaChoice> onPick;

  /// Keeps the losing half tall enough to stay readable.
  static const double _minFraction = 0.34;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final insets = MediaQuery.paddingOf(context);
    final canPick = choice == null;

    return LayoutBuilder(
      builder: (context, constraints) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: revealed ? 1 : 0),
        duration: MediaQuery.disableAnimationsOf(context) || !revealed
            ? Duration.zero
            : const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          final target = (dilemma.percentA / 100).clamp(
            _minFraction,
            1 - _minFraction,
          );
          final heightA =
              constraints.maxHeight * (0.5 + (target - 0.5) * progress);
          return Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: heightA,
                child: DilemmaPanel(
                  text: dilemma.optionA,
                  imageUrl: dilemma.imageA,
                  color: t.redFlag,
                  // Top inset clears the floating buttons.
                  padding: EdgeInsets.fromLTRB(24, insets.top + 64, 24, 36),
                  percent: revealed
                      ? (dilemma.percentA * progress).round()
                      : null,
                  isPicked: choice == DilemmaChoice.a,
                  onTap: canPick ? () => onPick(DilemmaChoice.a) : null,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: heightA,
                bottom: 0,
                child: DilemmaPanel(
                  text: dilemma.optionB,
                  imageUrl: dilemma.imageB,
                  color: t.malClash,
                  // Bottom inset clears the Next button once revealed.
                  padding: EdgeInsets.fromLTRB(
                    24,
                    36,
                    24,
                    revealed ? insets.bottom + 88 : 12,
                  ),
                  percent: revealed
                      ? (dilemma.percentB * progress).round()
                      : null,
                  isPicked: choice == DilemmaChoice.b,
                  onTap: canPick ? () => onPick(DilemmaChoice.b) : null,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: heightA - t.borderWidth / 2,
                height: t.borderWidth,
                child: ColoredBox(color: t.ink),
              ),
              Positioned(
                left: (constraints.maxWidth - OrBadge.size) / 2,
                top: heightA - OrBadge.size / 2,
                child: const IgnorePointer(child: OrBadge()),
              ),
            ],
          );
        },
      ),
    );
  }
}
