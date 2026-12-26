import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../domain/multiplayer_models.dart';
import '../../domain/the_floor_models.dart';
import 'floor_clock_hud.dart' show floorClockLabel;

/// Mode-specific extras for the shared result view: per-player clock, solves
/// and passes, the final card, and a recent-cards browser.
class FloorResultExtras extends StatelessWidget {
  const FloorResultExtras({super.key, required this.s});

  final TheFloorMatchState s;

  @override
  Widget build(BuildContext context) {
    final room = s.room!;
    final finalCard = s.lastResolvedCard;
    return Column(
      spacing: 12,
      children: [
        Row(
          spacing: 10,
          children: [
            Expanded(child: _StatsCard(s: s, player: room.me)),
            Expanded(child: _StatsCard(s: s, player: room.opponent)),
          ],
        ),
        if (finalCard != null) _FinalCardChip(card: finalCard),
        if (s.recentCards.isNotEmpty)
          ArcadeButton(
            label: 'Recent Cards',
            icon: Icons.style_rounded,
            accent: context.arcade.surface,
            variant: ArcadeButtonVariant.outline,
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              isScrollControlled: true,
              builder: (_) => _RecentCardsSheet(cards: s.recentCards, s: s),
            ),
          ),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.s, required this.player});

  final TheFloorMatchState s;
  final GameRoomPlayer? player;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final id = player?.progressionId;
    final sp = s.settlement?.players[id];
    final clock = sp?.remainingClockMs ?? s.clocksMs[id] ?? 0;
    final passes = sp?.passes ?? s.passes[id] ?? 0;
    final solved = s.scores[id] ?? sp?.score ?? 0;
    final style = text.labelLarge!
        .copyWith(color: t.ink, fontWeight: FontWeight.w800)
        .tabular;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
      ),
      child: Column(
        spacing: 2,
        children: [
          Text(
            floorClockLabel(clock),
            style: text.titleLarge!
                .copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'monospace',
                )
                .tabular,
          ),
          Text('✓ $solved', style: style),
          Text('$passes ${passes == 1 ? 'pass' : 'passes'}', style: style),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.url, this.width = 36, this.height = 48});

  final String url;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final fallback = ColoredBox(color: t.inkMuted.withValues(alpha: 0.2));
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: width,
        height: height,
        child: url.isEmpty
            ? fallback
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => fallback,
              ),
      ),
    );
  }
}

class _FinalCardChip extends StatelessWidget {
  const _FinalCardChip({required this.card});

  final TheFloorResolvedCard card;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          _Thumb(url: card.imageUrl),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'FINAL CARD',
                  style: text.labelSmall!.copyWith(
                    color: t.inkMuted,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  card.displayTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge!.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentCardsSheet extends StatelessWidget {
  const _RecentCardsSheet({required this.cards, required this.s});

  final List<TheFloorResolvedCard> cards;
  final TheFloorMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final room = s.room!;
    String who(int? id) => id == room.myProgressionId
        ? 'You'
        : (room.opponent?.displayName ?? 'Opponent');
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
          itemCount: cards.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final c = cards[i];
            final secs = c.elapsedMs == null
                ? ''
                : ' · ${(c.elapsedMs! / 1000).toStringAsFixed(1)}s';
            return Row(
              spacing: 10,
              children: [
                _Thumb(url: c.imageUrl, width: 40, height: 54),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.displayTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge!.copyWith(
                          color: t.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '#${c.index + 1} · ${who(c.byProgressionId)}$secs',
                        style: text.labelSmall!.copyWith(color: t.inkMuted),
                      ),
                    ],
                  ),
                ),
                Icon(
                  c.isSolved ? Icons.check_circle_rounded : Icons.skip_next,
                  color: c.isSolved
                      ? ArcadePalette.blindRank
                      : ArcadePalette.slashRed,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
