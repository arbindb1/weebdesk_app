import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../domain/mascot_models.dart';
import 'rarity_style.dart';

/// Offer for the item being tried on.
class PurchaseBar extends StatelessWidget {
  const PurchaseBar({
    super.key,
    required this.item,
    required this.coins,
    required this.level,
    required this.busy,
    required this.onBuy,
  });

  final MascotItem item;
  final int coins;
  final int level;
  final bool busy;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final price = item.priceCoins;

    final (String label, IconData icon, bool enabled) = level < item.unlockLevel
        ? ('Reach Lv. ${item.unlockLevel}', Icons.lock_rounded, false)
        : coins < price
        ? ('Need ${price - coins} more coins', Icons.lock_rounded, false)
        : (
            price == 0 ? 'Claim & Equip (free)' : 'Buy & Equip ($price coins)',
            Icons.shopping_bag_rounded,
            true,
          );

    return Container(
      margin: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: item.rarity == MascotRarity.common
                      ? t.divider
                      : item.rarity.color(t),
                  borderRadius: t.pillRadius,
                  border: t.outline,
                ),
                child: Text(item.rarity.label, style: text.labelMedium),
              ),
            ],
          ),
          if (item.tagline.isNotEmpty)
            Text(
              item.tagline,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall,
            ),
          const SizedBox(height: 10),
          ArcadeButton(
            key: const Key('wardrobe-buy'),
            label: label,
            icon: icon,
            accent: t.dailyDrop,
            loading: busy,
            onPressed: enabled ? onBuy : null,
          ),
        ],
      ),
    );
  }
}
