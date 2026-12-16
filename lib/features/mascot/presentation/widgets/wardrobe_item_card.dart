import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/mascot_models.dart';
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
  });

  final MascotItem? item;
  final WardrobeItemStatus status;
  final VoidCallback onTap;

  /// True while this item is being previewed on the stage.
  final bool trying;

  /// The layer on its own; clothes and props get the classic body under them.
  static MascotLoadout _swatch(MascotItem item) => MascotLoadout({
    if (item.slot
        case MascotSlot.outfit || MascotSlot.headwear || MascotSlot.accessory)
      MascotSlot.base: MascotLoadout.starter[MascotSlot.base],
    item.slot: item.assetKey,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final item = this.item;
    final name = item?.name ?? 'None';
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
                  child: item == null
                      ? Icon(Icons.block_rounded, size: 32, color: t.inkMuted)
                      : MascotAvatar(
                          loadout: _swatch(item),
                          size: box.biggest.shortestSide,
                          metadataByKey: {item.assetKey: item.metadata},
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
      WardrobeItemStatus.equipped => pill(t.blindRank, Icons.check_rounded),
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
