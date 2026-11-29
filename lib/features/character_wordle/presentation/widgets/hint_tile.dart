import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/attribute_hint.dart';

extension HintMatchStyle on HintMatch {
  Color fill(ArcadeTokens t) => switch (this) {
    HintMatch.exact => t.hintExact,
    HintMatch.close => t.hintClose,
    HintMatch.miss => t.hintMiss,
  };

  /// Shape cue so the tile never relies on color alone.
  IconData get icon => switch (this) {
    HintMatch.exact => Icons.check_rounded,
    HintMatch.close => Icons.circle_outlined,
    HintMatch.miss => Icons.close_rounded,
  };
}

/// One revealed attribute: fill + match icon, the guessed value, and an
/// ↑/↓ arrow when the mystery is higher or lower. [compact] drops the value
/// and arrow (spoiler-free share card).
class HintTile extends StatelessWidget {
  const HintTile({super.key, required this.hint, this.compact = false});

  final AttributeHint hint;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final decoration = BoxDecoration(
      color: hint.match.fill(t),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: t.ink, width: 2),
    );

    if (compact) {
      return Container(
        decoration: decoration,
        alignment: Alignment.center,
        child: FittedBox(child: Icon(hint.match.icon, color: t.ink)),
      );
    }

    final arrow = switch (hint.direction) {
      HintDirection.up => Icons.arrow_upward_rounded,
      HintDirection.down => Icons.arrow_downward_rounded,
      null => null,
    };

    return Semantics(
      label: hint.semanticLabel,
      excludeSemantics: true,
      child: Container(
        decoration: decoration,
        padding: const EdgeInsets.fromLTRB(4, 3, 4, 4),
        child: Column(
          children: [
            Row(
              children: [
                Icon(hint.match.icon, size: 12, color: t.ink),
                const Spacer(),
                if (arrow != null) Icon(arrow, size: 14, color: t.ink),
              ],
            ),
            Expanded(
              child: Center(
                child: Text(
                  hint.value,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium!
                      .copyWith(fontSize: 11, height: 1.1)
                      .tabular,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Unrevealed slot.
class EmptyHintTile extends StatelessWidget {
  const EmptyHintTile({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: t.divider, width: 2),
      ),
    );
  }
}
