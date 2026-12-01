import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import 'blitz_pressable.dart';

enum BlitzChoiceTone { idle, correct, wrong, dimmed }

class BlitzChoiceButton extends StatelessWidget {
  const BlitzChoiceButton({
    super.key,
    required this.index,
    required this.label,
    required this.tone,
    this.onTap,
  });

  final int index;
  final String label;
  final BlitzChoiceTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final fill = switch (tone) {
      BlitzChoiceTone.idle => t.surface,
      BlitzChoiceTone.correct => t.hintExact,
      BlitzChoiceTone.wrong => t.redFlag,
      BlitzChoiceTone.dimmed => t.divider,
    };
    final trailing = switch (tone) {
      BlitzChoiceTone.correct => Icons.check_rounded,
      BlitzChoiceTone.wrong => Icons.close_rounded,
      _ => null,
    };
    final letter = String.fromCharCode(65 + index);

    return BlitzPressable(
      color: fill,
      onTap: onTap,
      semanticLabel: 'Choice $letter: $label',
      child: Row(
        children: [
          _LetterBadge(letter: letter),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.arcadeText.titleMedium,
            ),
          ),
          if (trailing != null) Icon(trailing, color: t.ink, size: 26),
        ],
      ),
    );
  }
}

class _LetterBadge extends StatelessWidget {
  const _LetterBadge({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.ink,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        letter,
        style: context.arcadeText.labelLarge!.copyWith(color: t.surface),
      ),
    );
  }
}
