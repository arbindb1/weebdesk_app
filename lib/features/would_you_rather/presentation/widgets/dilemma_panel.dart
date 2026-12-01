import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// One full-bleed half of the split: option text, plus its share once revealed.
class DilemmaPanel extends StatelessWidget {
  const DilemmaPanel({
    super.key,
    required this.text,
    required this.color,
    required this.padding,
    this.percent,
    this.isPicked = false,
    this.onTap,
  });

  final String text;
  final Color color;
  final EdgeInsets padding;

  /// Null until the split is revealed.
  final int? percent;
  final bool isPicked;

  /// Null once a vote is in, so taps fall through to "next".
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final styles = context.arcadeText;
    return Semantics(
      button: onTap != null,
      selected: isPicked,
      child: Material(
        color: color,
        child: InkWell(
          onTap: onTap,
          // Without a handler, let the screen-wide detector take the tap.
          canRequestFocus: onTap != null,
          child: Padding(
            padding: padding,
            child: LayoutBuilder(
              builder: (context, constraints) => Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (percent != null)
                          Text(
                            '$percent%',
                            style: styles.displayLarge!.tabular.copyWith(
                              fontSize: 72,
                            ),
                          ),
                        Text(
                          text.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: styles.headlineLarge,
                        ),
                        if (isPicked) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: context.arcade.ink,
                              ),
                              const SizedBox(width: 4),
                              Text('YOUR PICK', style: styles.labelLarge),
                            ],
                          ),
                        ],
                      ],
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
