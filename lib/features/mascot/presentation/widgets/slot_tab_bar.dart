import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/mascot_models.dart';

/// Icon-only selector for the six layers.
class SlotTabBar extends StatelessWidget {
  const SlotTabBar({super.key, required this.active, required this.onSelected});

  final MascotSlot active;
  final ValueChanged<MascotSlot> onSelected;

  static IconData _icon(MascotSlot slot) => switch (slot) {
    MascotSlot.background => Icons.wallpaper_rounded,
    MascotSlot.base => Icons.pets_rounded,
    MascotSlot.outfit => Icons.checkroom_rounded,
    MascotSlot.headwear => Icons.school_rounded,
    MascotSlot.accessory => Icons.auto_awesome_rounded,
    MascotSlot.frame => Icons.filter_frames_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: t.gutter, vertical: 8),
      child: Row(
        children: [
          for (final slot in MascotSlot.values)
            Expanded(
              child: ArcadePressable(
                key: Key('slot-tab-${slot.name}'),
                semanticLabel:
                    '${slot.label}${slot == active ? ', selected' : ''}',
                onTap: () => onSelected(slot),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: slot == active ? t.chronoDrop : t.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: slot == active ? t.ink : t.divider,
                          width: t.borderWidth,
                        ),
                      ),
                      child: Icon(_icon(slot), size: 22, color: t.ink),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: slot == active ? t.ink : null,
                        shape: BoxShape.circle,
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
