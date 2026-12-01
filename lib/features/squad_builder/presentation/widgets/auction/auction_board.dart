import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../application/squad_auction_controller.dart';
import 'auction_hud.dart';
import 'bid_controls.dart';
import 'lot_reveal_overlay.dart';
import 'mystery_card.dart';

/// The three zones: HUD, mystery card, bid controls. Reveal sits on top.
class AuctionBoard extends ConsumerWidget {
  const AuctionBoard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final state = ref.watch(squadAuctionProvider);
    final controller = ref.read(squadAuctionProvider.notifier);
    final room = state.room!;
    final lot = room.currentLot;
    final reveal = state.reveal;
    final status = state.error ?? (state.offline ? 'Offline match' : null);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 620;
        final gap = SizedBox(height: compact ? 6 : 12);

        return Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: t.gutter,
                vertical: compact ? 4 : 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuctionHud(
                    room: room,
                    secondsLeft: state.secondsLeft,
                    onLeave: controller.leave,
                    compact: compact,
                  ),
                  gap,
                  Expanded(
                    child: lot == null
                        ? const SizedBox.shrink()
                        : MysteryCard(
                            lotNumber: lot.index + 1,
                            lotCount: room.lotCount,
                            clue: lot.clue,
                          ),
                  ),
                  if (status != null)
                    Text(
                      status,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.arcadeText.labelSmall,
                    ),
                  gap,
                  BidControls(
                    bid: state.bid,
                    budget: room.me.budget,
                    lockedBid: state.lockedBid,
                    locked: state.locked,
                    onChanged: controller.setBid,
                    onLock: controller.lockBid,
                  ),
                ],
              ),
            ),
            // Absorbs taps so nothing is bid while the card is up.
            if (reveal != null)
              AbsorbPointer(child: LotRevealOverlay(reveal: reveal)),
          ],
        );
      },
    );
  }
}
