import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/clash_round.dart';

/// The big number. `?` while hidden, then counts up on reveal.
class StatValue extends StatelessWidget {
  const StatValue({super.key, required this.stat, required this.value});

  final ClashStat stat;
  final num? value;

  static const Duration revealDuration = Duration(milliseconds: 700);

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final style = context.arcadeText.displayLarge!
        .copyWith(color: t.malClash)
        .tabular;
    final value = this.value;
    if (value == null) return Text('?', style: style);

    return TweenAnimationBuilder<double>(
      // Keyed so a new round starts from zero, not the previous number.
      key: ValueKey(value),
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : revealDuration,
      curve: Curves.easeOutCubic,
      builder: (_, current, _) =>
          Text(stat.format(current), style: style, maxLines: 1),
    );
  }
}
