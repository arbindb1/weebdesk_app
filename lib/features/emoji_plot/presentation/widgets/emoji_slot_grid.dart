import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/emoji_puzzle.dart';

/// 3x2 grid of emoji slots. Slots past [emojis] are locked `?` tiles.
/// Fills the width it is given.
class EmojiSlotGrid extends StatelessWidget {
  const EmojiSlotGrid({super.key, required this.emojis});

  /// The open slots, in order.
  final List<String> emojis;

  static const int columns = 3;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        for (var row = 0; row < kEmojiSlots; row += columns)
          Row(
            spacing: 8,
            children: [
              for (var i = row; i < row + columns; i++)
                Expanded(
                  child: _Slot(
                    index: i,
                    emoji: i < emojis.length ? emojis[i] : null,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.index, this.emoji});

  final int index;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final locked = emoji == null;
    return Semantics(
      label: locked ? 'Locked emoji ${index + 1}' : 'Emoji $emoji',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          key: Key(locked ? 'emoji-locked-$index' : 'emoji-open-$index'),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: locked ? t.canvas : t.emojiPlot,
            borderRadius: t.borderRadius,
            border: Border.all(color: locked ? t.divider : t.ink, width: 2),
          ),
          child: FittedBox(
            child: Text(
              emoji ?? '?',
              textScaler: TextScaler.noScaling,
              style: context.arcadeText.displayMedium!.copyWith(
                color: locked ? t.inkMuted : t.ink,
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
