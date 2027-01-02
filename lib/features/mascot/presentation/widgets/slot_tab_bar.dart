import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/mascot_models.dart';

/// Scrolling category selector, one labelled tab per layer.
class SlotTabBar extends StatelessWidget {
  const SlotTabBar({super.key, required this.active, required this.onSelected});

  final MascotSlot active;
  final ValueChanged<MascotSlot> onSelected;

  static IconData _icon(MascotSlot slot) => switch (slot) {
    MascotSlot.background => Icons.wallpaper_rounded,
    MascotSlot.base => Icons.pets_rounded,
    MascotSlot.outfit => Icons.checkroom_rounded,
    MascotSlot.skin => Icons.palette_rounded,
    MascotSlot.footwear => Icons.hiking_rounded,
    MascotSlot.gesture => Icons.waving_hand_rounded,
    MascotSlot.dye => Icons.color_lens_rounded,
    MascotSlot.hood => Icons.cruelty_free_rounded,
    MascotSlot.expression => Icons.mood_rounded,
    MascotSlot.eyes => Icons.remove_red_eye_rounded,
    MascotSlot.hair => Icons.content_cut_rounded,
    MascotSlot.face => Icons.theater_comedy_rounded,
    MascotSlot.headwear => Icons.school_rounded,
    MascotSlot.accessory => Icons.backpack_rounded,
    MascotSlot.aura => Icons.auto_awesome_rounded,
    MascotSlot.idle => Icons.animation_rounded,
    MascotSlot.move => Icons.flash_on_rounded,
    MascotSlot.frame => Icons.filter_frames_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: t.gutter, vertical: 8),
      child: Row(
        children: [
          for (final slot in MascotSlot.values)
            ArcadePressable(
              key: Key('slot-tab-${slot.name}'),
              semanticLabel:
                  '${slot.label}${slot == active ? ', selected' : ''}',
              onTap: () => onSelected(slot),
              child: Container(
                constraints: const BoxConstraints(minWidth: 64, minHeight: 48),
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: slot == active ? t.chronoDrop : t.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: slot == active ? t.ink : t.divider,
                    width: t.borderWidth,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_icon(slot), size: 20, color: t.ink),
                    Text(
                      slot.label,
                      style: context.arcadeText.labelSmall!.copyWith(
                        color: t.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
