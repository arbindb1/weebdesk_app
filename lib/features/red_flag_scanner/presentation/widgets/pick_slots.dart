import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../application/scanner_state.dart';
import '../../domain/scan_character.dart';
import 'character_avatar.dart';

/// The five line-up slots. Tap a filled one to drop that character.
class PickSlots extends StatelessWidget {
  const PickSlots({super.key, required this.picks, required this.onRemove});

  final List<ScanCharacter> picks;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        for (var i = 0; i < ScannerState.slots; i++)
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: i < picks.length
                  ? ArcadePressable(
                      key: Key('red-flag-slot-$i'),
                      semanticLabel: 'Remove ${picks[i].name}',
                      onTap: () => onRemove(picks[i].id),
                      child: _Filled(character: picks[i]),
                    )
                  : _Empty(number: i + 1),
            ),
          ),
      ],
    );
  }
}

class _Filled extends StatelessWidget {
  const _Filled({required this.character});

  final ScanCharacter character;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Stack(
      fit: StackFit.expand,
      children: [
        CharacterAvatar(character: character),
        Positioned(
          top: 0,
          right: 0,
          child: ColoredBox(
            color: t.redFlag,
            child: Icon(Icons.close, size: 14, color: t.ink),
          ),
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      label: 'Empty slot $number',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: t.borderRadius,
          color: t.surface,
          border: Border.all(color: t.ink, width: 2),
        ),
        child: Center(
          child: Text(
            '$number',
            style: context.arcadeText.titleLarge!.copyWith(color: t.inkMuted),
          ),
        ),
      ),
    );
  }
}
