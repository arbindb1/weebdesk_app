import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../domain/the_floor_models.dart';
import 'floor_clock_hud.dart' show floorClockLabel;

/// Center stage: the current card, with the last-action pill floating on top.
class FloorStage extends StatelessWidget {
  const FloorStage({super.key, required this.s});

  final TheFloorMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final card = s.currentCard;
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: t.borderRadius,
              border: t.outline,
              boxShadow: t.hardShadow,
            ),
            clipBehavior: Clip.antiAlias,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: card == null || card.imageUrl.isEmpty
                  ? ColoredBox(
                      key: const ValueKey('empty'),
                      color: t.inkMuted.withValues(alpha: 0.12),
                    )
                  : SizedBox.expand(
                      key: ValueKey(card.index),
                      child: CachedNetworkImage(
                        imageUrl: card.imageUrl,
                        fit: BoxFit.contain,
                        fadeInDuration: Duration.zero,
                        placeholder: (_, _) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (_, _, _) => Icon(
                          Icons.broken_image_rounded,
                          color: t.inkMuted,
                          size: 48,
                        ),
                      ),
                    ),
            ),
          ),
        ),
        Positioned(
          top: 8,
          left: 8,
          right: 8,
          child: IgnorePointer(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: s.lastAction == null
                    ? const SizedBox.shrink(key: ValueKey('none'))
                    : _ActionPill(
                        key: ValueKey(s.lastAction!.key),
                        action: s.lastAction!,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({super.key, required this.action});

  final TheFloorActionBanner action;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final solved = action.isSolved;
    final label = solved
        ? '✓ ${action.displayTitle}'
        : 'Skipped: ${action.displayTitle} (-${floorClockLabel(action.penaltyMs)})';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: solved ? ArcadePalette.blindRank : ArcadePalette.slashRed,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.arcadeText.labelLarge!.copyWith(
            color: solved ? t.ink : t.surface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
