import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/mascot_models.dart';
import 'animated_mascot.dart';
import 'mascot_avatar.dart';
import 'rarity_style.dart';

/// Where an item stands for this player.
enum WardrobeItemStatus { equipped, owned, buyable, levelLocked }

/// One grid tile. A null [item] is the "None" tile that takes the layer off.
class WardrobeItemCard extends StatelessWidget {
  const WardrobeItemCard({
    super.key,
    required this.item,
    required this.status,
    required this.onTap,
    this.trying = false,
    this.emptyName = 'None',
    this.emptyLook,
    this.emptySlot = MascotSlot.hood,
  });

  final MascotItem? item;
  final WardrobeItemStatus status;
  final VoidCallback onTap;

  /// True while this item is being previewed on the stage.
  final bool trying;

  /// What the slot looks like with nothing in it.
  final String emptyName;
  final MascotLoadout? emptyLook;
  final MascotSlot emptySlot;

  /// The layer on its own; anything worn gets the classic body under it.
  static MascotLoadout _swatch(MascotItem item) => MascotLoadout({
    if (item.slot.worn) MascotSlot.base: MascotLoadout.starter[MascotSlot.base],
    // Hair is sold by how it looks without the hood.
    if (item.slot == MascotSlot.hair || item.slot == MascotSlot.dye)
      MascotSlot.hood: 'hood_off',
    item.slot: item.assetKey,
  });

  /// Small things are shown from closer by.
  static double _zoom(MascotSlot slot) => switch (slot) {
    MascotSlot.expression || MascotSlot.eyes || MascotSlot.face => 1.75,
    MascotSlot.hood ||
    MascotSlot.hair ||
    MascotSlot.dye ||
    MascotSlot.headwear => 1.3,
    MascotSlot.footwear => 2.6,
    _ => 1,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final item = this.item;
    final look = item == null ? emptyLook : _swatch(item);
    final slot = item?.slot ?? emptySlot;
    final name = item?.name ?? emptyName;
    final state = switch (status) {
      WardrobeItemStatus.equipped => 'equipped',
      WardrobeItemStatus.owned => 'owned',
      WardrobeItemStatus.buyable => '${item?.priceCoins} coins',
      WardrobeItemStatus.levelLocked =>
        'locked until level ${item?.unlockLevel}',
    };

    return ArcadePressable(
      semanticLabel: [name, ?item?.rarity.label, state].join(', '),
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: item?.rarity.color(t) ?? t.divider,
            width: t.borderWidth,
          ),
          boxShadow: trying ? t.hardShadow : null,
        ),
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => Center(
                  child: look == null
                      ? Icon(Icons.block_rounded, size: 32, color: t.inkMuted)
                      : item != null &&
                            (slot == MascotSlot.idle || slot == MascotSlot.move)
                      ? MascotMotionStill(
                          item: item,
                          size: box.biggest.shortestSide,
                        )
                      : _CloseUp(
                          zoom: _zoom(slot),
                          focus: slot == MascotSlot.footwear
                              ? _CloseUp.feet
                              : _CloseUp.head,
                          child: MascotAvatar(
                            loadout: look,
                            size: box.biggest.shortestSide,
                            metadataByKey: {
                              if (item != null) item.assetKey: item.metadata,
                            },
                          ),
                        ),
                ),
              ),
            ),
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: text.labelSmall!.copyWith(color: t.ink),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: 22,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _Indicator(item: item, status: status),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Magnifies a square avatar with [focus] in the middle.
class _CloseUp extends StatelessWidget {
  const _CloseUp({
    required this.zoom,
    required this.focus,
    required this.child,
  });

  final double zoom;
  final Offset focus;
  final Widget child;

  /// Shares of the avatar.
  static const head = Offset(0.476, 0.33);
  static const feet = Offset(0.47, 0.83);

  @override
  Widget build(BuildContext context) {
    if (zoom == 1) return child;
    // The point that stays put while the focus moves to the centre.
    final still = (focus * zoom - const Offset(0.5, 0.5)) / (zoom - 1);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Transform.scale(
        scale: zoom,
        alignment: FractionalOffset(still.dx, still.dy.clamp(0, 1)),
        child: child,
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({required this.item, required this.status});

  final MascotItem? item;
  final WardrobeItemStatus status;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    Widget pill(Color fill, IconData icon, [String? label]) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: t.ink),
          if (label != null) ...[
            const SizedBox(width: 3),
            Text(
              label,
              style: context.arcadeText.labelSmall!.copyWith(color: t.ink),
            ),
          ],
        ],
      ),
    );

    return switch (status) {
      WardrobeItemStatus.equipped => pill(
        t.blindRank,
        Icons.check_rounded,
        'Equipped',
      ),
      WardrobeItemStatus.owned => const SizedBox.shrink(),
      WardrobeItemStatus.buyable => pill(
        t.dailyDrop,
        Icons.monetization_on_rounded,
        item!.priceCoins == 0 ? 'Free' : '${item!.priceCoins}',
      ),
      WardrobeItemStatus.levelLocked => pill(
        t.divider,
        Icons.lock_rounded,
        'Lv. ${item!.unlockLevel}',
      ),
    };
  }
}
