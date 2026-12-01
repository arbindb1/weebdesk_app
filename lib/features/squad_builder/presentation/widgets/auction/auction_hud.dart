import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_art.dart';
import '../../../../../core/ui/arcade_pressable.dart';
import '../../../domain/auction_models.dart';

/// Budgets, both squad strips, and the countdown.
class AuctionHud extends StatelessWidget {
  const AuctionHud({
    super.key,
    required this.room,
    required this.secondsLeft,
    required this.onLeave,
    required this.compact,
  });

  final AuctionRoom room;
  final int secondsLeft;
  final VoidCallback onLeave;

  /// Smaller portraits on short screens.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final size = compact ? 28.0 : 44.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: compact ? 4 : 8,
      children: [
        Row(
          children: [
            Expanded(
              child: _BudgetPill(
                label: 'YOU',
                budget: room.me.budget,
                fill: t.arena,
              ),
            ),
            ArcadePressable(
              semanticLabel: 'Leave match',
              onTap: onLeave,
              child: SizedBox.square(
                dimension: 48,
                child: Icon(Icons.close_rounded, color: t.ink),
              ),
            ),
            Expanded(
              child: _BudgetPill(
                label: 'RIVAL',
                budget: room.rival.budget,
                fill: t.malClash,
              ),
            ),
          ],
        ),
        SquadStrip(label: 'Your squad', picks: room.me.squad, size: size),
        SquadStrip(label: 'Rival squad', picks: room.rival.squad, size: size),
        _Countdown(secondsLeft: secondsLeft),
      ],
    );
  }
}

class _BudgetPill extends StatelessWidget {
  const _BudgetPill({
    required this.label,
    required this.budget,
    required this.fill,
  });

  final String label;
  final int budget;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: fill,
        border: t.outline,
        borderRadius: t.pillRadius,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$label (\$$budget)',
          style: context.arcadeText.titleLarge!.tabular,
        ),
      ),
    );
  }
}

/// Five slots, each showing a won character's photo and name.
class SquadStrip extends StatelessWidget {
  const SquadStrip({
    super.key,
    required this.label,
    required this.picks,
    required this.size,
  });

  final String label;
  final List<AuctionPick> picks;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          '$label: ${picks.isEmpty ? 'empty' : picks.map((p) => p.character.name).join(', ')}',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < kAuctionSquadSize; i++)
            Expanded(
              child: _Slot(
                pick: i < picks.length ? picks[i] : null,
                size: size,
              ),
            ),
        ],
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.pick, required this.size});

  final AuctionPick? pick;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final character = pick?.character;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (character == null)
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: t.divider,
              border: t.outline,
              borderRadius: BorderRadius.circular(t.radius / 2),
            ),
          )
        else
          ArcadeArt(url: character.imageUrl, width: size, height: size),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            character?.name.split(' ').first ?? '—',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.arcadeText.labelSmall!.copyWith(
              color: t.ink,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.secondsLeft});

  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      label: '$secondsLeft seconds left',
      excludeSemantics: true,
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Container(
              height: 12,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: t.pillRadius,
              ),
              foregroundDecoration: BoxDecoration(
                border: t.outline,
                borderRadius: t.pillRadius,
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: secondsLeft / kAuctionLotSeconds),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 400),
                builder: (context, value, _) => FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: value.clamp(0, 1),
                  heightFactor: 1,
                  child: ColoredBox(
                    color: secondsLeft <= 5 ? t.redFlag : t.dailyDrop,
                  ),
                ),
              ),
            ),
          ),
          Text(
            '${secondsLeft}s',
            style: context.arcadeText.titleSmall!.tabular,
          ),
        ],
      ),
    );
  }
}
