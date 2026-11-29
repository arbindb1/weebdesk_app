import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/clash_round.dart';

class StatSwitcher extends StatelessWidget {
  const StatSwitcher({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ClashStat selected;
  final ValueChanged<ClashStat> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 8),
      child: Row(
        spacing: 8,
        children: [
          for (final stat in ClashStat.values)
            Expanded(
              child: _Segment(
                stat: stat,
                selected: stat == selected,
                onTap: () => onSelected(stat),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.stat,
    required this.selected,
    required this.onTap,
  });

  final ClashStat stat;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return ArcadePressable(
      key: Key('mal-clash-stat-${stat.name}'),
      semanticLabel: '${stat.label}${selected ? ', selected' : ''}',
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? t.malClash : t.ink,
          borderRadius: t.borderRadius,
          border: Border.all(color: t.malClash, width: t.borderWidth),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            stat.label.toUpperCase(),
            style: context.arcadeText.labelMedium!.copyWith(
              color: selected ? t.ink : t.malClash,
            ),
          ),
        ),
      ),
    );
  }
}
