import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Big percentage over a segmented bar. [value] is 0-100.
class RedFlagMeter extends StatelessWidget {
  const RedFlagMeter({super.key, required this.value});

  final double value;

  static const int _segments = 20;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final lit = (value / 100 * _segments).round();

    return Semantics(
      label: 'Red flag level ${value.round()} percent',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(Icons.flag, color: t.redFlag, size: 32),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${value.round()}%',
                  style: text.displayLarge!.copyWith(color: t.ink).tabular,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            spacing: 3,
            children: [
              for (var i = 0; i < _segments; i++)
                Expanded(
                  child: Container(
                    height: 16,
                    color: i < lit ? t.redFlag : t.surface,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Fills from zero once. Instant when animations are disabled.
class AnimatedRedFlagMeter extends StatelessWidget {
  const AnimatedRedFlagMeter({super.key, required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => RedFlagMeter(value: v),
    );
  }
}
