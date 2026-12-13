import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_pressable.dart';
import '../../domain/weeb_feud_question.dart';

enum FeudTileFace {
  hidden,

  /// Still hidden to the room; the host reads it in muted text.
  peek,

  /// Turned over in play; counts toward the pot.
  revealed,

  /// Shown after the round, for no points.
  missed,
}

/// One row of the survey board. Tap reveals, long press takes it back.
class FeudAnswerTile extends StatelessWidget {
  const FeudAnswerTile({
    super.key,
    required this.answer,
    required this.position,
    required this.face,
    required this.accent,
    this.onReveal,
    this.onUndo,
  });

  final WeebFeudAnswer answer;

  /// 1-based board position.
  final int position;
  final FeudTileFace face;
  final Color accent;
  final VoidCallback? onReveal;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final card = AnimatedSwitcher(
      duration: still ? Duration.zero : const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutBack,
      // Only the incoming face flips in; the old one is dropped.
      layoutBuilder: (current, _) => current!,
      transitionBuilder: (child, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, child) =>
            Transform.scale(scaleY: animation.value, child: child),
        child: child,
      ),
      child: _Card(
        // Peeking is not a flip.
        key: ValueKey(face == FeudTileFace.revealed),
        answer: answer,
        position: position,
        face: face,
        accent: accent,
      ),
    );

    if (face == FeudTileFace.revealed) {
      return Semantics(
        container: true,
        excludeSemantics: true,
        label: '${answer.label}, ${answer.points} points',
        onLongPressHint: onUndo == null ? null : 'undo reveal',
        onLongPress: onUndo,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: onUndo,
          child: card,
        ),
      );
    }

    return ArcadePressable(
      semanticLabel: face == FeudTileFace.missed
          ? 'Missed: ${answer.label}'
          : 'Reveal answer $position',
      onTap: onReveal,
      dimWhenDisabled: false,
      child: card,
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    super.key,
    required this.answer,
    required this.position,
    required this.face,
    required this.accent,
  });

  final WeebFeudAnswer answer;
  final int position;
  final FeudTileFace face;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final revealed = face == FeudTileFace.revealed;
    final muted = text.titleMedium!.copyWith(color: t.inkMuted);

    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: revealed ? accent : t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Row(
        spacing: 10,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: t.surface,
              border: t.outline,
            ),
            child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text('$position', style: text.titleMedium),
              ),
            ),
          ),
          Expanded(
            child: switch (face) {
              FeudTileFace.hidden => Text('? ? ?', style: muted),
              FeudTileFace.peek => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(answer.label, style: muted),
                  if (answer.aliases.isNotEmpty)
                    Text(
                      'also: ${answer.aliases.join(', ')}',
                      style: text.bodySmall,
                    ),
                ],
              ),
              FeudTileFace.revealed => Text(
                answer.label,
                style: text.titleMedium,
              ),
              FeudTileFace.missed => Text(answer.label, style: muted),
            },
          ),
          if (face == FeudTileFace.missed)
            Icon(Icons.visibility_rounded, size: 18, color: t.inkMuted),
          if (revealed || face == FeudTileFace.missed)
            Text(
              '${answer.points}',
              style: (revealed ? text.titleLarge! : muted).tabular,
            ),
        ],
      ),
    );
  }
}
