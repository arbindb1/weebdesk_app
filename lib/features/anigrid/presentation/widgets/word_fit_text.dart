import 'dart:math';

import 'package:flutter/material.dart';

/// Centered text that wraps only between words, then scales down to fit its
/// box. Never clips and never splits a word.
class WordFitText extends StatelessWidget {
  const WordFitText(
    this.text, {
    super.key,
    required this.style,
    this.maxLines = 3,
    this.textScaler = TextScaler.noScaling,
  });

  final String text;
  final TextStyle style;
  final int maxLines;
  final TextScaler textScaler;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: max(constraints.maxWidth, _longestWord()),
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: maxLines,
              textScaler: textScaler,
              style: style,
            ),
          ),
        ),
      ),
    );
  }

  double _longestWord() {
    var widest = 0.0;
    for (final word in text.split(RegExp(r'\s+'))) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      widest = max(widest, painter.width.ceilToDouble() + 1);
      painter.dispose();
    }
    return widest;
  }
}
