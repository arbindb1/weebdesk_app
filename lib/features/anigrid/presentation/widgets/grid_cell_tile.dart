import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/anigrid_board.dart';
import 'grid_poster.dart';
import 'rarity_badge.dart';

/// One board cell: an empty "+" slot, a spinner while judging, or the placed
/// poster with its rarity badge.
class GridCellTile extends StatelessWidget {
  const GridCellTile({
    super.key,
    required this.label,
    this.placement,
    this.busy = false,
    this.closed = false,
    this.onTap,
  });

  /// e.g. "MAPPA × Action".
  final String label;
  final GridPlacement? placement;
  final bool busy;

  /// Board is finished; an empty cell shows a dash instead of "+".
  final bool closed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final placed = placement;
    final radius = BorderRadius.circular(t.radius / 2);

    final face = Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: t.ink, width: 2),
      ),
      decoration: BoxDecoration(
        color: placed == null && closed ? t.canvas : t.surface,
        borderRadius: radius,
        boxShadow: [BoxShadow(color: t.ink, offset: const Offset(3, 3))],
      ),
      clipBehavior: Clip.antiAlias,
      child: placed != null
          ? Stack(
              fit: StackFit.expand,
              children: [
                GridPoster(anime: placed.anime),
                Positioned(
                  left: 4,
                  bottom: 4,
                  child: RarityBadge(label: placed.rarityLabel),
                ),
              ],
            )
          : Center(
              child: busy
                  ? SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: t.ink,
                      ),
                    )
                  : Icon(
                      closed ? Icons.remove_rounded : Icons.add_rounded,
                      size: 28,
                      color: closed ? t.inkMuted : t.ink,
                    ),
            ),
    );

    final semantics = placed != null
        ? '$label: ${placed.anime.title}, ${placed.rarityLabel} rarity'
        : closed
        ? '$label: empty'
        : 'Pick an anime for $label';

    if (placed != null || closed || onTap == null) {
      return Semantics(label: semantics, child: face);
    }
    return ArcadePressable(
      semanticLabel: semantics,
      onTap: busy ? null : onTap,
      dimWhenDisabled: false,
      child: face,
    );
  }
}
