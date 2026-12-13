import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_pressable.dart';

/// Single-select row of sticker pills that wraps on narrow screens.
class BombChoiceChips<T> extends StatelessWidget {
  const BombChoiceChips({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.accent,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final Color accent;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        for (final value in values)
          _Chip(
            label: labelOf(value),
            active: value == selected,
            accent: accent,
            onTap: () => onSelected(value),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      selected: active,
      child: ArcadePressable(
        semanticLabel: label,
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: active ? accent : t.surface,
            borderRadius: t.pillRadius,
            border: t.outline,
            boxShadow: active ? t.hardShadow : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              // Selection is never signalled by color alone.
              if (active) Icon(Icons.check_rounded, size: 18, color: t.ink),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: context.arcadeText.titleMedium),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
