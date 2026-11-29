import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/blind_rank_item.dart';

/// `Anime` / `Characters` segmented switch. Changing it deals a new deck.
class KindToggle extends StatelessWidget {
  const KindToggle({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final BlindRankKind selected;
  final ValueChanged<BlindRankKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 8),
      child: Row(
        spacing: 8,
        children: [
          for (final kind in BlindRankKind.values)
            Expanded(
              child: _Segment(
                kind: kind,
                selected: kind == selected,
                onTap: () => onSelected(kind),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final BlindRankKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return ArcadePressable(
      key: Key('blind-rank-kind-${kind.name}'),
      semanticLabel: '${kind.label}${selected ? ', selected' : ''}',
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? t.blindRank : t.surface,
          borderRadius: t.borderRadius,
          border: Border.all(color: t.ink, width: t.borderWidth),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            kind.label.toUpperCase(),
            style: context.arcadeText.labelMedium!.copyWith(color: t.ink),
          ),
        ),
      ),
    );
  }
}
