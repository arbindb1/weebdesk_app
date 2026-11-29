import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/blind_rank_item.dart';

/// One `#1`–`#5` slot. Empty: raised white, tappable. Locked: mint fill
/// pressed into its shadow with a padlock, popping in on lock.
class RankSlot extends StatelessWidget {
  const RankSlot({super.key, required this.rank, this.item, this.onTap});

  /// 1-based.
  final int rank;
  final BlindRankItem? item;

  /// Null when locked or between rounds.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final locked = item;
    if (locked == null) {
      return ArcadePressable(
        semanticLabel: 'Lock into number $rank',
        onTap: onTap,
        child: _SlotBody(rank: rank),
      );
    }
    return Semantics(
      label: 'Number $rank, locked: ${locked.title}',
      child: _LockPop(
        key: ValueKey(locked.id),
        child: _SlotBody(rank: rank, item: locked),
      ),
    );
  }
}

class _SlotBody extends StatelessWidget {
  const _SlotBody({required this.rank, this.item});

  final int rank;
  final BlindRankItem? item;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final locked = item;
    final isLocked = locked != null;

    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      // Locked slots sit in their shadow slot, like a pressed key.
      margin: isLocked
          ? EdgeInsets.only(left: t.offset, top: t.offset)
          : EdgeInsets.only(right: t.offset, bottom: t.offset),
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      decoration: BoxDecoration(
        color: isLocked ? t.blindRank : t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: isLocked ? null : t.hardShadow,
      ),
      child: Row(
        children: [
          _RankBadge(rank: rank),
          const SizedBox(width: 12),
          Expanded(
            child: isLocked
                ? Text(
                    locked.title,
                    style: text.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  )
                : Text(
                    'TAP TO LOCK IN',
                    style: text.labelSmall!.copyWith(letterSpacing: 1.2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
          ),
          if (isLocked) Icon(Icons.lock_rounded, size: 20, color: t.ink),
        ],
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      constraints: const BoxConstraints(minWidth: 44, minHeight: 36),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: t.ink,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '#$rank',
        style: context.arcadeText.titleLarge!
            .copyWith(color: t.surface)
            .tabular,
      ),
    );
  }
}

/// Lock-in "thunk": overshoots to 1.08 and settles. Skipped with reduced motion.
class _LockPop extends StatelessWidget {
  const _LockPop({super.key, required this.child});

  final Widget child;

  static const Duration duration = Duration(milliseconds: 420);

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.elasticOut,
      child: child,
      builder: (context, v, child) => Transform.scale(
        scale: 1.08 - 0.08 * v,
        child: Transform.rotate(angle: 0.04 * (1 - v), child: child),
      ),
    );
  }
}
