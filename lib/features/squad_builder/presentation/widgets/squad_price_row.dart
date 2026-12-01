import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../application/squad_builder_controller.dart';
import '../../domain/squad_scenario.dart';
import 'squad_portrait.dart';
import 'squad_tap_target.dart';

/// One price tier: price tag plus its character tiles.
class SquadPriceRow extends StatelessWidget {
  const SquadPriceRow({
    super.key,
    required this.price,
    required this.state,
    required this.onToggle,
  });

  final int price;
  final SquadBuilderState state;
  final ValueChanged<SquadCharacter> onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 32,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '\$$price',
              style: context.arcadeText.headlineSmall!.tabular,
            ),
          ),
        ),
        for (final c in state.scenario.row(price)) ...[
          const SizedBox(width: 6),
          Expanded(
            child: _CharacterTile(
              character: c,
              picked: state.isPicked(c),
              onTap: state.canToggle(c) ? () => onToggle(c) : null,
            ),
          ),
        ],
      ],
    );
  }
}

class _CharacterTile extends StatelessWidget {
  const _CharacterTile({
    required this.character,
    required this.picked,
    required this.onTap,
  });

  final SquadCharacter character;
  final bool picked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return SquadTapTarget(
      label: '${character.name}, \$${character.price}',
      selected: picked,
      fill: picked ? t.arena : null,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              SquadPortrait(character: character),
              if (picked)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: ColoredBox(
                    color: t.ink,
                    child: Icon(Icons.check, size: 14, color: t.surface),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          // First name only fits a quarter-width tile; semantics has it all.
          Text(
            character.name.split(' ').first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.arcadeText.labelMedium,
          ),
        ],
      ),
    );
  }
}
