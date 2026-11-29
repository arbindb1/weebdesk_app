import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// "🔥 x3" badge that appears from a 2-streak, bumps on every increase, and
/// grows hotter (yellow → orange → red) as the combo climbs.
class ComboFlame extends StatelessWidget {
  const ComboFlame({super.key, required this.combo});

  final int combo;

  static const int minCombo = 2;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final visible = combo >= minCombo;
    final heat = combo >= 10 ? t.redFlag : (combo >= 5 ? t.arena : t.dailyDrop);

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: heat,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded, size: 16, color: t.ink),
          const SizedBox(width: 2),
          Text('x$combo', style: context.arcadeText.labelMedium!.tabular),
        ],
      ),
    );

    return Semantics(
      label: visible ? 'Combo $combo' : null,
      child: AnimatedSwitcher(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 260),
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.elasticOut),
          child: child,
        ),
        child: visible
            ? KeyedSubtree(key: ValueKey(combo), child: badge)
            : const SizedBox.shrink(key: ValueKey('none')),
      ),
    );
  }
}
